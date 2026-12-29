import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/budget_model.dart';
import '../services/budget_service.dart';

/// Exposes the live budget list + the current month's budget to the UI.
/// Same init()/clear() pattern as TransactionProvider — call init() once
/// after login, clear() on logout.
class BudgetProvider extends ChangeNotifier {
  final BudgetService _service = BudgetService();
  StreamSubscription<List<BudgetModel>>? _subscription;

  List<BudgetModel> budgets = [];
  bool isLoading = false;
  String? errorMessage;
  String? _currentUserId;

  String get currentMonthKey => DateFormat('yyyy-MM').format(DateTime.now());

  BudgetModel? get currentBudget {
    for (final b in budgets) {
      if (b.month == currentMonthKey) return b;
    }
    return null;
  }

  void init(String userId) {
    if (_currentUserId == userId && _subscription != null) return;
    _currentUserId = userId;
    isLoading = true;
    _subscription?.cancel();
    _subscription = _service.streamBudgets(userId).listen(
      (data) {
        budgets = data;
        isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        errorMessage = 'Could not load your budget. Check your connection.';
        isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Creates a budget for the current month, or updates it if one
  /// already exists.
  Future<bool> saveBudget({
    required double limitAmount,
    required double alertThreshold,
  }) async {
    try {
      final existing = currentBudget;
      if (existing != null) {
        final updated = existing.copyWith(
          limitAmount: limitAmount,
          alertThreshold: alertThreshold,
          // Reset alert flags on edit — the limit/threshold changed, so
          // both alerts should be eligible to fire again against the
          // new numbers instead of staying silenced forever.
          thresholdNotified: false,
          exceededNotified: false,
        );
        await _service.updateBudget(updated);
      } else {
        final newBudget = BudgetModel(
          budgetId: '',
          userId: _currentUserId!,
          month: currentMonthKey,
          limitAmount: limitAmount,
          alertThreshold: alertThreshold,
          createdAt: DateTime.now(),
        );
        await _service.addBudget(newBudget);
      }
      return true;
    } catch (e) {
      errorMessage = 'Could not save your budget. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Marks that an alert has already been sent for this budget, so
  /// BudgetScreen's alert-trigger check doesn't fire the same
  /// notification again on every rebuild.
  Future<void> markNotified(BudgetModel budget, {bool? threshold, bool? exceeded}) async {
    final updated = budget.copyWith(
      thresholdNotified: threshold,
      exceededNotified: exceeded,
    );
    await _service.updateBudget(updated);
  }

  Future<bool> deleteCurrentBudget() async {
    final existing = currentBudget;
    if (existing == null) return true;
    try {
      await _service.deleteBudget(existing.budgetId);
      return true;
    } catch (e) {
      errorMessage = 'Could not delete budget. Please try again.';
      notifyListeners();
      return false;
    }
  }

  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _currentUserId = null;
    budgets = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
