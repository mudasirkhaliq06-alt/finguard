import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:finguard/models/transaction_item.dart';
import 'package:finguard/providers/transaction_provider.dart';
import 'package:finguard/services/local_notification_service.dart';
import 'package:finguard/widgets/finguard_scaffold.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final tx = ref.watch(transactionsProvider).valueOrNull ?? [];
    final subscriptions = tx.where((t) => t.isSubscription).toList();

    return FinGuardScaffold(
      title: 'Calendar & Subscriptions',
      currentIndex: 0,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TableCalendar<TransactionItem>(
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2040),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selected, focused) => setState(() {
              _selectedDay = selected;
              _focusedDay = focused;
            }),
          ),
          const SizedBox(height: 16),
          ...subscriptions.map(
            (s) => Card(
              child: ListTile(
                title: Text('${s.note} - ${s.amount.toStringAsFixed(2)}'),
                subtitle: Text('Monthly recurring • ${s.category.name}'),
                trailing: IconButton(
                  icon: const Icon(Icons.notifications_active_outlined),
                  onPressed: () => LocalNotificationService.instance.scheduleReminder(
                    id: s.id.hashCode,
                    title: 'Subscription due',
                    body: '${s.note} payment reminder',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
