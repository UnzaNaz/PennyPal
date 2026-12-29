import 'dart:async';
import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();
  StreamSubscription<List<NotificationModel>>? _subscription;

  List<NotificationModel> notifications = [];
  String? _currentUserId;

  int get unreadCount => notifications.where((n) => !n.readStatus).length;

  void init(String userId) {
    if (_currentUserId == userId && _subscription != null) return;
    _currentUserId = userId;
    _subscription?.cancel();
    _subscription = _service.streamNotifications(userId).listen((data) {
      notifications = data;
      notifyListeners();
    });
  }

  Future<void> add({
    required String title,
    required String message,
    required String type,
  }) async {
    if (_currentUserId == null) return;
    await _service.addNotification(NotificationModel(
      notificationId: '',
      userId: _currentUserId!,
      title: title,
      message: message,
      type: type,
      createdAt: DateTime.now(),
    ));
  }

  Future<void> markAsRead(String id) => _service.markAsRead(id);

  Future<void> markAllAsRead() {
    final unreadIds = notifications.where((n) => !n.readStatus).map((n) => n.notificationId).toList();
    return _service.markAllAsRead(unreadIds);
  }

  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _currentUserId = null;
    notifications = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
