import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

class BotState extends Equatable {
  final bool isActive;
  final int tradesExecuted;
  final String lastSignal;

  const BotState({
    this.isActive = true,
    this.tradesExecuted = 15,
    this.lastSignal = 'RSI Oversold - BUY BTC',
  });

  BotState copyWith(
          {bool? isActive, int? tradesExecuted, String? lastSignal}) =>
      BotState(
        isActive: isActive ?? this.isActive,
        tradesExecuted: tradesExecuted ?? this.tradesExecuted,
        lastSignal: lastSignal ?? this.lastSignal,
      );

  @override
  List<Object?> get props => [isActive, tradesExecuted, lastSignal];
}

class BotCubit extends Cubit<BotState> {
  BotCubit() : super(const BotState());

  void toggleBot() => emit(state.copyWith(isActive: !state.isActive));
}
