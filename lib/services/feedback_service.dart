import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/feedback_model.dart';

class FeedbackService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('Feedback');

  Future<void> submitFeedback(FeedbackModel feedback) async {
    await _collection.add(feedback.toMap());
  }

  /// No filters/orderBy — sorted client-side, same pattern as everywhere
  /// else, to avoid any composite index requirement.
  Stream<List<FeedbackModel>> streamAll() {
    return _collection.snapshots().map(
      (snapshot) {
        final list = snapshot.docs
            .map((doc) => FeedbackModel.fromDoc(
                doc.id, doc.data() as Map<String, dynamic>))
            .toList();
        list.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
        return list;
      },
    );
  }
}
