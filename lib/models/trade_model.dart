class TradeModel {
  final String id;
  final String pair;
  final TradeType type;
  final double amount;
  final double entryPrice;
  final double? exitPrice;
  final double pnl;
  final double pnlPercent;
  final DateTime timestamp;
  final TradeStatus status;

  const TradeModel({
    required this.id,
    required this.pair,
    required this.type,
    required this.amount,
    required this.entryPrice,
    this.exitPrice,
    required this.pnl,
    required this.pnlPercent,
    required this.timestamp,
    required this.status,
  });
}

enum TradeType { buy, sell }

enum TradeStatus { open, closed, cancelled }

class PortfolioModel {
  final double totalValue;
  final double dailyChange;
  final double dailyChangePercent;
  final int winTrades;
  final int lossTrades;
  final double winRate;
  final double avgProfit;
  final double invested;
  final int openPositions;
  final List<double> chartData;

  const PortfolioModel({
    required this.totalValue,
    required this.dailyChange,
    required this.dailyChangePercent,
    required this.winTrades,
    required this.lossTrades,
    required this.winRate,
    required this.avgProfit,
    required this.invested,
    required this.openPositions,
    required this.chartData,
  });
}

class CoinModel {
  final String symbol;
  final String name;
  final double price;
  final double changePercent;
  final List<double> sparkline;

  const CoinModel({
    required this.symbol,
    required this.name,
    required this.price,
    required this.changePercent,
    required this.sparkline,
  });
}
