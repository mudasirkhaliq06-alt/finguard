import 'package:collection/collection.dart';
import 'package:finguard/models/transaction_item.dart';

class AiService {
  Future<String> askAssistant({required String prompt, required List<TransactionItem> transactions}) async {
    final expenses = transactions.where((t) => t.type == TransactionType.expense);
    final total = expenses.fold<double>(0, (sum, tx) => sum + tx.amount);
    final grouped = groupBy(expenses, (TransactionItem tx) => tx.category);
    final top = grouped.entries.sorted((a, b) => b.value.length.compareTo(a.value.length)).firstOrNull;
    final topCategory = top?.key.name ?? 'none';

    return 'Insight: You spent ${total.toStringAsFixed(2)} this month. '
        'Highest frequency category: $topCategory. '
        'Tip for "$prompt": cap weekly discretionary spending and automate savings transfers.';
  }

  String overspendingAlert({required double monthlyBudget, required double monthlyExpense}) {
    if (monthlyExpense <= monthlyBudget) return 'You are within budget.';
    final delta = monthlyExpense - monthlyBudget;
    return 'Alert: you exceeded budget by ${delta.toStringAsFixed(2)}. Reduce non-essential spending.';
  }

  double recommendedBudget({required double income, required double fixedCosts}) {
    final remaining = (income - fixedCosts).clamp(0, double.infinity);
    return remaining * 0.7;
  }
}
