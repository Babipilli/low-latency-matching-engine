cmake_minimum_required(VERSION 3.16)
project(matching_engine VERSION 1.0.0 LANGUAGES CXX)

# Require C++20 standard
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Compiler options
if(MSVC)
    add_compile_options(/W4 /EHsc)
else()
    add_compile_options(-Wall -Wextra -Wpedantic -O2)
endif()

# Include directories
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/include)

# Core engine sources
set(CORE_SOURCES
    src/Order.cpp
    src/OrderBook.cpp
    src/MatchingEngine.cpp
    src/Trader.cpp
    src/TcpServer.cpp
    src/Exchange.cpp
    src/Logger.cpp
)

# 1. Main CLI Executable
add_executable(matching_engine ${CORE_SOURCES} src/main.cpp)
if(WIN32)
    target_link_libraries(matching_engine PRIVATE ws2_32)
endif()

# 2. Network Exchange Server Executable
add_executable(exchange_server ${CORE_SOURCES} src/server_main.cpp)
if(WIN32)
    target_link_libraries(exchange_server PRIVATE ws2_32)
endif()

# 3. Network Exchange Client Executable
add_executable(exchange_client src/TcpClient.cpp src/client_main.cpp)
if(WIN32)
    target_link_libraries(exchange_client PRIVATE ws2_32)
endif()

# 4. Unit Test Suite Executable
add_executable(unit_tests ${CORE_SOURCES} tests/test_matching.cpp)
if(WIN32)
    target_link_libraries(unit_tests PRIVATE ws2_32)
endif()
