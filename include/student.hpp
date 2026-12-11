#ifndef SIS_STUDENT_HPP
#define SIS_STUDENT_HPP

#include <string>

struct Student {
    int id{};
    std::string name;
    std::string surname;
    std::string department;
    std::string email;
};

#endif
