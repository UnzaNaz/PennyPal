import 'package:cloud_firestore/cloud_firestore.dart';

/// One budget per calendar month, per user. `month` is stored as
/// 'yyyy-MM' (e.g. '2026-09') so lookups/comparisons are simple strings.
class BudgetModel {
  final String budgetId;
  final String userId;
  final String month;
  final double limitAmount;
  final double alertThreshold; // percentage, e.g. 80 = warn at 80% spent
  final bool thresholdNotified; // has the threshold alert already been sent?
  final bool exceededNotified; // has the over-budget alert already been sent?
  final DateTime createdAt;

  BudgetModel({
    required this.budgetId,
    required this.userId,
    required this.month,
    required this.limitAmount,
    required this.alertThreshold,
    this.thresholdNotified = false,
    this.exceededNotified = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'month': month,
      'limitAmount': limitAmount,
      'alertThreshold': alertThreshold,
      'thresholdNotified': thresholdNotified,
      'exceededNotified': exceededNotified,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BudgetModel.fromDoc(String id, Map<String, dynamic> map) {
    return BudgetModel(
      budgetId: id,
      userId: map['userId'] ?? '',
      month: map['month'] ?? '',
      limitAmount: (map['limitAmount'] as num?)?.toDouble() ?? 0,
      alertThreshold: (map['alertThreshold'] as num?)?.toDouble() ?? 80,
      thresholdNotified: map['thresholdNotified'] ?? false,
      exceededNotified: map['exceededNotified'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  BudgetModel copyWith({
    double? limitAmount,
    double? alertThreshold,
    bool? thresholdNotified,
    bool? exceededNotified,
  }) {
    return BudgetModel(
      budgetId: budgetId,
      userId: userId,
      month: month,
      limitAmount: limitAmount ?? this.limitAmount,
      alertThreshold: alertThreshold ?? this.alertThreshold,
      thresholdNotified: thresholdNotified ?? this.thresholdNotified,
      exceededNotified: exceededNotified ?? this.exceededNotified,
      createdAt: createdAt,
    );
  }
}
