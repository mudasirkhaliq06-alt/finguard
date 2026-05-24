import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finguard/models/transaction_item.dart';
import 'package:finguard/providers/auth_provider.dart';
import 'package:finguard/services/transaction_service.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final transactionServiceProvider = Provider<TransactionService>((ref) {
  return TransactionService(ref.watch(firestoreProvider));
});

final transactionsProvider = StreamProvider<List<TransactionItem>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  return ref.watch(transactionServiceProvider).watchTransactions(user.uid);
});

final monthlyExpenseProvider = Provider<double>((ref) {
  final tx = ref.watch(transactionsProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return tx
      .where((e) => e.type == TransactionType.expense && e.date.year == now.year && e.date.month == now.month)
      .fold<double>(0, (sum, item) => sum + item.amount);
});

final monthlyIncomeProvider = Provider<double>((ref) {
  final tx = ref.watch(transactionsProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return tx
      .where((e) => e.type == TransactionType.income && e.date.year == now.year && e.date.month == now.month)
      .fold<double>(0, (sum, item) => sum + item.amount);
});
