class UserModel {
  final String userId;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String role; // "student" or "admin"
  final bool isDisabled;
  final DateTime createdAt;

  UserModel({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    this.role = 'student',
    this.isDisabled = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'mobileNumber': mobileNumber,
      'role': role,
      'isDisabled': isDisabled,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      mobileNumber: map['mobileNumber'] ?? '',
      role: map['role'] ?? 'student',
      isDisabled: map['isDisabled'] ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  UserModel copyWith({bool? isDisabled}) {
    return UserModel(
      userId: userId,
      fullName: fullName,
      email: email,
      mobileNumber: mobileNumber,
      role: role,
      isDisabled: isDisabled ?? this.isDisabled,
      createdAt: createdAt,
    );
  }
}
