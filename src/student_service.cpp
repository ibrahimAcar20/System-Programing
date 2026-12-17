#include "student_service.hpp"
#include <algorithm>
#include <regex>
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
    // Match complete UTF-8 whitespace sequences, including non-breaking spaces.
    static const std::regex blank(
        R"(^( |\xC2[\x85\xA0]|\xE1\x9A\x80|\xE2\x80[\x80-\x8A\xA8\xA9\xAF]|\xE2\x81\x9F|\xE3\x80\x80)*$)");
    if (length > 100 || std::regex_match(text, blank) ||
        std::any_of(text.begin(), text.end(), [](unsigned char c) { return c < 32 || c == 127; }))
        throw std::invalid_argument("Ad, soyad ve bölüm boş olamaz, en çok 100 karakter girin.");
}

static void validate_email(const std::string& email) {
    static const std::regex format(
        R"(^[A-Za-z0-9_+%-]+(\.[A-Za-z0-9_+%-]+)*@([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$)");
    if (email.size() > 254 || email.find('@') > 64 || !std::regex_match(email, format))
        throw std::invalid_argument("Geçerli bir e-posta adresi girin.");
}

void validate(const Student& s) {
    validate_id(s.id);
    validate_text(s.name);
    validate_text(s.surname);
    validate_text(s.department);
    validate_email(s.email);
}

void add(pqxx::transaction_base& tx, const Student& s) {
    validate(s);
    tx.exec_params("INSERT INTO students (id,name,surname,department,email) VALUES ($1,$2,$3,$4,$5)",
                   s.id, s.name, s.surname, s.department, s.email);
}

std::vector<Student> list(pqxx::transaction_base& tx) {
    std::vector<Student> students;
    for (const auto& row : tx.exec("SELECT id,name,surname,department,email FROM students ORDER BY id"))
        students.push_back({row[0].as<std::string>(), row[1].as<std::string>(),
                            row[2].as<std::string>(""), row[3].as<std::string>(),
                            row[4].as<std::string>("")});
    return students;
}

bool update(pqxx::transaction_base& tx, const Student& s) {
    validate(s);
    return tx.exec_params("UPDATE students SET name=$2,surname=$3,department=$4,email=$5 WHERE id=$1",
                          s.id, s.name, s.surname, s.department, s.email).affected_rows() == 1;
}

bool update_email(pqxx::transaction_base& tx, const std::string& id, const std::string& email) {
    validate_id(id);
    validate_email(email);
    return tx.exec_params("UPDATE students SET email=$2 WHERE id=$1", id, email).affected_rows() == 1;
}

bool remove(pqxx::transaction_base& tx, const std::string& id) {
    validate_id(id);
    return tx.exec_params("DELETE FROM students WHERE id=$1", id).affected_rows() == 1;
}
}
