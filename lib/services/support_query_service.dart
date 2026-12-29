import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/support_query_model.dart';

class SupportQueryService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('SupportQueries');

  Future<void> submitQuery(SupportQueryModel query) async {
    await _collection.add(query.toMap());
  }

  /// No filters/orderBy — Admin needs the full collection; sorted
  /// client-side to avoid any composite index requirement.
  Stream<List<SupportQueryModel>> streamAll() {
    return _collection.snapshots().map(
      (snapshot) {
        final list = snapshot.docs
            .map((doc) => SupportQueryModel.fromDoc(
                doc.id, doc.data() as Map<String, dynamic>))
            .toList();
        list.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
        return list;
      },
    );
  }

  Future<void> respondAndResolve(String queryId, String adminResponse) async {
    await _collection.doc(queryId).update({
      'status': 'resolved',
      'adminResponse': adminResponse,
    });
  }
}
