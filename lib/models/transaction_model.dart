import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType { income, expense }

extension TransactionTypeX on TransactionType {
  String get value => this == TransactionType.income ? 'income' : 'expense';

  static TransactionType fromString(String value) {
    return value == 'income' ? TransactionType.income : TransactionType.expense;
  }
}

class TransactionModel {
  final String transactionId;
  final String userId;
  final TransactionType type;
  final double amount;
  final String category; // expense: fixed category. income: free-text source.
  final String description;
  final DateTime date;
  final DateTime createdAt;

  TransactionModel({
    required this.transactionId,
    required this.userId,
    required this.type,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type.value,
      'amount': amount,
      'category': category,
      'description': description,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory TransactionModel.fromDoc(String id, Map<String, dynamic> map) {
    return TransactionModel(
      transactionId: id,
      userId: map['userId'] ?? '',
      type: TransactionTypeX.fromString(map['type'] ?? 'expense'),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  TransactionModel copyWith({
    double? amount,
    String? category,
    String? description,
    DateTime? date,
  }) {
    return TransactionModel(
      transactionId: transactionId,
      userId: userId,
      type: type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      createdAt: createdAt,
    );
  }
}
