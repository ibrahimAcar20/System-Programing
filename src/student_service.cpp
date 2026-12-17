#include "student_service.hpp"
#include <algorithm>
#include <stdexcept>

namespace sis {
void validate_id(const std::string& id) {
    if (id.empty() || id.size() > 12 || id.find_first_not_of("0123456789") != std::string::npos)
        throw std::invalid_argument("Öğrenci numarası 1–12 rakam olmalı.");
}

static void validate_text(const std::string& text) {
    // Count UTF-8 code points, so Turkish letters do not use two places.
    const auto length = std::count_if(text.begin(), text.end(),
        [](unsigned char c) { return (c & 0xc0) != 0x80; });
    if (text.find_first_not_of(' ') == std::string::npos || length > 100 ||
        std::any_of(text.begin(), text.end(), [](unsigned char c) { return c < 32 || c == 127; }))
        throw std::invalid_argument("Ad ve bölüm boş olamaz, en çok 100 karakter girin.");
}

void validate(const Student& s) {
    validate_id(s.id);
    validate_text(s.name);
    validate_text(s.department);
}

void add(pqxx::transaction_base& tx, const Student& s) {
    validate(s);
    tx.exec_params("INSERT INTO students (id,name,department) VALUES ($1,$2,$3)",
                   s.id, s.name, s.department);
}

std::vector<Student> list(pqxx::transaction_base& tx) {
    std::vector<Student> students;
    for (const auto& row : tx.exec("SELECT id,name,department FROM students ORDER BY id"))
        students.push_back({row[0].as<std::string>(), row[1].as<std::string>(),
                            row[2].as<std::string>()});
    return students;
}

bool update(pqxx::transaction_base& tx, const Student& s) {
    validate(s);
    return tx.exec_params("UPDATE students SET name=$2,department=$3 WHERE id=$1",
                          s.id, s.name, s.department).affected_rows() == 1;
}

bool remove(pqxx::transaction_base& tx, const std::string& id) {
    validate_id(id);
    return tx.exec_params("DELETE FROM students WHERE id=$1", id).affected_rows() == 1;
}
}
