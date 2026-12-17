#pragma once
#include <pqxx/pqxx>

namespace sis {
void configure_password();
void create_schema(pqxx::connection& db);
}
