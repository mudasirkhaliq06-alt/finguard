import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finguard/models/transaction_item.dart';
import 'package:finguard/providers/transaction_provider.dart';
import 'package:finguard/widgets/finguard_scaffold.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tx = ref.watch(transactionsProvider).valueOrNull ?? [];
    final expenses = tx.where((e) => e.type == TransactionType.expense).toList();
    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);

    final grouped = <TransactionCategory, double>{};
    for (final item in expenses) {
      grouped.update(item.category, (v) => v + item.amount, ifAbsent: () => item.amount);
    }

    return FinGuardScaffold(
      title: 'Analytics',
      currentIndex: 2,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 240,
            child: PieChart(
              PieChartData(
                sections: grouped.entries
                    .map(
                      (e) => PieChartSectionData(
                        value: e.value,
                        title: '${e.key.name}\n${((e.value / (total == 0 ? 1 : total)) * 100).toStringAsFixed(0)}%',
                        radius: 80,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minY: 0,
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(12, (i) {
                      final month = i + 1;
                      final sum = tx
                          .where((e) => e.date.month == month && e.type == TransactionType.expense)
                          .fold<double>(0, (acc, e) => acc + e.amount);
                      return FlSpot(month.toDouble(), sum);
                    }),
                    isCurved: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
