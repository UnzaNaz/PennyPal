import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore-backed replacement for the static LearningTopic list from
/// Phase 5. Extends the roadmap's original schema (title, topic, body,
/// isActive) with a short `teaser` line for the list view — the SRS
/// explicitly notes the sample schema "can be modified during
/// implementation."
class LearningContentModel {
  final String contentId;
  final String title;
  final String topic; // free-text category label, e.g. "Budgeting"
  final String teaser;
  final String body;
  final bool isActive;
  final DateTime createdAt;

  LearningContentModel({
    required this.contentId,
    required this.title,
    required this.topic,
    required this.teaser,
    required this.body,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'topic': topic,
      'teaser': teaser,
      'body': body,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory LearningContentModel.fromDoc(String id, Map<String, dynamic> map) {
    return LearningContentModel(
      contentId: id,
      title: map['title'] ?? '',
      topic: map['topic'] ?? '',
      teaser: map['teaser'] ?? '',
      body: map['body'] ?? '',
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  LearningContentModel copyWith({
    String? title,
    String? topic,
    String? teaser,
    String? body,
    bool? isActive,
  }) {
    return LearningContentModel(
      contentId: contentId,
      title: title ?? this.title,
      topic: topic ?? this.topic,
      teaser: teaser ?? this.teaser,
      body: body ?? this.body,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
