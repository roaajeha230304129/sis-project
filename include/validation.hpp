#ifndef SIS_VALIDATION_HPP
#define SIS_VALIDATION_HPP

#include <algorithm>
#include <cctype>
#include <regex>
#include <stdexcept>
#include <string>

namespace sis {
namespace validation {

inline int parseId(const std::string& value) {
    if (value.empty() ||
        !std::all_of(value.begin(), value.end(),
                     [](unsigned char c) { return std::isdigit(c); })) {
        throw std::invalid_argument("ID must be a positive integer.");
    }

    std::size_t consumed = 0;
    const long parsed = std::stol(value, &consumed);

    if (consumed != value.size() || parsed <= 0 || parsed > 2147483647L) {
        throw std::invalid_argument("ID must be between 1 and 2147483647.");
    }

    return static_cast<int>(parsed);
}

inline void validateText(const std::string& value,
                         const std::string& field) {
    if (value.empty()) {
        throw std::invalid_argument(field + " cannot be empty.");
    }

    if (value.size() > 100) {
        throw std::invalid_argument(field + " cannot exceed 100 characters.");
    }
}

inline void validateEmail(const std::string& email) {
    const std::regex pattern(
        R"(^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$)"
    );

    if (email.size() > 254 || !std::regex_match(email, pattern)) {
        throw std::invalid_argument("Please enter a valid email address.");
    }
}

} // namespace validation
} // namespace sis

#endif
