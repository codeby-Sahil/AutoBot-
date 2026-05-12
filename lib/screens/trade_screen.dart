import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/trade/trade_cubit.dart';
import '../models/order_model.dart';
import '../theme/app_theme.dart';

class TradeScreen extends StatelessWidget {
  const TradeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<TradeCubit, TradeState>(
      listener: (context, state) {
        if (state.status == TradeStatus.success &&
            state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.successMessage!),
            backgroundColor: AppTheme.greenColor.withValues(alpha: 0.9),
            behavior: SnackBarBehavior.floating,
          ));
        }
        if (state.status == TradeStatus.error && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.errorMessage!),
            backgroundColor: AppTheme.redColor.withValues(alpha: 0.9),
            behavior: SnackBarBehavior.floating,
          ));
        }
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _DemoLabels(),
          SizedBox(height: 12),
          _MiniChartCard(),
          SizedBox(height: 12),
          _TradePanel(),
          SizedBox(height: 12),
          _RRCard(),
          SizedBox(height: 12),
          _OrdersStreamCard(),
        ],
      ),
    );
  }
}

class _DemoLabels extends StatelessWidget {
  const _DemoLabels();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        _ModeBadge(
          label: '\u{1F7E2} Demo Mode',
          color: AppTheme.greenColor,
        ),
        SizedBox(width: 8),
        _ModeBadge(
          label: '\u{1F7E1} Paper Trading',
          color: AppTheme.amberColor,
        ),
      ],
    );
  }
}

class _ModeBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _ModeBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _MiniChartCard extends StatelessWidget {
  const _MiniChartCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('BTC/USDT',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('\$67,420',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Courier',
                    color: AppTheme.greenColor)),
            Text('+2.34%',
                style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.greenColor,
                    fontFamily: 'Courier')),
          ]),
        ],
      ),
    );
  }
}

class _TradePanel extends StatelessWidget {
  const _TradePanel();

  static const _amounts = [50.0, 100.0, 250.0, 500.0];
  static const _strategyLabels = {
    TradingStrategy.rsi: 'RSI',
    TradingStrategy.macd: 'MACD',
    TradingStrategy.bollinger: 'Bollinger',
    TradingStrategy.emaCross: 'EMA Cross',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TradeCubit, TradeState>(
      builder: (context, state) {
        final cubit = context.read<TradeCubit>();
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
              // Header
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Auto Strategy',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                _AutoTradeButton(
                  isRunning: state.isAutoEnabled,
                  onTap: cubit.toggleAutoTrade,
                ),
              ]),
              const SizedBox(height: 12),
              _AutoTradeSummary(state: state),
              const SizedBox(height: 14),

              // Strategy chips
              Row(
                  children: _strategyLabels.entries.map((e) {
                final selected = state.selectedStrategy == e.key;
                return Expanded(
                    child: GestureDetector(
                  onTap: () => cubit.selectStrategy(e.key),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppTheme.amberColor.withValues(alpha: 0.08)
                          : AppTheme.surfaceColor,
                      border: Border.all(
                        color: selected
                            ? AppTheme.amberColor
                            : AppTheme.borderColor,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(e.value,
                        style: TextStyle(
                          fontSize: 11,
                          color: selected
                              ? AppTheme.amberColor
                              : AppTheme.mutedColor,
                        )),
                  ),
                ));
              }).toList()),
              const SizedBox(height: 12),

              // Amount label
              const Text('Amount per trade (USDT)',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.mutedColor,
                    fontFamily: 'Courier',
                  )),
              const SizedBox(height: 8),

              // Amount chips
              Row(
                  children: _amounts.map((amount) {
                final selected = state.selectedAmount == amount;
                return Expanded(
                    child: GestureDetector(
                  onTap: () => cubit.selectAmount(amount),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppTheme.blueColor.withValues(alpha: 0.08)
                          : AppTheme.surfaceColor,
                      border: Border.all(
                        color: selected
                            ? AppTheme.blueColor
                            : AppTheme.borderColor,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text('\$${amount.toInt()}',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Courier',
                          color: selected
                              ? AppTheme.blueColor
                              : AppTheme.mutedColor,
                        )),
                  ),
                ));
              }).toList()),
              const SizedBox(height: 12),

              // Stop Loss / Take Profit
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  border: Border.all(color: AppTheme.borderColor),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Stop Loss',
                        style: TextStyle(
                            fontSize: 11, color: AppTheme.mutedColor)),
                    Text('-${state.stopLossPercent.toStringAsFixed(1)}%',
                        style: const TextStyle(
                            fontSize: 13,
                            fontFamily: 'Courier',
                            color: AppTheme.redColor)),
                    const Text('Take Profit',
                        style: TextStyle(
                            fontSize: 11, color: AppTheme.mutedColor)),
                    Text('+${state.takeProfitPercent.toStringAsFixed(1)}%',
                        style: const TextStyle(
                            fontSize: 13,
                            fontFamily: 'Courier',
                            color: AppTheme.greenColor)),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Buy / Sell buttons
              Row(children: [
                Expanded(
                    child: _TradeButton(
                  label: 'BUY / LONG',
                  color: AppTheme.greenColor,
                  isLoading: state.status == TradeStatus.loading,
                  onTap: () => cubit.placeBuy('BTC/USDT'),
                )),
                const SizedBox(width: 10),
                Expanded(
                    child: _TradeButton(
                  label: 'SELL / SHORT',
                  color: AppTheme.redColor,
                  isLoading: state.status == TradeStatus.loading,
                  onTap: () => cubit.placeSell('BTC/USDT'),
                )),
              ]),
              if (state.autoSignalMessage != null) ...[
                const SizedBox(height: 12),
                _TradeStatusBanner(
                  message: state.autoSignalMessage!,
                  color: state.isAutoEnabled
                      ? AppTheme.amberColor
                      : AppTheme.mutedColor,
                ),
              ],
              if (state.status == TradeStatus.success &&
                  state.successMessage != null) ...[
                const SizedBox(height: 12),
                _TradeStatusBanner(
                  message: state.successMessage!,
                  color: AppTheme.greenColor,
                ),
              ],
              if (state.status == TradeStatus.error &&
                  state.errorMessage != null) ...[
                const SizedBox(height: 12),
                _TradeStatusBanner(
                  message: state.errorMessage!,
                  color: AppTheme.redColor,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AutoTradeButton extends StatelessWidget {
  final bool isRunning;
  final VoidCallback onTap;

  const _AutoTradeButton({
    required this.isRunning,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isRunning ? AppTheme.amberColor : AppTheme.greenColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          border: Border.all(color: color.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          isRunning
              ? '\u23F8 Stop Auto Trade'
              : '\u25B6 Start Auto Trade',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _AutoTradeSummary extends StatelessWidget {
  final TradeState state;

  const _AutoTradeSummary({required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _InfoPill(
        label: 'Status',
        value: state.isAutoEnabled ? 'Running' : 'Stopped',
        color: state.isAutoEnabled ? AppTheme.greenColor : AppTheme.mutedColor,
      ),
      const SizedBox(width: 8),
      _InfoPill(
        label: 'Last Trade',
        value: state.lastAutoAction ?? 'None',
        color: state.lastAutoAction == 'SELL'
            ? AppTheme.redColor
            : state.lastAutoAction == 'BUY'
                ? AppTheme.greenColor
                : AppTheme.mutedColor,
      ),
    ]);
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          border: Border.all(color: AppTheme.borderColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppTheme.mutedColor),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFamily: 'Courier',
            ),
          ),
        ]),
      ),
    );
  }
}

class _TradeButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;

  const _TradeButton({
    required this.label,
    required this.color,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: color))
            : Text(label,
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: color)),
      ),
    );
  }
}

class _TradeStatusBanner extends StatelessWidget {
  final String message;
  final Color color;

  const _TradeStatusBanner({
    required this.message,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _RRCard extends StatelessWidget {
  const _RRCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TradeCubit, TradeState>(
      builder: (context, state) => Row(children: [
        _MiniStat('+${state.takeProfitPercent.toStringAsFixed(1)}%',
            'Take Profit', AppTheme.greenColor),
        const SizedBox(width: 8),
        _MiniStat('-${state.stopLossPercent.toStringAsFixed(1)}%', 'Stop Loss',
            AppTheme.redColor),
        const SizedBox(width: 8),
        _MiniStat('${state.rrRatio.toStringAsFixed(1)}:1', 'R/R Ratio',
            AppTheme.amberColor),
      ]),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _MiniStat(this.value, this.label, this.color);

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
                    fontSize: 16,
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

class _OrdersStreamCard extends StatelessWidget {
  const _OrdersStreamCard();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _OrdersCardShell(
            child: _OrdersMessage(
              message: 'Unable to load orders',
              color: AppTheme.redColor,
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _OrdersCardShell(
            child: Center(
              child: CircularProgressIndicator(color: AppTheme.greenColor),
            ),
          );
        }

        final orders = snapshot.data?.docs
                .map(OrderModel.fromFirestore)
                .toList() ??
            [];

        if (orders.isEmpty) {
          return const _OrdersCardShell(
            child: Column(
              children: [
                _OrdersSummary(totalOrders: 0, lastTrade: 'None'),
                SizedBox(height: 12),
                _OrdersMessage(
                  message: 'No orders yet',
                  color: AppTheme.mutedColor,
                ),
              ],
            ),
          );
        }

        final lastOrder = orders.last;

        return _OrdersCardShell(
          child: Column(
            children: [
              _OrdersSummary(
                totalOrders: orders.length,
                lastTrade: '${lastOrder.side.label} ${lastOrder.symbol}',
              ),
              const SizedBox(height: 12),
              ...orders.map((order) => _OrderItem(order: order)),
              const SizedBox(height: 12),
              _OrderLogs(orders: orders),
            ],
          ),
        );
      },
    );
  }
}

class _OrdersSummary extends StatelessWidget {
  final int totalOrders;
  final String lastTrade;

  const _OrdersSummary({
    required this.totalOrders,
    required this.lastTrade,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _InfoPill(
        label: 'Total Orders',
        value: totalOrders.toString(),
        color: AppTheme.blueColor,
      ),
      const SizedBox(width: 8),
      _InfoPill(
        label: 'Last Trade',
        value: lastTrade,
        color: lastTrade.startsWith('SELL')
            ? AppTheme.redColor
            : lastTrade.startsWith('BUY')
                ? AppTheme.greenColor
                : AppTheme.mutedColor,
      ),
    ]);
  }
}

class _OrdersCardShell extends StatelessWidget {
  final Widget child;

  const _OrdersCardShell({required this.child});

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
          const Text(
            'Live Orders',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _OrderLogs extends StatelessWidget {
  final List<OrderModel> orders;

  const _OrderLogs({required this.orders});

  @override
  Widget build(BuildContext context) {
    final logs = orders.reversed.take(3).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border.all(color: AppTheme.borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text(
          'Logs',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...logs.map((order) => _OrderLogItem(order: order)),
      ]),
    );
  }
}

class _OrderLogItem extends StatelessWidget {
  final OrderModel order;

  const _OrderLogItem({required this.order});

  @override
  Widget build(BuildContext context) {
    final message = switch (order.status) {
      OrderStatus.pending => 'Order Placed',
      OrderStatus.success => 'Target Hit',
      OrderStatus.failed => 'Order Failed',
    };
    final color = switch (order.status) {
      OrderStatus.pending => AppTheme.amberColor,
      OrderStatus.success => AppTheme.greenColor,
      OrderStatus.failed => AppTheme.redColor,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$message - ${order.side.label} ${order.symbol}',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontFamily: 'Courier',
            ),
          ),
        ),
      ]),
    );
  }
}

class _OrderItem extends StatelessWidget {
  final OrderModel order;

  const _OrderItem({required this.order});

  @override
  Widget build(BuildContext context) {
    final sideColor = order.side == OrderSide.buy
        ? AppTheme.greenColor
        : AppTheme.redColor;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.borderColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 34,
            decoration: BoxDecoration(
              color: sideColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              order.side.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                fontFamily: 'Courier',
                color: sideColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.symbol,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Qty ${order.qty}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.mutedColor,
                    fontFamily: 'Courier',
                  ),
                ),
              ],
            ),
          ),
          _OrderStatusPill(status: order.status),
        ],
      ),
    );
  }
}

class _OrderStatusPill extends StatelessWidget {
  final OrderStatus status;

  const _OrderStatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.pending => AppTheme.amberColor,
      OrderStatus.success => AppTheme.greenColor,
      OrderStatus.failed => AppTheme.redColor,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == OrderStatus.pending) ...[
            SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersMessage extends StatelessWidget {
  final String message;
  final Color color;

  const _OrdersMessage({
    required this.message,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
