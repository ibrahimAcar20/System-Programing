#include "database.hpp"
#include "student_service.hpp"
#include <iostream>
#include <stdexcept>

namespace {
void require(bool ok) {
    if (!ok) throw std::runtime_error("assertion failed");
}

void reject(const sis::Student& student) {
    try { sis::validate(student); }
    catch (const std::invalid_argument&) { return; }
    throw std::runtime_error("unexpected valid input");
}

void run(const std::string& test) {
    const sis::Student first{"001", "İpek Kaya", "Yazılım"};
    if (test == "invalid_id") {
        for (const auto id : {"", "-1", "3a", "1234567890123"}) reject({id, "A", "B"});
        return;
    }
    if (test == "invalid_text") {
        reject({"1", "  ", "B"});
        reject({"1", "A", ""});
        reject({"1", "A\nB", "C"});
        reject({"1", "A", std::string(101, 'x')});
        return;
    }
    sis::configure_password();
    pqxx::connection db("");
    {
        // Restrict this session to temporary tables, even if public.students exists.
        pqxx::work setup(db);
        setup.exec("CREATE TEMP TABLE session_marker (id int)");
        setup.exec("SET search_path TO pg_temp");
        setup.commit();
    }
    sis::create_schema(db);
    {
        pqxx::work tx(db);
        require(tx.exec1("SELECT pg_my_temp_schema() = "
                         "(SELECT relnamespace FROM pg_class WHERE oid='students'::regclass)")[0].as<bool>());
        require(sis::list(tx).empty());
        sis::add(tx, first);
        tx.commit();
    }
    if (test == "duplicate" || test == "rollback") {
        try {
            pqxx::work tx(db);
            if (test == "rollback") sis::add(tx, {"002", "Ali", "Fizik"});
            sis::add(tx, first);
            tx.commit();
            throw std::runtime_error("duplicate accepted");
        } catch (const pqxx::unique_violation&) {
            // The transaction was destroyed without commit.
        }
    } else {
        pqxx::work tx(db);
        if (test == "list") sis::add(tx, {"002", "Ali", "Fizik"});
        else if (test == "update") require(sis::update(tx, {"001", "Ece", "Tıp"}));
        else if (test == "delete") require(sis::remove(tx, "001"));
        else if (test == "missing") {
            require(!sis::remove(tx, "999"));
            require(!sis::update(tx, {"999", "Ece", "Tıp"}));
        } else if (test == "parameters") {
            sis::add(tx, {"002", "O'Neil", "A'); DROP TABLE students; --"});
        } else require(test == "add");
        tx.commit();
    }
    pqxx::read_transaction check(db);
    const auto rows = sis::list(check);
    if (test == "delete") { require(rows.empty()); return; }
    require(rows.size() == (test == "list" || test == "parameters" ? 2u : 1u));
    require(rows[0].id == "001");
    require(rows[0].name == (test == "update" ? "Ece" : first.name));
    require(rows[0].department == (test == "update" ? "Tıp" : first.department));
    if (test == "list") require(rows[1].id == "002");
    if (test == "parameters") require(rows[1].name == "O'Neil" &&
        rows[1].department == "A'); DROP TABLE students; --");
}
}

int main(int argc, char** argv) {
    if (argc != 2) return 2;
    try { run(argv[1]); }
    catch (const std::exception&) {
        std::cerr << "Test failed: " << argv[1] << '\n';
        return 1;
    }
}
