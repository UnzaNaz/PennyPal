import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/learning_content_model.dart';
import '../constants/learning_content.dart';

class LearningContentService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('LearningContent');

  /// No filters or orderBy on this one at all — Admin and students both
  /// need the full collection (students filter isActive client-side),
  /// so this is the simplest possible query with zero index risk.
  Stream<List<LearningContentModel>> streamAll() {
    return _collection.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => LearningContentModel.fromDoc(
                  doc.id, doc.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<void> addContent(LearningContentModel content) async {
    await _collection.add(content.toMap());
  }

  Future<void> updateContent(LearningContentModel content) async {
    await _collection.doc(content.contentId).update(content.toMap());
  }

  Future<void> deleteContent(String contentId) async {
    await _collection.doc(contentId).delete();
  }

  /// One-tap bootstrap for a brand new project: writes the original 6
  /// static topics (from Phase 5) into Firestore, so the Learning Hub
  /// isn't empty before an Admin has added anything themselves.
  Future<void> seedDefaults() async {
    for (final topic in learningTopics) {
      await _collection.add({
        'title': topic.title,
        'topic': topic.id,
        'teaser': topic.teaser,
        'body': topic.body,
        'isActive': true,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      });
    }
  }
}
