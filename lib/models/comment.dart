import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Un message du fil de discussion (texte ou fichier).
class Comment {
  final String id;
  final String senderId;
  final String senderName;
  final bool fromSupport;
  final String type; // 'text' | 'file'
  final String text;
  final String fileName;
  final String mimeType;
  final int fileSize;
  final String dataBase64;
  final DateTime createdAt;
  final bool pending; // pas encore confirmé par le serveur

  Comment({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.fromSupport,
    required this.type,
    required this.text,
    required this.fileName,
    required this.mimeType,
    required this.fileSize,
    required this.dataBase64,
    required this.createdAt,
    required this.pending,
  });

  bool get isFile => type == 'file';
  bool get isImage => isFile && mimeType.startsWith('image/');

  /// Décodé une seule fois par message
  late final Uint8List bytes = _decode(dataBase64);

  String get sizeLabel => fileSize < 1024 * 1024
      ? '${(fileSize / 1024).toStringAsFixed(0)} Ko'
      : '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} Mo';

  static Uint8List _decode(String s) {
    try {
      return base64Decode(s);
    } catch (_) {
      return Uint8List(0);
    }
  }

  factory Comment.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Comment(
      id: d.id,
      senderId: m['senderId'] ?? '',
      senderName: m['senderName'] ?? '',
      fromSupport: m['role'] == 'support',
      type: m['type'] ?? 'text',
      text: m['text'] ?? '',
      fileName: m['fileName'] ?? '',
      mimeType: m['mimeType'] ?? '',
      fileSize: (m['fileSize'] as num?)?.toInt() ?? 0,
      dataBase64: m['data'] ?? '',
      // null un instant juste après l'envoi (timestamp serveur en attente)
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pending: d.metadata.hasPendingWrites,
    );
  }
}