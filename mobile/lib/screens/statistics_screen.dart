import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transaction.dart';
import '../providers/app_providers.dart';
import '../theme/sky_palette.dart';
import '../widgets/error_state.dart';
import '../widgets/format.dart';

enum Period { week, month, all }

class _PeriodNotifier extends Notifier<Period> {
  @override
  Period build() => Period.month;
  void set(Period p) => state = p;
}

final _periodProvider =
    NotifierProvider<_PeriodNotifier, Period>(_PeriodNotifier.new);

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sky;
    final txAsync = ref.watch(allTransactionsProvider);
    final period = ref.watch(_periodProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: txAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: ErrorState(
            error: e,
            onRetry: () => ref.invalidate(allTransactionsProvider),
          ),
        ),
        data: (all) {
          final filtered = _applyPeriod(all, period);
          final expenses = filtered.where((t) => !t.isIncome).toList();
          final topSpending = _topSpending(expenses);

          return RefreshIndicator(
            color: p.accent,
            backgroundColor: p.surface,
            onRefresh: () async {
              ref.invalidate(allTransactionsProvider);
              try {
                await ref.read(allTransactionsProvider.future);
              } catch (_) {}
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                _PeriodFilter(
                  selected: period,
                  onChanged: (v) => ref.read(_periodProvider.notifier).set(v),
                ),
                const SizedBox(height: 24),
                Container(
                  height: 240,
                  padding: const EdgeInsets.fromLTRB(8, 20, 20, 8),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.border),
                  ),
                  child: expenses.isEmpty
                      ? Center(
                          child: Text('Belum ada pengeluaran',
                              style: TextStyle(color: p.textSecondary)))
                      : _BarChart(data: _dailyExpense(expenses)),
                ),
                const SizedBox(height: 28),
                Text('Top Spending',
                    style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                if (topSpending.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text('Belum ada data',
                          style: TextStyle(color: p.textSecondary)),
                    ),
                  )
                else
                  ...topSpending.map((e) => _TopRow(
                        name: e.key,
                        amount: e.value,
                        fraction: e.value / topSpending.first.value,
                      )),
              ],
            ),
          );
        },
      ),
    );
  }

  List<TransactionModel> _applyPeriod(List<TransactionModel> all, Period p) {
    if (p == Period.all) return all;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final from = p == Period.week
        ? today.subtract(const Duration(days: 6))
        : DateTime(now.year, now.month, 1);
    return all.where((t) => !t.transactionDate.isBefore(from)).toList();
  }

  Map<int, double> _dailyExpense(List<TransactionModel> expenses) {
    // Aggregate by weekday (1=Mon..7=Sun) for a compact bar chart.
    final map = <int, double>{for (var i = 1; i <= 7; i++) i: 0};
    for (final t in expenses) {
      map[t.transactionDate.weekday] =
          (map[t.transactionDate.weekday] ?? 0) + t.amount;
    }
    return map;
  }

  List<MapEntry<String, double>> _topSpending(
      List<TransactionModel> expenses) {
    final map = <String, double>{};
    for (final t in expenses) {
      final name = t.category?.name ?? 'Lainnya';
      map[name] = (map[name] ?? 0) + t.amount;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(5).toList();
  }
}

class _PeriodFilter extends StatelessWidget {
  final Period selected;
  final ValueChanged<Period> onChanged;

  const _PeriodFilter({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    const labels = {
      Period.week: 'Minggu',
      Period.month: 'Bulan',
      Period.all: 'Semua',
    };
    return Row(
      children: Period.values.map((v) {
        final active = v == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(v),
            behavior: HitTestBehavior.opaque,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: active ? p.accent : p.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: active ? p.accent : p.border),
              ),
              child: Center(
                child: Text(
                  labels[v]!,
                  style: TextStyle(
                    color: active ? p.onAccent : p.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _BarChart extends StatelessWidget {
  final Map<int, double> data;
  const _BarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final peak = data.values.isEmpty
        ? 0.0
        : data.values.reduce((a, b) => a > b ? a : b);
    final maxY = peak == 0 ? 1.0 : peak * 1.2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, _, rod, _) => BarTooltipItem(
              formatRupiah(rod.toY),
              TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) {
                final i = value.toInt();
                if (i < 1 || i > 7) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(days[i - 1],
                      style:
                          TextStyle(color: p.textSecondary, fontSize: 11)),
                );
              },
            ),
          ),
        ),
        barGroups: data.entries
            .map((e) => BarChartGroupData(x: e.key, barRods: [
                  BarChartRodData(
                    toY: e.value,
                    color: p.accent,
                    width: 16,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ]))
            .toList(),
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  final String name;
  final double amount;
  final double fraction;

  const _TopRow({
    required this.name,
    required this.amount,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: TextStyle(color: p.textPrimary)),
              Text(formatRupiah(amount),
                  style: TextStyle(
                      color: p.textPrimary, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: p.border.withValues(alpha: 0.5),
              valueColor: AlwaysStoppedAnimation<Color>(p.expense),
            ),
          ),
        ],
      ),
    );
  }
}
