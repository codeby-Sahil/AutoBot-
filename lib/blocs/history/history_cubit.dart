import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/trade_model.dart';

// State

abstract class HistoryState extends Equatable {
  const HistoryState();
  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final List<TradeModel> trades;
  final double totalPnl;
  final int totalTrades;
  final double winRate;

  const HistoryLoaded({
    required this.trades,
    required this.totalPnl,
    required this.totalTrades,
    required this.winRate,
  });

  @override
  List<Object?> get props => [trades, totalPnl, totalTrades, winRate];
}

class HistoryError extends HistoryState {
  final String message;
  const HistoryError(this.message);
  @override
  List<Object?> get props => [message];
}

// Cubit

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit() : super(HistoryInitial());

  Future<void> loadHistory() async {
    emit(HistoryLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final trades = [
        TradeModel(
          id: '1',
          pair: 'BTC/USDT',
          type: TradeType.buy,
          amount: 100,
          entryPrice: 65000,
          exitPrice: 67200,
          pnl: 6.20,
          pnlPercent: 6.2,
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          status: TradeStatus.closed,
        ),
        TradeModel(
          id: '2',
          pair: 'ETH/USDT',
          type: TradeType.sell,
          amount: 100,
          entryPrice: 3200,
          exitPrice: 3054,
          pnl: 4.80,
          pnlPercent: 4.8,
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          status: TradeStatus.closed,
        ),
        TradeModel(
          id: '3',
          pair: 'SOL/USDT',
          type: TradeType.buy,
          amount: 100,
          entryPrice: 170,
          exitPrice: 164.7,
          pnl: -3.10,
          pnlPercent: -3.1,
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          status: TradeStatus.closed,
        ),
        TradeModel(
          id: '4',
          pair: 'BNB/USDT',
          type: TradeType.buy,
          amount: 100,
          entryPrice: 420,
          exitPrice: 442.7,
          pnl: 5.40,
          pnlPercent: 5.4,
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
          status: TradeStatus.closed,
        ),
        TradeModel(
          id: '5',
          pair: 'BTC/USDT',
          type: TradeType.sell,
          amount: 250,
          entryPrice: 66000,
          exitPrice: 68900,
          pnl: 18.50,
          pnlPercent: 7.4,
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          status: TradeStatus.closed,
        ),
      ];

      final wins = trades.where((t) => t.pnl > 0).length;
      final totalPnl = trades.fold(0.0, (sum, t) => sum + t.pnl);

      emit(HistoryLoaded(
        trades: trades,
        totalPnl: totalPnl,
        totalTrades: trades.length,
        winRate: (wins / trades.length) * 100,
      ));
    } catch (e) {
      emit(HistoryError(e.toString()));
    }
  }
}
