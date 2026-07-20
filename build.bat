@echo off
REM Complete Build Script for Low-Latency Stock Exchange Matching Engine
set GXX_PATH=C:\Users\BABIPI~1\AppData\Local\Microsoft\WinGet\Packages\BrechtSanders.WinLibs.POSIX.UCRT_Microsoft.Winget.Source_8wekyb3d8bbwe\mingw64\bin\g++.exe
set B_PATH1=C:\Users\BABIPI~1\AppData\Local\Microsoft\WinGet\Packages\BrechtSanders.WinLibs.POSIX.UCRT_Microsoft.Winget.Source_8wekyb3d8bbwe\mingw64\x86_64-w64-mingw32\lib
set B_PATH2=C:\Users\BABIPI~1\AppData\Local\Microsoft\WinGet\Packages\BrechtSanders.WinLibs.POSIX.UCRT_Microsoft.Winget.Source_8wekyb3d8bbwe\mingw64\lib\gcc\x86_64-w64-mingw32\16.1.0

echo [1/5] Compiling C++ core object files...
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/Order.cpp -o Order.o
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/OrderBook.cpp -o OrderBook.o
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/MatchingEngine.cpp -o MatchingEngine.o
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/Trader.cpp -o Trader.o
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/TcpServer.cpp -o TcpServer.o
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/Exchange.cpp -o Exchange.o
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/Logger.cpp -o Logger.o
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/TcpClient.cpp -o TcpClient.o

echo [2/5] Building main matching engine executable (matching_engine.exe)...
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/main.cpp -o main.o
%GXX_PATH% -std=c++20 -B"%B_PATH1%" -B"%B_PATH2%" Order.o OrderBook.o MatchingEngine.o Trader.o TcpServer.o Exchange.o Logger.o main.o -lws2_32 -o matching_engine.exe

echo [3/5] Building TCP Exchange Server executable (exchange_server.exe)...
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/server_main.cpp -o server_main.o
%GXX_PATH% -std=c++20 -B"%B_PATH1%" -B"%B_PATH2%" Order.o OrderBook.o MatchingEngine.o Trader.o TcpServer.o Exchange.o Logger.o server_main.o -lws2_32 -o exchange_server.exe

echo [4/5] Building TCP Exchange Client executable (exchange_client.exe)...
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c src/client_main.cpp -o client_main.o
%GXX_PATH% -std=c++20 -B"%B_PATH1%" -B"%B_PATH2%" TcpClient.o client_main.o -lws2_32 -o exchange_client.exe

echo [5/5] Building Unit Test Suite executable (unit_tests.exe)...
%GXX_PATH% -std=c++20 -Wall -Wextra -Wpedantic -O2 -Iinclude -c tests/test_matching.cpp -o test_matching.o
%GXX_PATH% -std=c++20 -B"%B_PATH1%" -B"%B_PATH2%" Order.o OrderBook.o MatchingEngine.o Trader.o TcpServer.o Exchange.o Logger.o test_matching.o -lws2_32 -o unit_tests.exe

if %ERRORLEVEL% EQU 0 (
    echo.
    echo =======================================================
    echo   BUILD SUCCESS! ALL TARGETS COMPILED CLEANLY:
    echo   - matching_engine.exe
    echo   - exchange_server.exe
    echo   - exchange_client.exe
    echo   - unit_tests.exe
    echo =======================================================
) else (
    echo [Build Error] Compilation failed.
)
