import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/savings_goal_model.dart';

/// Same pattern as the other services: filter by userId only, sort
/// client-side — no Firestore composite index ever required.
class SavingsGoalService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('SavingsGoals');

  Stream<List<SavingsGoalModel>> streamGoals(String userId) {
    return _collection.where('userId', isEqualTo: userId).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => SavingsGoalModel.fromDoc(
              doc.id, doc.data() as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> addGoal(SavingsGoalModel goal) async {
    await _collection.add(goal.toMap());
  }

  Future<void> updateGoal(SavingsGoalModel goal) async {
    await _collection.doc(goal.goalId).update(goal.toMap());
  }

  Future<void> deleteGoal(String goalId) async {
    await _collection.doc(goalId).delete();
  }
}
