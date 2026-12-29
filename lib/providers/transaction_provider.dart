import 'dart:async';
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

/// Exposes the live transaction list + computed totals to the UI via
/// Provider. Subscribes to Firestore in real time via init() — call once
/// after login (Dashboard does this in initState). Screens call methods
/// here; they never call TransactionService directly.
class TransactionProvider extends ChangeNotifier {
  final TransactionService _service = TransactionService();
  StreamSubscription<List<TransactionModel>>? _subscription;

  List<TransactionModel> transactions = [];
  bool isLoading = false;
  String? errorMessage;
  String? _currentUserId;

  double get totalIncome => transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  /// Call once after login. Safe to call again if userId is unchanged —
  /// it will not create a duplicate subscription.
  void init(String userId) {
    if (_currentUserId == userId && _subscription != null) return;
    _currentUserId = userId;
    isLoading = true;
    _subscription?.cancel();
    _subscription = _service.streamTransactions(userId).listen(
      (data) {
        transactions = data;
        isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        errorMessage = 'Could not load transactions. Check your connection.';
        isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<bool> addTransaction(TransactionModel transaction) async {
    try {
      await _service.addTransaction(transaction);
      return true;
    } catch (e) {
      errorMessage = 'Could not save transaction. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTransaction(TransactionModel transaction) async {
    try {
      await _service.updateTransaction(transaction);
      return true;
    } catch (e) {
      errorMessage = 'Could not update transaction. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTransaction(String transactionId) async {
    try {
      await _service.deleteTransaction(transactionId);
      return true;
    } catch (e) {
      errorMessage = 'Could not delete transaction. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Reset when a user logs out, so the next login starts clean.
  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _currentUserId = null;
    transactions = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
