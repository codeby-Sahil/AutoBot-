import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/trade_model.dart';

// State

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final PortfolioModel portfolio;
  final CoinModel btc;
  final String activeChart; // '1H' | '1D' | '1W' | '1M'

  const DashboardLoaded({
    required this.portfolio,
    required this.btc,
    required this.activeChart,
  });

  DashboardLoaded copyWith({
    PortfolioModel? portfolio,
    CoinModel? btc,
    String? activeChart,
  }) =>
      DashboardLoaded(
        portfolio: portfolio ?? this.portfolio,
        btc: btc ?? this.btc,
        activeChart: activeChart ?? this.activeChart,
      );

  @override
  List<Object?> get props => [portfolio, btc, activeChart];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override
  List<Object?> get props => [message];
}

// Cubit

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(DashboardInitial());

  Future<void> loadDashboard() async {
    emit(DashboardLoading());
    try {
      // Simulate API fetch
      await Future.delayed(const Duration(milliseconds: 600));

      const portfolio = PortfolioModel(
        totalValue: 24830.50,
        dailyChange: 1230.40,
        dailyChangePercent: 5.21,
        winTrades: 12,
        lossTrades: 3,
        winRate: 80.0,
        avgProfit: 620.0,
        invested: 14200.0,
        openPositions: 3,
        chartData: [55, 50, 45, 48, 38, 30, 35, 28, 20, 15, 18, 10],
      );

      const btc = CoinModel(
        symbol: 'BTC',
        name: 'Bitcoin',
        price: 67420.0,
        changePercent: 2.34,
        sparkline: [55, 50, 45, 48, 38, 30, 35, 28, 20, 15, 18, 10],
      );

      emit(const DashboardLoaded(
          portfolio: portfolio, btc: btc, activeChart: '1D'));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  void changeChartPeriod(String period) {
    if (state is DashboardLoaded) {
      emit((state as DashboardLoaded).copyWith(activeChart: period));
    }
  }

  Future<void> refresh() => loadDashboard();
}
