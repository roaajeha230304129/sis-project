#include "database.hpp"
#include "student.hpp"
#include "validation.hpp"

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <exception>
#include <iostream>
#include <map>
#include <regex>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
void printUsage() {
    std::cout
        << "Student Information System\n\n"
        << "Usage:\n"
        << "  sis add --id ID --name NAME --surname SURNAME "
           "--dept DEPARTMENT --email EMAIL\n"
        << "  sis list\n"
        << "  sis update --id ID [--name NAME] [--surname SURNAME] "
           "[--dept DEPARTMENT] [--email EMAIL]\n"
        << "  sis delete --id ID\n";
}

std::map<std::string, std::string> parseOptions(int argc, char* argv[]) {
    std::map<std::string, std::string> options;

    for (int i = 2; i < argc; ++i) {
        const std::string key = argv[i];

        if (key.rfind("--", 0) != 0) {
            throw std::invalid_argument("Expected an option beginning with --.");
        }

        if (i + 1 >= argc) {
            throw std::invalid_argument("Missing value for option: " + key);
        }

        if (options.count(key)) {
            throw std::invalid_argument("Duplicate option: " + key);
        }

        options[key] = argv[++i];
    }

    return options;
}

void rejectUnknownOptions(
    const std::map<std::string, std::string>& options
) {
    const std::string allowed[] = {
        "--id", "--name", "--surname", "--dept", "--email"
    };

    for (const auto& option : options) {
        bool known = false;
        for (const auto& key : allowed) {
            if (option.first == key) {
                known = true;
                break;
            }
        }
        if (!known) {
            throw std::invalid_argument("Unknown option: " + option.first);
        }
    }
}

std::string required(
    const std::map<std::string, std::string>& options,
    const std::string& key
) {
    const auto it = options.find(key);
    if (it == options.end() || it->second.empty()) {
        throw std::invalid_argument("Missing required option: " + key);
    }
    return it->second;
}

std::string optionalValue(
    const std::map<std::string, std::string>& options,
    const std::string& key
) {
    const auto it = options.find(key);
    return it == options.end() ? "" : it->second;
}

void printStudents(const std::vector<Student>& students) {
    if (students.empty()) {
        std::cout << "No students found.\n";
        return;
    }

    std::cout << "\n"
              << "ID | Name | Surname | Department | Email\n"
              << "------------------------------------------------------------\n";

    for (const auto& student : students) {
        std::cout << student.id << " | "
                  << student.name << " | "
                  << student.surname << " | "
                  << student.department << " | "
                  << student.email << '\n';
    }
}
}

int main(int argc, char* argv[]) {
    try {
        if (argc < 2) {
            printUsage();
            return 0;
        }

        const std::string command = argv[1];

        if (command == "--help" || command == "help") {
            printUsage();
            return 0;
        }

        Database database;
        database.initializeSchema();

        if (command == "list") {
            if (argc != 2) {
                throw std::invalid_argument("The list command takes no options.");
            }
            printStudents(database.listStudents());
            return 0;
        }

        const auto options = parseOptions(argc, argv);
        rejectUnknownOptions(options);

        if (command == "add") {
            Student student;
            student.id = sis::validation::parseId(required(options, "--id"));
            student.name = required(options, "--name");
            student.surname = required(options, "--surname");
            student.department = required(options, "--dept");
            student.email = required(options, "--email");

            sis::validation::validateText(student.name, "Name");
            sis::validation::validateText(student.surname, "Surname");
            sis::validation::validateText(student.department, "Department");
            sis::validation::validateEmail(student.email);

            database.addStudent(student);
            std::cout << "Student added.\n";
            return 0;
        }

        if (command == "update") {
            const int id = sis::validation::parseId(required(options, "--id"));
            const std::string name = optionalValue(options, "--name");
            const std::string surname = optionalValue(options, "--surname");
            const std::string department = optionalValue(options, "--dept");
            const std::string email = optionalValue(options, "--email");

            if (name.empty() && surname.empty() &&
                department.empty() && email.empty()) {
                throw std::invalid_argument(
                    "Provide at least one field to update."
                );
            }

            if (!name.empty()) sis::validation::validateText(name, "Name");
            if (!surname.empty()) sis::validation::validateText(surname, "Surname");
            if (!department.empty()) sis::validation::validateText(department, "Department");
            if (!email.empty()) sis::validation::validateEmail(email);

            if (database.updateStudent(id, name, surname, department, email)) {
                std::cout << "Student updated.\n";
            } else {
                std::cout << "Student not found.\n";
                return 1;
            }
            return 0;
        }

        if (command == "delete") {
            const int id = sis::validation::parseId(required(options, "--id"));

            if (database.deleteStudent(id)) {
                std::cout << "Student deleted.\n";
            } else {
                std::cout << "Student not found.\n";
                return 1;
            }
            return 0;
        }

        throw std::invalid_argument("Unknown command: " + command);
    } catch (const std::invalid_argument& error) {
        std::cerr << "[INPUT ERROR] " << error.what() << '\n';
        printUsage();
        return 2;
    } catch (const std::exception& error) {
        std::cerr << "[ERROR] " << error.what() << '\n';
        return 1;
    }
}
