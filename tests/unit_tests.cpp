#include "validation.hpp"

#include <functional>
#include <iostream>
#include <stdexcept>
#include <string>

int passed = 0;
int failed = 0;

void test(const std::string& name, const std::function<void()>& action) {
    try {
        action();
        ++passed;
        std::cout << "[PASS] " << name << '\n';
    } catch (const std::exception& error) {
        ++failed;
        std::cout << "[FAIL] " << name << ": " << error.what() << '\n';
    }
}

void expectThrows(const std::function<void()>& action) {
    bool thrown = false;

    try {
        action();
    } catch (const std::invalid_argument&) {
        thrown = true;
    }

    if (!thrown) {
        throw std::runtime_error("Expected invalid_argument was not thrown.");
    }
}

int main() {
    using namespace sis::validation;

    test("Accept a valid positive ID", [] {
        if (parseId("123") != 123) {
            throw std::runtime_error("Unexpected ID value.");
        }
    });

    test("Reject zero ID", [] {
        expectThrows([] { parseId("0"); });
    });

    test("Reject negative ID", [] {
        expectThrows([] { parseId("-10"); });
    });

    test("Reject non-numeric ID", [] {
        expectThrows([] { parseId("abc"); });
    });

    test("Accept maximum 32-bit positive ID", [] {
        if (parseId("2147483647") != 2147483647) {
            throw std::runtime_error("Unexpected maximum ID.");
        }
    });

    test("Reject ID above maximum", [] {
        expectThrows([] { parseId("2147483648"); });
    });

    test("Accept valid email", [] {
        validateEmail("student@example.edu");
    });

    test("Reject invalid email", [] {
        expectThrows([] { validateEmail("invalid-email"); });
    });

    test("Reject email longer than 254 characters", [] {
        const std::string email =
            std::string(245, 'a') + "@example.edu";
        expectThrows([&] { validateEmail(email); });
    });

    test("Accept text with 100 characters", [] {
        validateText(std::string(100, 'A'), "Name");
    });

    test("Reject empty text", [] {
        expectThrows([] { validateText("", "Name"); });
    });

    test("Reject text longer than 100 characters", [] {
        expectThrows([] { validateText(std::string(101, 'A'), "Name"); });
    });

    std::cout << "\n==============================\n";
    std::cout << "UNIT TEST RESULTS\n";
    std::cout << "PASSED: " << passed << '\n';
    std::cout << "FAILED: " << failed << '\n';
    std::cout << "==============================\n";

    return failed == 0 ? 0 : 1;
}
