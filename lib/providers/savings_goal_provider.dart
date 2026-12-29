import 'dart:async';
import 'package:flutter/material.dart';
import '../models/savings_goal_model.dart';
import '../services/savings_goal_service.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class SavingsGoalProvider extends ChangeNotifier {
  final SavingsGoalService _service = SavingsGoalService();
  final NotificationService _notificationService = NotificationService();
  StreamSubscription<List<SavingsGoalModel>>? _subscription;

  List<SavingsGoalModel> goals = [];
  bool isLoading = false;
  String? errorMessage;
  String? _currentUserId;

  List<SavingsGoalModel> get activeGoals =>
      goals.where((g) => g.status == GoalStatus.active).toList();

  List<SavingsGoalModel> get completedGoals =>
      goals.where((g) => g.status == GoalStatus.completed).toList();

  void init(String userId) {
    if (_currentUserId == userId && _subscription != null) return;
    _currentUserId = userId;
    isLoading = true;
    _subscription?.cancel();
    _subscription = _service.streamGoals(userId).listen(
      (data) {
        goals = data;
        isLoading = false;
        notifyListeners();
        _autoArchiveCompleted();
      },
      onError: (e) {
        errorMessage = 'Could not load your goals. Check your connection.';
        isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Any active goal that has reached its target gets its status flipped
  /// to 'completed' in Firestore automatically, so it moves into Goal
  /// History without the student needing to do anything manually.
  void _autoArchiveCompleted() {
    for (final goal in goals) {
      if (goal.status == GoalStatus.active &&
          goal.currentAmount >= goal.targetAmount &&
          goal.targetAmount > 0) {
        _service.updateGoal(goal.copyWith(status: GoalStatus.completed));
        _notificationService.addNotification(NotificationModel(
          notificationId: '',
          userId: goal.userId,
          title: 'Goal completed! 🏆',
          message: 'You reached your "${goal.goalName}" savings goal — nice work!',
          type: 'goal_completed',
          createdAt: DateTime.now(),
        ));
      }
    }
  }

  Future<bool> addGoal({
    required String goalName,
    required double targetAmount,
    required double currentAmount,
    required DateTime targetDate,
    required double monthlyContribution,
  }) async {
    try {
      final goal = SavingsGoalModel(
        goalId: '',
        userId: _currentUserId!,
        goalName: goalName,
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        targetDate: targetDate,
        monthlyContribution: monthlyContribution,
        status: currentAmount >= targetAmount
            ? GoalStatus.completed
            : GoalStatus.active,
        createdAt: DateTime.now(),
      );
      await _service.addGoal(goal);
      return true;
    } catch (e) {
      errorMessage = 'Could not save the goal. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateGoal(SavingsGoalModel goal) async {
    try {
      await _service.updateGoal(goal);
      return true;
    } catch (e) {
      errorMessage = 'Could not update the goal. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Adds a contribution to an existing goal's current savings.
  Future<bool> addContribution(String goalId, double amount) async {
    try {
      final goal = goals.firstWhere((g) => g.goalId == goalId);
      final newAmount = goal.currentAmount + amount;
      final updated = goal.copyWith(
        currentAmount: newAmount,
        status: newAmount >= goal.targetAmount
            ? GoalStatus.completed
            : GoalStatus.active,
      );
      await _service.updateGoal(updated);
      return true;
    } catch (e) {
      errorMessage = 'Could not add contribution. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteGoal(String goalId) async {
    try {
      await _service.deleteGoal(goalId);
      return true;
    } catch (e) {
      errorMessage = 'Could not delete the goal. Please try again.';
      notifyListeners();
      return false;
    }
  }

  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _currentUserId = null;
    goals = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
