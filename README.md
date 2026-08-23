# Investo - Premium Stock Market & Investment App

Investo is a modern, minimal, and professional Flutter application designed for stock market tracking and investment management. It features a clean feature-based architecture and a highly responsive UI suitable for phones, tablets, desktop, and web.

## 🔗 Live Demo
Experience the app live in your browser:
**[https://shubham230523.github.io/Investo/](https://shubham230523.github.io/Investo/)**

## 📱 Mobile App Preview

| Splash & Login | Home (Light) | Home (Dark) |
| :---: | :---: | :---: |
| <img src="screenshots/splash_light.jpg" width="200" /> | <img src="screenshots/home_screen_light_1.jpg" width="200" /> | <img src="screenshots/home_screen_dark_1.jpg" width="200" /> |

| Stock Details | Portfolio (Light) | Portfolio (Dark) |
| :---: | :---: | :---: |
| <img src="screenshots/stock_detail_light_1.jpg" width="200" /> | <img src="screenshots/portfolio_light_1.jpg" width="200" /> | <img src="screenshots/portfolio_screen_dark_1.jpg" width="200" /> |

| Markets | Order Success | Account |
| :---: | :---: | :---: |
| <img src="screenshots/market_screen_light_1.jpg" width="200" /> | <img src="screenshots/order_success_light.jpg" width="200" /> | <img src="screenshots/account_light_1.jpg" width="200" /> |

## 🚀 Key Features

- **Dynamic Market Engine**: Real-time simulated price fluctuations and portfolio updates.
- **Advanced Portfolio Analytics**: Track invested value, current value, and returns with interactive charts and allocation breakdowns.
- **Interactive Stock Charts**: Multi-timeframe price history (1D to MAX) with tooltips and fluid animations.
- **Watchlist Management**: Multiple custom watchlists with drag-and-drop reordering.
- **Trading Simulator**: Buy and Sell stocks with pending order states and real-time balance settlement.
- **Intelligent Price Alerts**: Set triggers (e.g., Stock > ₹4,500) that generate automated system notifications.
- **Discovery Hub**: Explore Trending Stocks, Top Gainers/Losers, Upcoming IPOs, and Popular Mutual Funds.
- **Market Intelligence**: Integrated news feed with detailed financial articles.
- **Robust Persistence**: All user data (holdings, orders, settings, alerts) is persisted locally.
- **Adaptive UI**: Fully responsive layouts using NavigationBar (Mobile), NavigationRail (Tablet), and Sidebar (Desktop).
- **Design System**: Premium Material 3 implementation with full Light and Dark mode support.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router)
- **Charts**: [fl_chart](https://pub.dev/packages/fl_chart)
- **Persistence**: [SharedPreferences](https://pub.dev/packages/shared_preferences)
- **Animations**: [flutter_animate](https://pub.dev/packages/flutter_animate)
- **Styling**: Google Fonts (Plus Jakarta Sans)

## 📁 Project Structure

The project follows a clean, feature-based architecture:

```text
lib/
  ├── app/             # Application-wide providers and routing
  ├── core/            # Design system, constants, utilities, and global widgets
  ├── features/        # Feature-specific logic and UI
  │   ├── auth/        # Authentication & Login
  │   ├── home/        # Dashboard & Overview
  │   ├── markets/     # Market tracking, IPOs, Mutual Funds, News
  │   ├── orders/      # Trade order management
  │   ├── portfolio/   # Investment tracking & Analytics
  │   ├── profile/     # Account management & Price Alerts
  │   ├── search/      # Debounced stock search
  │   ├── settings/    # App preferences & Theming
  │   └── stock_details/ # Charts & Trading actions
  ├── models/          # Data entities & JSON serialization
  ├── services/        # Business logic & Repository interfaces
  ├── mock/            # Simulated data & Repository implementations
  └── main.dart        # Entry point & Theme configuration
```

## 🚦 Getting Started

1.  **Clone the repository**
2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Run the application**:
    ```bash
    flutter run
    ```
4.  **Run tests**:
    ```bash
    flutter test
    ```

## 📝 Demo Account
You can login with any email and a password of at least 6 characters.
- **Email**: `alex@example.com`
- **Password**: `password`
- **Initial Balance**: ₹1,50,000

---
*Note: This is a simulated trading application. All market data and financial transactions are simulated for demonstration purposes.*
