#include "database.hpp"

#include <pqxx/pqxx>

#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>

namespace {
std::string envOrDefault(const char* key, const char* fallback) {
    const char* value = std::getenv(key);
    return value && *value ? value : fallback;
}

std::string quoteConnValue(const std::string& value) {
    std::string result = "'";
    for (char ch : value) {
        if (ch == '\\' || ch == '\'') {
            result += '\\';
        }
        result += ch;
    }
    result += "'";
    return result;
}

void logMessage(const std::string& level, const std::string& message) {
    std::cerr << "[" << level << "] " << message << '\n';
}
}

Database::Database() {
    const std::string host = envOrDefault("POSTGRES_HOST", "localhost");
    const std::string port = envOrDefault("POSTGRES_PORT", "5432");
    const std::string db = envOrDefault("POSTGRES_DB", "sisdb");
    const std::string user = envOrDefault("POSTGRES_USER", "sisuser");
    const std::string password = envOrDefault("POSTGRES_PASSWORD", "");

    if (password.empty()) {
        throw std::runtime_error(
            "POSTGRES_PASSWORD environment variable is not set."
        );
    }

    connectionString =
        "host=" + quoteConnValue(host) +
        " port=" + quoteConnValue(port) +
        " dbname=" + quoteConnValue(db) +
        " user=" + quoteConnValue(user) +
        " password=" + quoteConnValue(password);
}

void Database::initializeSchema() {
    pqxx::connection connection(connectionString);
    pqxx::work transaction(connection);

    transaction.exec(
        "CREATE TABLE IF NOT EXISTS students ("
        "id INTEGER PRIMARY KEY,"
        "name VARCHAR(100) NOT NULL,"
        "surname VARCHAR(100) NOT NULL,"
        "department VARCHAR(100) NOT NULL,"
        "email VARCHAR(254) NOT NULL UNIQUE"
        ")"
    );

    transaction.commit();
    logMessage("INFO", "Database schema is ready.");
}

void Database::addStudent(const Student& student) {
    pqxx::connection connection(connectionString);
    pqxx::work transaction(connection);

    transaction.exec_params(
        "INSERT INTO students (id, name, surname, department, email) "
        "VALUES ($1, $2, $3, $4, $5)",
        student.id,
        student.name,
        student.surname,
        student.department,
        student.email
    );

    transaction.commit();
    logMessage("INFO", "Student added successfully.");
}

std::vector<Student> Database::listStudents() {
    pqxx::connection connection(connectionString);
    pqxx::read_transaction transaction(connection);

    const pqxx::result rows = transaction.exec(
        "SELECT id, name, surname, department, email "
        "FROM students ORDER BY id"
    );

    std::vector<Student> students;

    for (const auto& row : rows) {
        Student student;
        student.id = row["id"].as<int>();
        student.name = row["name"].as<std::string>();
        student.surname = row["surname"].as<std::string>();
        student.department = row["department"].as<std::string>();
        student.email = row["email"].as<std::string>();
        students.push_back(student);
    }

    return students;
}

bool Database::updateStudent(
    int id,
    const std::string& name,
    const std::string& surname,
    const std::string& department,
    const std::string& email
) {
    pqxx::connection connection(connectionString);
    pqxx::work transaction(connection);

    const pqxx::result result = transaction.exec_params(
        "UPDATE students SET "
        "name = COALESCE(NULLIF($2, ''), name), "
        "surname = COALESCE(NULLIF($3, ''), surname), "
        "department = COALESCE(NULLIF($4, ''), department), "
        "email = COALESCE(NULLIF($5, ''), email) "
        "WHERE id = $1",
        id,
        name,
        surname,
        department,
        email
    );

    transaction.commit();

    const bool updated = result.affected_rows() > 0;
    if (updated) {
        logMessage("INFO", "Student updated successfully.");
    } else {
        logMessage("WARN", "Student ID was not found.");
    }

    return updated;
}

bool Database::deleteStudent(int id) {
    pqxx::connection connection(connectionString);
    pqxx::work transaction(connection);

    const pqxx::result result = transaction.exec_params(
        "DELETE FROM students WHERE id = $1",
        id
    );

    transaction.commit();

    const bool deleted = result.affected_rows() > 0;
    if (deleted) {
        logMessage("INFO", "Student deleted successfully.");
    } else {
        logMessage("WARN", "Student ID was not found.");
    }

    return deleted;
}
