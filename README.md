# 021 Trading App (Flutter)

A simulated stock trading application developed for the 021 Flutter assignment. The application includes multiple persistent watchlists, a centralized mock market feed, simulated Buy/Sell orders, wallet validation, portfolio holdings, live profit and loss (P&L), and order history.

## Features

### Watchlists
- Create, rename, and delete multiple watchlists.
- Add and remove stocks from watchlists.
- Drag and drop to reorder stocks.
- Maintain separate stock selections across watchlists.
- Open a Buy/Sell ticket by selecting a stock.

### Live Market
- Continuously updating simulated stock prices.
- Displays Last Traded Price (LTP), price change, and percentage change.
- Green and red price movement indicators.
- Configurable tick rate from 1 to 10 ticks per second per stock.
- One centralized market feed shared across all screens.

### Supported Stocks

The application includes these 10 instruments:

- RELIANCE
- TCS
- INFY
- HDFCBANK
- ICICIBANK
- SBIN
- ITC
- LT
- BHARTIARTL
- AXISBANK

### Buy and Sell Orders
- Place simulated Buy and Sell orders.
- Enter whole-number share quantities.
- Display the latest LTP and projected order value.
- Calculate order value using the latest price at submission time.
- Validate wallet balance before buying.
- Validate available holdings before selling.
- Display inline validation messages.
- Update wallet balance and holdings after successful orders.

### Portfolio and Holdings
- Display stock quantity and average purchase price.
- Show live market price and current holding value.
- Calculate unrealized profit and loss in rupees and percentage.
- Display total invested value and current portfolio value.
- Sort holdings by symbol, value, and profit/loss.
- Automatically remove holdings when their quantity reaches zero.

### Order History
- Display completed Buy and Sell orders.
- Track transaction details and order values.
- Preserve order history locally.

### Data Persistence
- Persist watchlists, wallet balance, holdings, and order history.
- Restore saved application data after restarting the application.
- Use SharedPreferences for local storage.

## Technology Stack

- Flutter
- Dart
- Provider for state management
- SharedPreferences for local persistence
- Material Design

## Requirements

- Flutter stable channel (tested with Flutter 3.50.3).
- Compatible Dart SDK.
- Chrome browser for web execution.
- Android Studio or Visual Studio Code (optional).

## Getting Started

### Clone the Repository

```bash
git clone https://github.com/ashokbhise8182/021-trading-app.git
cd 021-trading-app
```

### Install Dependencies

```bash
flutter pub get
```

### Run the Application

Run in Chrome:

```bash
flutter run -d chrome
```

Alternatively, start the web server:

```bash
flutter run -d web-server --web-port 8080
```

Open the following address in your browser:

```text
http://localhost:8080
```

No API key, external backend, or brokerage account is required.

If native platform folders are missing in a fresh checkout, generate them using:

```bash
flutter create . --platforms=android,ios,web
```

## Testing and Static Analysis

Run automated tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

Build the web application:

```bash
flutter build web
```

## Project Architecture

```text
lib/
├── main.dart
├── models/
│   └── trading_models.dart
├── services/
│   └── market_feed.dart
├── state/
│   └── trading_store.dart
└── screens/
    ├── common.dart
    ├── home_shell.dart
    ├── watchlists_screen.dart
    ├── market_screen.dart
    ├── order_ticket_screen.dart
    ├── confirmation_screen.dart
    ├── holdings_screen.dart
    └── orders_screen.dart

test/
└── widget_test.dart
```

### Architecture Details

- `MarketFeed`: Generates simulated stock price updates from a single centralized source.
- `TradingStore`: Manages market prices, watchlists, wallet balance, holdings, and order history.
- `Provider`: Makes application state available to the UI.
- `PriceCell`: Uses Provider Selector to observe price updates for individual stock symbols.
- `SharedPreferences`: Stores application data locally.
- `TradingModels`: Defines the stock, watchlist, holding, and order data models.

### Financial Calculation Approach

- Monetary values are stored as integer paise to avoid floating-point precision issues.
- Share quantities are stored as integers.
- Buy orders use the latest available LTP at submission time.
- Additional purchases update the weighted average purchase price.
- Sell orders credit the wallet with the calculated sale proceeds.

## Trading Rules

- Initial demo wallet balance: ₹10,00,000.
- A Buy order is accepted only when sufficient wallet balance is available.
- A Sell order cannot exceed the available holding quantity.
- Successful Buy orders deduct the order value from the wallet.
- Successful Sell orders credit the wallet with the sale proceeds.
- Holdings are updated after each successful transaction.
- A holding is removed when its remaining quantity becomes zero.
- All transactions and prices are simulated.

## Walkthrough Video Checklist

Record a short screen capture demonstrating the following functionality:

1. Create a second watchlist, rename it, add stocks, reorder them, and remove a stock.
2. Open Live Market and demonstrate continuously changing prices.
3. Change the market tick rate to 5 or 10 ticks per second per stock.
4. Open a stock's Buy ticket, change the quantity, and show the projected order value.
5. Place a Buy order and show the successful confirmation.
6. Open Holdings and demonstrate the updated quantity, average price, and live P&L.
7. Place a Sell order and demonstrate the updated holding quantity and wallet balance.
8. Open Orders and show the transaction history.
9. Restart the application and demonstrate that saved watchlists, wallet, holdings, and orders remain available.

## Important Notes

- This application is a frontend-only trading simulation.
- It does not connect to a real stock exchange, broker, payment provider, or live market-data service.
- All stock prices and transactions are simulated.
- The wallet balance represents demo funds and has no real monetary value.
- No real financial transactions are performed.

## Author

Ashok Bhise

GitHub: https://github.com/ashokbhise8182