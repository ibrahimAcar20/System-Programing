#include "database.hpp"
#include "student_service.hpp"
#include <ctime>
#include <iomanip>
#include <iostream>
#include <stdexcept>

namespace {
void usage() {
    std::cout << "sis init | list | add NUMARA AD SOYAD BÖLÜM EPOSTA | update NUMARA AD SOYAD BÖLÜM EPOSTA"
                 " | update NUMARA --email EPOSTA | delete NUMARA --confirm\n";
}

int report(const std::string& action, int code, const char* message) {
    const auto now = std::time(nullptr);
    std::clog << std::put_time(std::gmtime(&now), "%FT%TZ")
              << " action=" << action << " status=" << code << '\n';
    if (*message) (code ? std::cerr : std::cout) << message << '\n';
    return code;
}
}

int main(int argc, char** argv) {
    const std::string cmd = argc > 1 ? argv[1] : "--help";
    if (cmd == "--help") { usage(); return 0; }
    const bool write = cmd == "add" || cmd == "update";
    const bool email_only = cmd == "update" && argc == 5 && std::string(argv[3]) == "--email";
    if (!(email_only || (write && argc == 7) || ((cmd == "init" || cmd == "list") && argc == 2) ||
          (cmd == "delete" && argc == 4 && std::string(argv[3]) == "--confirm"))) {
        usage();
        return report("usage", 2, "Geçersiz komut veya eksik onay.");
    }

    try {
        sis::Student student;
        if (write && !email_only) {
            student = {argv[2], argv[3], argv[4], argv[5], argv[6]};
            sis::validate(student);
        }
        if (cmd == "delete") sis::validate_id(argv[2]);
        sis::configure_password();
        pqxx::connection db("");
        if (cmd == "init") {
            sis::create_schema(db);
            return report(cmd, 0, "Öğrenci tablosu hazır.");
        }
        if (cmd == "list") {
            pqxx::read_transaction tx(db);
            const auto students = sis::list(tx);
            tx.commit();
            std::cout << "Numara\tAd\tSoyad\tBölüm\tE-posta\n";
            for (const auto& s : students)
                std::cout << s.id << '\t' << s.name << '\t' << s.surname << '\t'
                          << s.department << '\t' << s.email << '\n';
            return report(cmd, 0, "");
        }

        // Leaving the scope before commit rolls back all changes.
        pqxx::work tx(db);
        if (cmd == "add") sis::add(tx, student);
        else {
            const bool changed = email_only ? sis::update_email(tx, argv[2], argv[4])
                : cmd == "update" ? sis::update(tx, student) : sis::remove(tx, argv[2]);
            if (!changed)
                return report(cmd, 3, "Öğrenci bulunamadı.");
        }
        tx.commit();
        return report(cmd, 0, "İşlem tamamlandı.");
    } catch (const std::invalid_argument& e) {
        return report(cmd, 2, e.what());
    } catch (const pqxx::unique_violation&) {
        return report(cmd, 4, "Bu öğrenci numarası zaten kayıtlı.");
    } catch (const pqxx::broken_connection&) {
        return report(cmd, 5, "PostgreSQL bağlantısını kontrol edin.");
    } catch (const pqxx::sql_error& e) {
        return report(cmd, 6, e.sqlstate() == "42P01" ? "Önce sis init çalıştırın." :
                      "Veritabanı işlemi başarısız.");
    } catch (const std::exception&) {
        return report(cmd, 7, "İşlem tamamlanamadı.");
    }
}
