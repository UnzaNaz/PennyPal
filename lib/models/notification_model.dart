import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String notificationId;
  final String userId;
  final String title;
  final String message;
  final String type; // 'budget_threshold' | 'budget_exceeded' | 'goal_completed'
  final bool readStatus;
  final DateTime createdAt;

  NotificationModel({
    required this.notificationId,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.readStatus = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'readStatus': readStatus,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory NotificationModel.fromDoc(String id, Map<String, dynamic> map) {
    return NotificationModel(
      notificationId: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] ?? '',
      readStatus: map['readStatus'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
