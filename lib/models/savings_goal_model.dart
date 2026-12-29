import 'package:cloud_firestore/cloud_firestore.dart';

enum GoalStatus { active, completed }

extension GoalStatusX on GoalStatus {
  String get value => this == GoalStatus.active ? 'active' : 'completed';

  static GoalStatus fromString(String value) {
    return value == 'completed' ? GoalStatus.completed : GoalStatus.active;
  }
}

class SavingsGoalModel {
  final String goalId;
  final String userId;
  final String goalName;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final double monthlyContribution;
  final GoalStatus status;
  final DateTime createdAt;

  SavingsGoalModel({
    required this.goalId,
    required this.userId,
    required this.goalName,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.monthlyContribution,
    required this.status,
    required this.createdAt,
  });

  double get progressPercent =>
      targetAmount > 0 ? (currentAmount / targetAmount * 100).clamp(0, 100) : 0;

  double get remainingAmount => (targetAmount - currentAmount).clamp(0, double.infinity);

  /// Months left based on the monthly contribution, or null if the
  /// contribution is 0 (can't estimate) or the goal is already reached.
  int? get estimatedMonthsRemaining {
    if (remainingAmount <= 0) return 0;
    if (monthlyContribution <= 0) return null;
    return (remainingAmount / monthlyContribution).ceil();
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'goalName': goalName,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'targetDate': Timestamp.fromDate(targetDate),
      'monthlyContribution': monthlyContribution,
      'status': status.value,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SavingsGoalModel.fromDoc(String id, Map<String, dynamic> map) {
    return SavingsGoalModel(
      goalId: id,
      userId: map['userId'] ?? '',
      goalName: map['goalName'] ?? '',
      targetAmount: (map['targetAmount'] as num?)?.toDouble() ?? 0,
      currentAmount: (map['currentAmount'] as num?)?.toDouble() ?? 0,
      targetDate: (map['targetDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      monthlyContribution:
          (map['monthlyContribution'] as num?)?.toDouble() ?? 0,
      status: GoalStatusX.fromString(map['status'] ?? 'active'),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  SavingsGoalModel copyWith({
    String? goalName,
    double? targetAmount,
    double? currentAmount,
    DateTime? targetDate,
    double? monthlyContribution,
    GoalStatus? status,
  }) {
    return SavingsGoalModel(
      goalId: goalId,
      userId: userId,
      goalName: goalName ?? this.goalName,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      monthlyContribution: monthlyContribution ?? this.monthlyContribution,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
