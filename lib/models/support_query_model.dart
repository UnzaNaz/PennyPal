import 'package:cloud_firestore/cloud_firestore.dart';

class SupportQueryModel {
  final String queryId;
  final String userId;
  final String subject;
  final String message;
  final String status; // 'open' or 'resolved'
  final String? adminResponse;
  final DateTime submittedAt;

  SupportQueryModel({
    required this.queryId,
    required this.userId,
    required this.subject,
    required this.message,
    this.status = 'open',
    this.adminResponse,
    required this.submittedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'subject': subject,
      'message': message,
      'status': status,
      'adminResponse': adminResponse,
      'submittedAt': Timestamp.fromDate(submittedAt),
    };
  }

  factory SupportQueryModel.fromDoc(String id, Map<String, dynamic> map) {
    return SupportQueryModel(
      queryId: id,
      userId: map['userId'] ?? '',
      subject: map['subject'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'open',
      adminResponse: map['adminResponse'],
      submittedAt: (map['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  SupportQueryModel copyWith({String? status, String? adminResponse}) {
    return SupportQueryModel(
      queryId: queryId,
      userId: userId,
      subject: subject,
      message: message,
      status: status ?? this.status,
      adminResponse: adminResponse ?? this.adminResponse,
      submittedAt: submittedAt,
    );
  }
}
