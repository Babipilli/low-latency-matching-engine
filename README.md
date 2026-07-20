# Low-Latency Stock Exchange Matching Engine

A production-grade, highly optimized C++20 electronic stock exchange matching engine designed with **Price-Time Priority (FIFO)** execution algorithms, thread-safe concurrent processing, cross-platform TCP networking sockets, and comprehensive order lifecycle management.

This project simulates the core engine architecture used by tier-1 quantitative trading firms and exchanges (e.g. Citadel, Optiver, DRW, Jane Street, IMC).

---

## Technical Architecture & Core Principles

```text
               +-------------------------------------------------------+
               |                  TCP Client (Trader)                  |
               +-------------------------------------------------------+
                                           |
                              Socket Stream (ASCII Protocol)
                                           v
               +-------------------------------------------------------+
               |              TCP Exchange Server (Port 9090)          |
               +-------------------------------------------------------+
                                           |
                                           v
               +-------------------------------------------------------+
               |       MatchingEngine (Thread-Safe Dispatcher)        |
               +-------------------------------------------------------+
                                           |
                       +-------------------+-------------------+
                       |                                       |
                       v                                       v
        +----------------------------+           +----------------------------+
        |  OrderBook (e.g., "AAPL")  |           |  OrderBook (e.g., "NVDA")  |
        +----------------------------+           +----------------------------+
        | Bids: std::map<p, deque>   |           | Bids: std::map<p, deque>   |
        | Asks: std::map<p, deque>   |           | Asks: std::map<p, deque>   |
        | Index: std::unordered_map  |           | Index: std::unordered_map  |
        +----------------------------+           +----------------------------+
```

---

## Data Structure Analysis & Trade-offs

| Container / Data Structure | Component | Rationale & Performance Trade-offs |
| :--- | :--- | :--- |
| `std::map<double, std::deque<OrderPtr>, std::greater<double>>` | **Bids Tree** | Keeps bid price levels sorted in **descending** order. Highest buyer always sits at `begin()`. Price lookup is $O(\log N)$ where $N$ is the number of distinct price levels. |
| `std::map<double, std::deque<OrderPtr>, std::less<double>>` | **Asks Tree** | Keeps ask price levels sorted in **ascending** order. Lowest seller always sits at `begin()`. Price lookup is $O(\log N)$. |
| `std::deque<OrderPtr>` | **Price-Level Queue** | Stores resting orders at a specific price level in FIFO order. Provides **$O(1)$** push-to-back (new limit order arrival) and **$O(1)$** pop-from-front (oldest order executed first). Avoids `std::vector` reallocations. |
| `std::unordered_map<uint64_t, OrderPtr>` | **Order Index** | Hash map providing **$O(1)$ average time complexity** for order lookup by ID, enabling instant order cancellations and modifications without linear depth scanning. |
| `ThreadSafeQueue<OrderPtr>` | **Async Command Queue** | Lock-protected queue using `std::mutex` and `std::condition_variable` to decouple network socket I/O from execution matching threads. |
| `std::vector<Trade>` | **Trade Execution Log** | Dynamic array providing contiguous memory allocation and $O(1)$ append for trade history output. |

---

## Features Supported

- [x] **Limit Orders**: Place Buy/Sell orders at a fixed limit price.
- [x] **Market Orders**: Place Buy/Sell orders that execute immediately against available top-of-book depth.
- [x] **Partial Order Fills**: Automatically splits trades when buy/sell quantities differ (e.g., BUY 100 vs SELL 40 $\rightarrow$ 40 executed, 60 remaining).
- [x] **Order Cancellation**: Instant $O(1)$ lookup and removal of active resting orders.
- [x] **Order Modification**: Update price/quantity dynamically with proper priority recalculation.
- [x] **Price-Time Priority (FIFO)**: Passive price priority and time-stamped execution down to the nanosecond (`std::chrono::high_resolution_clock`).
- [x] **Thread-Safety & Concurrency**: Synchronized `OrderBook` access using `std::mutex` and worker thread pools.
- [x] **TCP Server/Client Network Interface**: Real-time socket protocol handling order submission and execution report responses.
- [x] **Thread-Safe Nanosecond Logger**: File and console logging system.
- [x] **Custom Exception Framework**: Hierarchy of engine exceptions (`OrderNotFoundException`, `DuplicateOrderException`, `InvalidOrderException`).
- [x] **Unit Testing Suite**: Automated unit tests for logic validation and multi-threaded stress testing.

---

## Folder Structure

```text
elite/
├── CMakeLists.txt         # Root CMake build orchestration file
├── build.bat              # Windows automated build script
├── README.md              # Project documentation
├── web/                   # Web Frontend Dashboard
│   ├── index.html         # Real-time Order Book Depth & Trading UI
│   ├── styles.css         # Glassmorphism & Dark Mode styling
│   └── app.js             # Interactive JavaScript Engine bridge
├── include/
│   ├── Enums.hpp          # OrderSide, OrderType, OrderStatus enums
│   ├── Order.hpp          # Core Order representation header
│   ├── Trade.hpp          # Execution Trade record header
│   ├── OrderBook.hpp      # OrderBook data structure header
│   ├── MatchingEngine.hpp # Multi-symbol engine wrapper header
│   ├── ThreadSafeQueue.hpp# Templated thread-safe FIFO queue
│   ├── TcpServer.hpp      # Network TCP Server header
│   ├── TcpClient.hpp      # Network TCP Client header
│   ├── Logger.hpp         # Nanosecond logger header
│   └── Exceptions.hpp     # Custom engine exceptions
├── src/
│   ├── Order.cpp          # Order member functions
│   ├── OrderBook.cpp      # Order book logic & matching algorithm
│   ├── MatchingEngine.cpp # Async engine worker & symbol dispatcher
│   ├── TcpServer.cpp      # Socket server implementation
│   ├── TcpClient.cpp      # Socket client implementation
│   ├── Logger.cpp         # Thread-safe logger implementation
│   ├── main.cpp           # Main interactive CLI application
│   ├── server_main.cpp    # Standalone TCP Exchange Server launcher
│   └── client_main.cpp    # Standalone TCP Exchange Client launcher
└── tests/
    └── test_matching.cpp  # Automated unit testing suite
```

---

## How Matching Works

### 1. Limit Order Matching Algorithm
When a **Buy Limit Order** arrives:
1. Compare its price against the **Lowest Ask** price in `asks.begin()`.
2. While `asks.begin()->first <= buyPrice` and `buyQty > 0`:
   - Match against the oldest seller at `asks.begin()->second.front()`.
   - Trade price = **Passive Ask Price**.
   - Trade quantity = $\min(\text{buyRemaining}, \text{sellRemaining})$.
   - Deduct quantities on both orders.
   - Pop filled orders.
3. If unfilled quantity remains, insert order into `bids[buyPrice]`.

### 2. Market Order Sweep Logic
When a **Buy Market Order** arrives:
- Ignores price bounds and sweeps sell price levels starting at `asks.begin()` until completely filled.
- Any unfulfilled market order quantity is canceled (market orders do not rest on the order book).

---

## Building and Running

### Prerequisites
* C++20 compatible compiler (`g++ 10+` or `MSVC 2019+`)
* CMake 3.16+

### 1. Build All Targets via Batch Script (Windows)
```cmd
.\build.bat
```

### 2. Build via CMake
```bash
cmake -B build
cmake --build build
```

---

## Running Executables

### 1. Interactive Matching Engine Console
```cmd
.\matching_engine.exe
```

### 2. Run Automated Unit Test Suite
```cmd
.\unit_tests.exe
```

### 3. Run TCP Network Exchange Server & Client
In Terminal 1 (Start Exchange Server):
```cmd
.\exchange_server.exe
```

In Terminal 2 (Start Trader Client):
```cmd
.\exchange_client.exe
```

Example Client Commands:
```text
exchange-client> SUBMIT BUY AAPL LIMIT 150.0 100
exchange-server response> ORDER_ACK id=7000 status=NEW remaining=100 trades=0

exchange-client> SUBMIT SELL AAPL MARKET 0.0 40
exchange-server response> ORDER_ACK id=7001 status=FILLED remaining=0 trades=1
```

---

## Future Improvements

- **Lock-Free Ring Buffer / Single-Producer Single-Consumer (SPSC) Queue**: Replace mutex locks with lock-free atomic queues (`std::atomic<size_t>`) for sub-microsecond latency.
- **Fixed-Point Decimal Arithmetic**: Replace `double` with integer ticks (e.g., fixed uint64_t cents) to eliminate binary float rounding.
- **FIX (Financial Information eXchange) Protocol Parser**: Integrate standard SBE / FIX 4.2 / FIX 5.0 protocol messages.
- **Kernel Bypass (Solarflare EF_VI / DPDK)**: Implement direct network interface bypassing kernel network stack.
