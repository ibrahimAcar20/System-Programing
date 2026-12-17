#pragma once
#include "student.hpp"
#include <pqxx/pqxx>
#include <vector>

namespace sis {
void validate_id(const std::string& id);
void validate(const Student& student);
void add(pqxx::transaction_base& tx, const Student& student);
std::vector<Student> list(pqxx::transaction_base& tx);
bool update(pqxx::transaction_base& tx, const Student& student);
bool update_email(pqxx::transaction_base& tx, const std::string& id, const std::string& email);
bool remove(pqxx::transaction_base& tx, const std::string& id);
}
