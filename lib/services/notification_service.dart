import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('Notifications');

  Stream<List<NotificationModel>> streamNotifications(String userId) {
    return _collection.where('userId', isEqualTo: userId).snapshots().map(
      (snapshot) {
        final list = snapshot.docs
            .map((doc) => NotificationModel.fromDoc(
                doc.id, doc.data() as Map<String, dynamic>))
            .toList();
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      },
    );
  }

  Future<void> addNotification(NotificationModel notification) async {
    await _collection.add(notification.toMap());
  }

  Future<void> markAsRead(String notificationId) async {
    await _collection.doc(notificationId).update({'readStatus': true});
  }

  Future<void> markAllAsRead(List<String> notificationIds) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final id in notificationIds) {
      batch.update(_collection.doc(id), {'readStatus': true});
    }
    await batch.commit();
  }
}
