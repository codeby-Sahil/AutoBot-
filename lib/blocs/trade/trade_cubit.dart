import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../consts/servers/api_service.dart';

// State

enum TradingStrategy { rsi, macd, bollinger, emaCross }

enum AutoTradeSignal { buy, sell, hold }

class TradeState extends Equatable {
  final TradingStrategy selectedStrategy;
  final double selectedAmount;
  final double stopLossPercent;
  final double takeProfitPercent;
  final bool isAutoEnabled;
  final TradeStatus status;
  final String? errorMessage;
  final String? successMessage;
  final String? lastAutoAction;
  final String? autoSignalMessage;

  const TradeState({
    this.selectedStrategy = TradingStrategy.rsi,
    this.selectedAmount = 100.0,
    this.stopLossPercent = 3.0,
    this.takeProfitPercent = 6.0,
    this.isAutoEnabled = false,
    this.status = TradeStatus.idle,
    this.errorMessage,
    this.successMessage,
    this.lastAutoAction,
    this.autoSignalMessage,
  });

  TradeState copyWith({
    TradingStrategy? selectedStrategy,
    double? selectedAmount,
    double? stopLossPercent,
    double? takeProfitPercent,
    bool? isAutoEnabled,
    TradeStatus? status,
    String? errorMessage,
    String? successMessage,
    String? lastAutoAction,
    String? autoSignalMessage,
  }) =>
      TradeState(
        selectedStrategy: selectedStrategy ?? this.selectedStrategy,
        selectedAmount: selectedAmount ?? this.selectedAmount,
        stopLossPercent: stopLossPercent ?? this.stopLossPercent,
        takeProfitPercent: takeProfitPercent ?? this.takeProfitPercent,
        isAutoEnabled: isAutoEnabled ?? this.isAutoEnabled,
        status: status ?? this.status,
        errorMessage: errorMessage,
        successMessage: successMessage,
        lastAutoAction: lastAutoAction ?? this.lastAutoAction,
        autoSignalMessage: autoSignalMessage ?? this.autoSignalMessage,
      );

  double get rrRatio => takeProfitPercent / stopLossPercent;

  @override
  List<Object?> get props => [
        selectedStrategy,
        selectedAmount,
        stopLossPercent,
        takeProfitPercent,
        isAutoEnabled,
        status,
        errorMessage,
        successMessage,
        lastAutoAction,
        autoSignalMessage,
      ];
}

enum TradeStatus { idle, loading, success, error }

// Cubit

class TradeCubit extends Cubit<TradeState> {
  final ApiService _apiService;
  Timer? _autoTradeTimer;
  bool _isAutoTickRunning = false;
  String? _lastAutoAction;

  TradeCubit({ApiService? apiService})
      : _apiService = apiService ?? ApiService(),
        super(const TradeState());

  void selectStrategy(TradingStrategy strategy) {
    emit(state.copyWith(selectedStrategy: strategy));
  }

  void selectAmount(double amount) {
    emit(state.copyWith(selectedAmount: amount));
  }

  void updateStopLoss(double percent) {
    emit(state.copyWith(stopLossPercent: percent));
  }

  void updateTakeProfit(double percent) {
    emit(state.copyWith(takeProfitPercent: percent));
  }

  void toggleAutoTrade() {
    state.isAutoEnabled ? stopAutoTrade() : startAutoTrade();
  }

  void startAutoTrade({String pair = 'BTC/USDT'}) {
    if (_autoTradeTimer != null) return;

    // 1. Start auto mode from the UI button.
    emit(state.copyWith(
      isAutoEnabled: true,
      autoSignalMessage: 'Auto trade is running',
      errorMessage: null,
      successMessage: null,
    ));

    // 2. Create a timer that checks for a new signal every 4 seconds.
    _autoTradeTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _runAutoTradeTick(pair),
    );

    _runAutoTradeTick(pair);
  }

  void stopAutoTrade() {
    // 6. Stop button cancels the timer and leaves manual trading available.
    _autoTradeTimer?.cancel();
    _autoTradeTimer = null;
    _isAutoTickRunning = false;

    emit(state.copyWith(
      isAutoEnabled: false,
      autoSignalMessage: 'Auto trade stopped',
    ));
  }

  Future<void> placeBuy(String pair) async {
    await placeOrder(pair: pair, side: 'BUY');
  }

  Future<void> placeSell(String pair) async {
    await placeOrder(pair: pair, side: 'SELL');
  }

  Future<void> placeOrder({
    required String pair,
    required String side,
  }) async {
    final qty = state.selectedAmount.toInt();

    emit(state.copyWith(
      status: TradeStatus.loading,
      errorMessage: null,
      successMessage: null,
    ));

    try {
      await _apiService.placeOrder(pair, qty, side);

      emit(state.copyWith(
        status: TradeStatus.success,
        successMessage: 'Order Placed: $side $qty on $pair',
      ));

      await Future.delayed(const Duration(seconds: 2));

      if (!isClosed) {
        emit(state.copyWith(
          status: TradeStatus.idle,
          successMessage: null,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: TradeStatus.error,
        errorMessage: 'Order Failed: ${_formatOrderError(e)}',
      ));
    }
  }

  Future<void> _runAutoTradeTick(String pair) async {
    if (_isAutoTickRunning || state.status == TradeStatus.loading) return;

    _isAutoTickRunning = true;

    try {
      // 3. Get the signal. Replace this method with a backend strategy call later
      // if your strategy runs on the server.
      final signal = _getLocalSignal();

      if (signal == AutoTradeSignal.hold) {
        emit(state.copyWith(autoSignalMessage: 'Waiting for signal'));
        return;
      }

      final side = signal == AutoTradeSignal.buy ? 'BUY' : 'SELL';

      // 5. Prevent duplicate orders by skipping the same action repeatedly.
      if (_lastAutoAction == side) {
        emit(state.copyWith(
          autoSignalMessage: 'Duplicate $side signal skipped',
          lastAutoAction: _lastAutoAction,
        ));
        return;
      }

      _lastAutoAction = side;
      emit(state.copyWith(
        autoSignalMessage: 'Auto signal: $side',
        lastAutoAction: _lastAutoAction,
      ));

      // 4. Trigger the same order flow used by the manual BUY/SELL buttons.
      await placeOrder(pair: pair, side: side);
    } finally {
      _isAutoTickRunning = false;
    }
  }

  AutoTradeSignal _getLocalSignal() {
    final second = DateTime.now().second;

    if (second % 5 == 0) return AutoTradeSignal.buy;
    if (second % 7 == 0) return AutoTradeSignal.sell;

    return AutoTradeSignal.hold;
  }

  String _formatOrderError(Object error) {
    if (error is DioException) {
      final responseData = error.response?.data;

      if (responseData is Map<String, dynamic>) {
        final message = responseData['message'] ?? responseData['error'];
        if (message != null) {
          return message.toString();
        }
      }

      if (responseData is String && responseData.isNotEmpty) {
        return responseData;
      }

      return error.message ?? 'Unable to place order';
    }

    return error.toString();
  }

  @override
  Future<void> close() {
    _autoTradeTimer?.cancel();
    return super.close();
  }
}
