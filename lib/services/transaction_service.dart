import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';

/// All direct Firestore calls for the Transactions collection live here.
/// Screens never touch Firestore directly — they go through
/// TransactionProvider, which goes through this service.
class TransactionService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('Transactions');

  /// Real-time stream of a user's transactions, newest first.
  ///
  /// Note: we deliberately filter by userId only (no Firestore `orderBy`)
  /// and sort client-side instead. Combining `where` + `orderBy` on a
  /// different field requires a manually-created composite index in
  /// Firebase, which silently breaks the query until you create it. This
  /// approach needs zero Firebase console configuration and works
  /// instantly for a dataset this size.
  Stream<List<TransactionModel>> streamTransactions(String userId) {
    return _collection.where('userId', isEqualTo: userId).snapshots().map(
      (snapshot) {
        final list = snapshot.docs
            .map((doc) => TransactionModel.fromDoc(
                doc.id, doc.data() as Map<String, dynamic>))
            .toList();
        list.sort((a, b) => b.date.compareTo(a.date)); // newest first
        return list;
      },
    );
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _collection.add(transaction.toMap());
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await _collection
        .doc(transaction.transactionId)
        .update(transaction.toMap());
  }

  Future<void> deleteTransaction(String transactionId) async {
    await _collection.doc(transactionId).delete();
  }
}
