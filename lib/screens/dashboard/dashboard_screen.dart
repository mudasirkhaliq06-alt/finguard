import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finguard/providers/chat_provider.dart';
import 'package:finguard/providers/transaction_provider.dart';
import 'package:finguard/widgets/finguard_scaffold.dart';
import 'package:finguard/widgets/summary_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final income = ref.watch(monthlyIncomeProvider);
    final expense = ref.watch(monthlyExpenseProvider);
    final balance = income - expense;

    final alert = ref.watch(aiServiceProvider).overspendingAlert(monthlyBudget: income * .7, monthlyExpense: expense);

    return FinGuardScaffold(
      title: 'Dashboard',
      currentIndex: 0,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/transactions'),
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.55,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              SummaryCard(label: 'Balance', value: balance.toStringAsFixed(2), icon: Icons.account_balance_wallet_outlined),
              SummaryCard(label: 'Income', value: income.toStringAsFixed(2), icon: Icons.trending_up_outlined),
              SummaryCard(label: 'Expenses', value: expense.toStringAsFixed(2), icon: Icons.trending_down_outlined),
              SummaryCard(label: 'Budget Recommendation', value: (income * 0.7).toStringAsFixed(2), icon: Icons.auto_graph),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('AI Overspending Alert'),
              subtitle: Text(alert),
              trailing: const Icon(Icons.warning_amber_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              title: const Text('Subscriptions & Calendar'),
              subtitle: const Text('Track recurring payments and due dates.'),
              trailing: const Icon(Icons.calendar_month),
              onTap: () => context.go('/calendar'),
            ),
          ),
        ],
      ),
    );
  }
}
