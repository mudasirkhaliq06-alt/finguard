import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType { income, expense }

enum TransactionCategory { food, travel, shopping, bills, health, education, entertainment, other }

class TransactionItem {
  TransactionItem({
    required this.id,
    required this.userId,
    required this.amount,
    required this.note,
    required this.date,
    required this.type,
    required this.category,
    this.isSubscription = false,
  });

  final String id;
  final String userId;
  final double amount;
  final String note;
  final DateTime date;
  final TransactionType type;
  final TransactionCategory category;
  final bool isSubscription;

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'amount': amount,
        'note': note,
        'date': Timestamp.fromDate(date),
        'type': type.name,
        'category': category.name,
        'isSubscription': isSubscription,
      };

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'] as String,
      userId: map['userId'] as String,
      amount: (map['amount'] as num).toDouble(),
      note: (map['note'] ?? '') as String,
      date: (map['date'] as Timestamp).toDate(),
      type: TransactionType.values.byName(map['type'] as String),
      category: TransactionCategory.values.byName(map['category'] as String),
      isSubscription: (map['isSubscription'] ?? false) as bool,
    );
  }
}
