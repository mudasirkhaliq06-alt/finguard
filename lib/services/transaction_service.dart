import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finguard/models/transaction_item.dart';

class TransactionService {
  TransactionService(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String userId) =>
      _firestore.collection('users').doc(userId).collection('transactions');

  Stream<List<TransactionItem>> watchTransactions(String userId) {
    return _collection(userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((d) => TransactionItem.fromMap(d.data())).toList());
  }

  Future<void> upsertTransaction(TransactionItem transaction) {
    return _collection(transaction.userId).doc(transaction.id).set(transaction.toMap());
  }

  Future<void> deleteTransaction({required String userId, required String transactionId}) {
    return _collection(userId).doc(transactionId).delete();
  }
}
