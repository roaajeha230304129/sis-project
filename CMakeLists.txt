cmake_minimum_required(VERSION 3.16)
project(sis CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(sis src/main.cpp)
# Week 3: target_link_libraries(sis pqxx pq)
