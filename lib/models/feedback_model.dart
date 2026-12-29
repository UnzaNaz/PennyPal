import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackModel {
  final String feedbackId;
  final String userId;
  final String name;
  final String email;
  final int rating; // 1-5
  final String comment;
  final DateTime submittedAt;

  FeedbackModel({
    required this.feedbackId,
    required this.userId,
    required this.name,
    required this.email,
    required this.rating,
    required this.comment,
    required this.submittedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'rating': rating,
      'comment': comment,
      'submittedAt': Timestamp.fromDate(submittedAt),
    };
  }

  factory FeedbackModel.fromDoc(String id, Map<String, dynamic> map) {
    return FeedbackModel(
      feedbackId: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      comment: map['comment'] ?? '',
      submittedAt: (map['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
