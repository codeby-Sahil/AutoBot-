# AutoTrade - Crypto Auto Trading App

Flutter app with **Bloc State Management** for automated crypto trading.

## Project Structure

```
lib/
├── main.dart                   # App entry + MultiBlocProvider
├── theme/
│   └── app_theme.dart          # Dark theme + color tokens
├── models/
│   └── trade_model.dart        # TradeModel, PortfolioModel, CoinModel
├── blocs/
│   ├── dashboard/
│   │   └── dashboard_cubit.dart   # Portfolio + chart state
│   ├── trade/
│   │   └── trade_cubit.dart       # Buy/Sell + strategy state
│   ├── history/
│   │   └── history_cubit.dart     # Trade history state
│   └── bot/
│       └── bot_cubit.dart         # Bot on/off state
└── screens/
    ├── home_screen.dart        # Bottom nav + IndexedStack
    ├── dashboard_screen.dart   # Portfolio + BTC chart
    ├── trade_screen.dart       # Buy/Sell panel
    └── history_screen.dart     # Trade history
```

## Bloc Architecture

| Cubit            | State                        | Events                              |
|------------------|------------------------------|-------------------------------------|
| DashboardCubit   | portfolio, btcPrice, chart   | loadDashboard, changeChartPeriod    |
| TradeCubit       | strategy, amount, sl/tp      | selectStrategy, selectAmount, trade |
| HistoryCubit     | trades, totalPnl, winRate    | loadHistory                         |
| BotCubit         | isActive, tradesExecuted     | toggleBot                           |

## Setup

```bash
flutter pub get
flutter run
```

## Dependencies

```yaml
flutter_bloc: ^8.1.3     # State management
equatable: ^2.0.5         # Value equality for states  
fl_chart: ^0.65.0         # Line charts
intl: ^0.18.1             # Date formatting
```

## Next Steps (Production)

- Connect real exchange API (Binance, Bybit)
- WebSocket for live price feeds
- Push notifications for trade alerts
- Secure storage for API keys
- Backtesting engine
