import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/budget_model.dart';

/// All direct Firestore calls for the Budgets collection live here.
/// Same pattern as TransactionService: filter by userId only (no
/// orderBy), so no composite index is ever needed.
class BudgetService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('Budgets');

  Stream<List<BudgetModel>> streamBudgets(String userId) {
    return _collection.where('userId', isEqualTo: userId).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) =>
              BudgetModel.fromDoc(doc.id, doc.data() as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> addBudget(BudgetModel budget) async {
    await _collection.add(budget.toMap());
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await _collection.doc(budget.budgetId).update(budget.toMap());
  }

  Future<void> deleteBudget(String budgetId) async {
    await _collection.doc(budgetId).delete();
  }
}
