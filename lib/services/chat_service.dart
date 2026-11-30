import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/attachment_draft.dart';
import '../models/comment.dart';
import '../models/ticket.dart';
import '../models/user.dart';
import 'notification_service.dart';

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
    Ticket? ticket,
  }) {
    return _send(
      ticketId: ticketId,
      user: user,
      ticket: ticket,
      content: {'type': 'text', 'text': text},
      preview: text.length > 90 ? '${text.substring(0, 90)}…' : text,
    );
  }

  static Future<void> sendFile({
    required String ticketId,
    required AppUser user,
    required AttachmentDraft file,
    Ticket? ticket,
  }) {
    return _send(
      ticketId: ticketId,
      user: user,
      ticket: ticket,
      content: {
        'type': 'file',
        'text': '',
        'fileName': file.name,
        'fileSize': file.size,
        'mimeType': file.mimeType,
        'data': base64Encode(file.bytes),
      },
      preview: 'Fichier : ${file.name}',
    );
  }

  static Future<void> _send({
    required String ticketId,
    required AppUser user,
    required Map<String, dynamic> content,
    required String preview,
    Ticket? ticket,
  }) async {
    final batch = FirebaseFirestore.instance.batch();
    batch.set(_col(ticketId).doc(), {..._base(user), ...content});

    // Destinataire : le client si le support écrit, sinon l'agent affecté
    final fromSupport = user.role == UserRole.support;
    final recipient = fromSupport ? ticket?.authorId : ticket?.assignedTo;

    if (recipient != null && recipient.isNotEmpty && recipient != user.id) {
      batch.set(
        NotificationService.newRef(recipient),
        NotificationService.build(
          type: 'reply',
          title: fromSupport ? 'Réponse du support' : 'Nouveau message client',
          body: fromSupport ? preview : '${user.name} : $preview',
          fromId: user.id,
          ticketId: ticketId,
        ),
      );
    }
    await batch.commit();
  }
}