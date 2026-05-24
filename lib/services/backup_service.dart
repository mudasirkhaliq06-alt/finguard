import 'dart:convert';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:finguard/models/transaction_item.dart';

class BackupService {
  BackupService(this._storage);

  final FirebaseStorage _storage;

  Future<void> backupTransactions(String userId, List<TransactionItem> transactions) async {
    final ref = _storage.ref('backups/$userId/transactions.json');
    final payload = jsonEncode(transactions.map((e) => e.toMap()).toList());
    await ref.putString(payload);
  }
}
