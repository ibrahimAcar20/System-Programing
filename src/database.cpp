#include "database.hpp"
#include <cstdlib>
#include <fstream>
#include <stdexcept>
#include <string>

namespace sis {
void configure_password() {
    // The Docker secret is a raw password. libpq reads connection settings from PG*.
    std::ifstream file("/run/secrets/sis_password");
    if (!file) return; // Allow the usual libpq authentication outside Docker.
    std::string password;
    if (!std::getline(file, password) || password.empty() ||
        setenv("PGPASSWORD", password.c_str(), 1) != 0)
        throw std::runtime_error("Cannot load database credentials");
}

void create_schema(pqxx::connection& db) {
    pqxx::work tx(db);
    tx.exec(R"SQL(
        CREATE TABLE IF NOT EXISTS students (
            id text PRIMARY KEY CHECK (id ~ '^[0-9]{1,12}$'),
            name varchar(100) NOT NULL CHECK (btrim(name) <> ''),
            department varchar(100) NOT NULL CHECK (btrim(department) <> '')
        )
    )SQL");
    // Unknown values on pre-migration rows remain NULL until supplied.
    tx.exec("ALTER TABLE students ADD COLUMN IF NOT EXISTS surname varchar(100), "
            "ADD COLUMN IF NOT EXISTS email varchar(254)");
    tx.commit();
}
}
