import 'package:cloud_firestore/cloud_firestore.dart';

/// Notifications d'un utilisateur : users/{uid}/notifications
class NotificationService {
  static DocumentReference<Map<String, dynamic>> newRef(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .doc();

  static Map<String, dynamic> build({
    required String type, // reply | status | reminder | account
    required String title,
    required String body,
    required String fromId,
    String? ticketId,
  }) =>
      {
        'type': type,
        'title': title,
        'body': body,
        'fromId': fromId,
        'ticketId': ticketId,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      };
}