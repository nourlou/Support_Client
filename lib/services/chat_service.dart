import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/attachment_draft.dart';
import '../models/comment.dart';
import '../models/user.dart';

/// Messages d'un ticket : tickets/{ticketId}/comments
class ChatService {
  static CollectionReference<Map<String, dynamic>> _col(String ticketId) =>
      FirebaseFirestore.instance
          .collection('tickets')
          .doc(ticketId)
          .collection('comments');

  static Stream<List<Comment>> stream(String ticketId) => _col(ticketId)
      .orderBy('createdAt')
      .snapshots()
      .map((s) => s.docs.map(Comment.fromDoc).toList());

  static Map<String, dynamic> _base(AppUser user) => {
        'senderId': user.id,
        'senderName': user.name,
        'role': user.role == UserRole.support ? 'support' : 'client',
        'createdAt': FieldValue.serverTimestamp(),
      };

  static Future<void> sendText({
    required String ticketId,
    required AppUser user,
    required String text,
  }) {
    return _col(ticketId).add({
      ..._base(user),
      'type': 'text',
      'text': text,
    });
  }

  static Future<void> sendFile({
    required String ticketId,
    required AppUser user,
    required AttachmentDraft file,
  }) {
    return _col(ticketId).add({
      ..._base(user),
      'type': 'file',
      'text': '',
      'fileName': file.name,
      'fileSize': file.size,
      'mimeType': file.mimeType,
      'data': base64Encode(file.bytes),
    });
  }
}