import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../blocs/history/history_cubit.dart';
import '../models/trade_model.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        if (state is HistoryLoading) {
          return const Center(
              child: CircularProgressIndicator(color: AppTheme.greenColor));
        }
        if (state is HistoryLoaded) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SummaryRow(state: state),
              const SizedBox(height: 12),
              _TradeList(trades: state.trades),
            ],
          );
        }
        return const SizedBox();
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final HistoryLoaded state;
  const _SummaryRow({required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _StatCard('+\$${state.totalPnl.toStringAsFixed(0)}', 'Total PnL',
          AppTheme.greenColor),
      const SizedBox(width: 8),
      _StatCard('${state.totalTrades}', 'Trades', AppTheme.amberColor),
      const SizedBox(width: 8),
      _StatCard('${state.winRate.toInt()}%', 'Win Rate', AppTheme.greenColor),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatCard(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(children: [
            Text(value,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Courier',
                    color: color)),
            const SizedBox(height: 3),
            Text(label,
                style:
                    const TextStyle(fontSize: 10, color: AppTheme.mutedColor)),
          ]),
        ),
      );
}

class _TradeList extends StatelessWidget {
  final List<TradeModel> trades;
  const _TradeList({required this.trades});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recent Trades',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...trades.map((t) => _TradeItem(trade: t)),
        ],
      ),
    );
  }
}

class _TradeItem extends StatelessWidget {
  final TradeModel trade;
  const _TradeItem({required this.trade});

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inHours < 24) return 'Today ${DateFormat('HH:mm').format(dt)}';
    if (diff.inDays == 1) return 'Yesterday';
    return DateFormat('MMM dd').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final isBuy = trade.type == TradeType.buy;
    final isProfit = trade.pnl >= 0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border:
            Border(bottom: BorderSide(color: AppTheme.borderColor, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: (isBuy ? AppTheme.greenColor : AppTheme.redColor)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                isBuy ? 'BUY' : 'SELL',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Courier',
                  color: isBuy ? AppTheme.greenColor : AppTheme.redColor,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trade.pair,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              Text(_formatTime(trade.timestamp),
                  style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.mutedColor,
                      fontFamily: 'Courier')),
            ]),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('\$${trade.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Courier')),
            Text(
              '${isProfit ? "+" : ""}\$${trade.pnl.toStringAsFixed(2)} ${isProfit ? "+" : ""}${trade.pnlPercent.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'Courier',
                color: isProfit ? AppTheme.greenColor : AppTheme.redColor,
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
