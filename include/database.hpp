#ifndef SIS_DATABASE_HPP
#define SIS_DATABASE_HPP

#include "student.hpp"

#include <string>
#include <vector>

class Database {
public:
    Database();

    void initializeSchema();
    void addStudent(const Student& student);
    std::vector<Student> listStudents();
    bool updateStudent(
        int id,
        const std::string& name,
        const std::string& surname,
        const std::string& department,
        const std::string& email
    );
    bool deleteStudent(int id);

private:
    std::string connectionString;
};

#endif
