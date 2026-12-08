#include <iostream>
#include <cstdlib>

int main() {
    std::cout << "SIS application is running (Week 2 skeleton)" << std::endl;

    const char* host = std::getenv("POSTGRES_HOST");
    if (host) {
        std::cout << "PostgreSQL host: " << host << std::endl;
    } else {
        std::cout << "PostgreSQL host: not set" << std::endl;
    }

    return 0;
}
