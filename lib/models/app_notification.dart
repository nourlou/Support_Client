import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum NotifType {
  reply(Icons.chat_bubble, Color(0xFFE8554E)),
  status(Icons.check_circle, Color(0xFF3DDC84)),
  reminder(Icons.notifications_active, Color(0xFF4535C9)),
  account(Icons.lock, Color(0xFF4535C9));

  final IconData icon;
  final Color color;
  const NotifType(this.icon, this.color);

  static NotifType parse(String? v) =>
      values.firstWhere((t) => t.name == v, orElse: () => reminder);
}

class AppNotification {
  final String id;
  final NotifType type;
  final String title;
  final String body;
  final String? ticketId;
  final bool read;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.ticketId,
    required this.read,
    required this.createdAt,
  });

  factory AppNotification.fromDoc(
      QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return AppNotification(
      id: d.id,
      type: NotifType.parse(m['type']),
      title: m['title'] ?? '',
      body: m['body'] ?? '',
      ticketId: m['ticketId'],
      read: m['read'] == true,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}