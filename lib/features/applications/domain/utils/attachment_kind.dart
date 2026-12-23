import 'dart:typed_data';

/// What the app can show of a file without handing it to another app.
enum AttachmentKind {
  image,
  pdf,

  /// Anything else (Word, Excel, archives...): opened by an app that understands it.
  other;

  static const _images = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'};

  /// The kind from the file's name (or, failing that, its link): "cv.PDF" and
  /// "https://x/y/photo.jpg?v=3" are read by their extension.
  static AttachmentKind of({String? fileName, String? url}) {
    for (final source in [fileName, url]) {
      final ext = _extension(source);
      if (ext == null) continue;
      if (ext == 'pdf') return pdf;
      if (_images.contains(ext)) return image;
      return other; // a known extension that is neither
    }
    return other;
  }

  /// True when [bytes] really are a PDF (they start with "%PDF"); a wrongly named or half-downloaded
  /// file must not be handed to the PDF renderer.
  static bool looksLikePdf(Uint8List bytes) =>
      bytes.length > 4 && bytes[0] == 0x25 && bytes[1] == 0x50 && bytes[2] == 0x44 && bytes[3] == 0x46;

  static String? _extension(String? source) {
    if (source == null || source.trim().isEmpty) return null;
    final path = Uri.tryParse(source)?.path ?? source;
    final name = path.split('/').last;
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return null;
    return name.substring(dot + 1).toLowerCase();
  }
}
