import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../blocs/dashboard/dashboard_cubit.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const Center(
              child: CircularProgressIndicator(color: AppTheme.greenColor));
        }
        if (state is DashboardError) {
          return Center(
              child: Text(state.message,
                  style: const TextStyle(color: AppTheme.redColor)));
        }
        if (state is DashboardLoaded) {
          return RefreshIndicator(
            color: AppTheme.greenColor,
            onRefresh: () => context.read<DashboardCubit>().refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _PortfolioCard(portfolio: state.portfolio),
                const SizedBox(height: 12),
                _BtcChartCard(coin: state.btc, activeChart: state.activeChart),
                const SizedBox(height: 12),
                _StatsRow(portfolio: state.portfolio),
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }
}

class _PortfolioCard extends StatelessWidget {
  final dynamic portfolio;
  const _PortfolioCard({required this.portfolio});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TOTAL PORTFOLIO',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.mutedColor,
                letterSpacing: 1.2,
                fontFamily: 'Courier',
              )),
          const SizedBox(height: 6),
          Text(
            '\$${portfolio.totalValue.toStringAsFixed(2)}',
            style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                letterSpacing: -1,
                fontFamily: 'Courier',
                color: AppTheme.textColor),
          ),
          const SizedBox(height: 6),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.greenColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '+\$${portfolio.dailyChange.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.greenColor,
                    fontFamily: 'Courier'),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '+${portfolio.dailyChangePercent.toStringAsFixed(2)}% today',
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.mutedColor,
                  fontFamily: 'Courier'),
            ),
          ]),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _PortStat(
                  '${portfolio.winTrades}', 'Win Trades', AppTheme.greenColor),
              _PortStat(
                  '${portfolio.lossTrades}', 'Loss Trades', AppTheme.redColor),
              _PortStat('${portfolio.winRate.toInt()}%', 'Win Rate',
                  AppTheme.amberColor),
              _PortStat('\$${portfolio.avgProfit.toInt()}', 'Avg Profit',
                  AppTheme.blueColor),
            ],
          ),
        ],
      ),
    );
  }
}

class _PortStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _PortStat(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value,
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'Courier',
              color: color)),
      const SizedBox(height: 2),
      Text(label,
          style: const TextStyle(fontSize: 10, color: AppTheme.mutedColor)),
    ]);
  }
}

class _BtcChartCard extends StatelessWidget {
  final dynamic coin;
  final String activeChart;
  const _BtcChartCard({required this.coin, required this.activeChart});

  @override
  Widget build(BuildContext context) {
    final spots = coin.sparkline
        .asMap()
        .entries
        .map<FlSpot>((e) => FlSpot(e.key.toDouble(), (70 - e.value).toDouble()))
        .toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7931A),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: const Text('B',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                ),
                const SizedBox(width: 10),
                const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bitcoin',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15)),
                      Text('BTC/USDT',
                          style: TextStyle(
                              color: AppTheme.mutedColor,
                              fontSize: 12,
                              fontFamily: 'Courier')),
                    ]),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('\$${coin.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Courier')),
                Text('+${coin.changePercent}%',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.greenColor,
                        fontFamily: 'Courier')),
              ]),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: LineChart(LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppTheme.greenColor,
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.greenColor.withValues(alpha: 0.3),
                        AppTheme.greenColor.withValues(alpha: 0)
                      ],
                    ),
                  ),
                )
              ],
            )),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['1H', '1D', '1W', '1M']
                .map((p) => GestureDetector(
                      onTap: () =>
                          context.read<DashboardCubit>().changeChartPeriod(p),
                      child: Text(p,
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Courier',
                            color: activeChart == p
                                ? AppTheme.blueColor
                                : AppTheme.mutedColor,
                            decoration: activeChart == p
                                ? TextDecoration.underline
                                : null,
                            decorationColor: AppTheme.blueColor,
                          )),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final dynamic portfolio;
  const _StatsRow({required this.portfolio});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _MiniStat('\$${(portfolio.invested / 1000).toStringAsFixed(1)}K',
          'Invested', AppTheme.textColor),
      const SizedBox(width: 8),
      _MiniStat('${portfolio.openPositions}', 'Open Pos', AppTheme.amberColor),
      const SizedBox(width: 8),
      const _MiniStat('RSI+MA', 'Strategy', AppTheme.blueColor),
    ]);
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _MiniStat(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
            style: const TextStyle(
                fontSize: 10, color: AppTheme.mutedColor, letterSpacing: 0.5)),
      ]),
    ));
  }
}
