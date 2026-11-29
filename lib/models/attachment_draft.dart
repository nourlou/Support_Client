import 'dart:typed_data';

/// Fichier choisi par l'utilisateur, pas encore envoyé.
class AttachmentDraft {
  final String name;
  final Uint8List bytes;

  const AttachmentDraft({required this.name, required this.bytes});

  int get size => bytes.length;

  String get sizeLabel => size < 1024 * 1024
      ? '${(size / 1024).toStringAsFixed(0)} Ko'
      : '${(size / (1024 * 1024)).toStringAsFixed(1)} Mo';

  String get extension =>
      name.contains('.') ? name.split('.').last.toLowerCase() : '';

  bool get isImage =>
      const ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);

  String get mimeType => switch (extension) {
        'pdf' => 'application/pdf',
        'png' => 'image/png',
        'gif' => 'image/gif',
        'webp' => 'image/webp',
        'jpg' || 'jpeg' => 'image/jpeg',
        _ => 'application/octet-stream',
      };
}