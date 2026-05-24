import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:finguard/models/transaction_item.dart';
import 'package:finguard/providers/auth_provider.dart';
import 'package:finguard/providers/transaction_provider.dart';
import 'package:finguard/services/voice_input_service.dart';
import 'package:finguard/widgets/finguard_scaffold.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _voiceService = VoiceInputService();

  Future<void> _openEditor({TransactionItem? existing}) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    final amountCtrl = TextEditingController(text: existing?.amount.toString() ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    TransactionType type = existing?.type ?? TransactionType.expense;
    TransactionCategory category = existing?.category ?? TransactionCategory.food;
    bool subscription = existing?.isSubscription ?? false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(existing == null ? 'Add Transaction' : 'Edit Transaction', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
              const SizedBox(height: 8),
              TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Note')),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: TransactionCategory.values
                    .map((c) => ChoiceChip(label: Text(c.name), selected: category == c, onSelected: (_) => setState(() => category = c)))
                    .toList(),
              ),
              const SizedBox(height: 8),
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(value: TransactionType.income, label: Text('Income')),
                  ButtonSegment(value: TransactionType.expense, label: Text('Expense')),
                ],
                selected: {type},
                onSelectionChanged: (s) => setState(() => type = s.first),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recurring subscription'),
                value: subscription,
                onChanged: (v) => setState(() => subscription = v),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final ready = await _voiceService.initialize();
                        if (!ready) return;
                        await _voiceService.listen((text) => noteCtrl.text = text);
                      },
                      icon: const Icon(Icons.mic),
                      label: const Text('Voice Note'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        final amount = double.tryParse(amountCtrl.text.trim());
                        if (amount == null || amount <= 0) return;
                        final tx = TransactionItem(
                          id: existing?.id ?? const Uuid().v4(),
                          userId: user.uid,
                          amount: amount,
                          note: noteCtrl.text.trim(),
                          date: DateTime.now(),
                          type: type,
                          category: category,
                          isSubscription: subscription,
                        );
                        await ref.read(transactionServiceProvider).upsertTransaction(tx);
                        if (mounted) Navigator.pop(context);
                      },
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];
    final user = ref.watch(authStateProvider).valueOrNull;

    return FinGuardScaffold(
      title: 'Transactions',
      currentIndex: 1,
      floatingActionButton: FloatingActionButton(
        onPressed: _openEditor,
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (_, index) {
          final tx = transactions[index];
          return Dismissible(
            key: ValueKey(tx.id),
            background: Container(color: Colors.red),
            onDismissed: (_) {
              if (user != null) {
                ref.read(transactionServiceProvider).deleteTransaction(userId: user.uid, transactionId: tx.id);
              }
            },
            child: ListTile(
              tileColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('${tx.category.name.toUpperCase()} • ${tx.amount.toStringAsFixed(2)}'),
              subtitle: Text(tx.note),
              trailing: Icon(tx.type == TransactionType.expense ? Icons.arrow_upward : Icons.arrow_downward),
              onTap: () => _openEditor(existing: tx),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemCount: transactions.length,
      ),
    );
  }
}
