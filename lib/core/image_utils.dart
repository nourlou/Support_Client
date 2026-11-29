import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int kMaxAttachmentBytes = 500 * 1024;

/// Redimensionne (1280 px max) et recompresse en JPEG jusqu'à passer sous 500 Ko.
/// Retourne null si l'image est illisible ou reste trop lourde.
/// Fonction de premier niveau : utilisable avec compute().
Uint8List? compressImage(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;

  var image = decoded;
  const maxSide = 1280;
  if (image.width > maxSide || image.height > maxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: maxSide)
        : img.copyResize(image, height: maxSide);
  }

  for (final quality in const [80, 65, 50, 35]) {
    final out = Uint8List.fromList(img.encodeJpg(image, quality: quality));
    if (out.length <= kMaxAttachmentBytes) return out;
  }
  return null;
}