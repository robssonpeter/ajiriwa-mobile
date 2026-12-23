import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

/// A downloaded CV: the PDF and the file name the server gave it.
class CvPdfFile {
  final Uint8List bytes;
  final String name;
  const CvPdfFile(this.bytes, this.name);
}

/// Fetches the CV's PDF from [url] with the app's signed-in client. The server answers 202 while
/// it is still making the PDF; that is asked again every [interval], up to [attempts] times.
/// Null when it is not ready by then.
Future<CvPdfFile?> fetchCvPdf(
  ApiClient api,
  String url, {
  int attempts = 12,
  Duration interval = const Duration(seconds: 5),
}) async {
  for (var i = 0; i < attempts; i++) {
    final response = await api.dio.get<List<int>>(
      url,
      options: Options(
        responseType: ResponseType.bytes,
        receiveTimeout: const Duration(seconds: 120),
        // 202 (still preparing) is an answer here, not an error
        validateStatus: (status) => status != null && status < 400,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    if (response.statusCode == 200 && isPdf(bytes)) {
      return CvPdfFile(bytes, fileNameFrom(response.headers.value('content-disposition')));
    }
    if (i + 1 < attempts) await Future<void>.delayed(interval);
  }
  return null;
}

bool isPdf(Uint8List bytes) =>
    bytes.length > 4 && bytes[0] == 0x25 && bytes[1] == 0x50 && bytes[2] == 0x44 && bytes[3] == 0x46;

/// The file name from a Content-Disposition header ("attachment; filename=peter-mgembe-cv.pdf").
String fileNameFrom(String? disposition, {String fallback = 'cv.pdf'}) {
  if (disposition == null) return fallback;
  final match = RegExp(r'''filename\*?=(?:UTF-8'')?"?([^";]+)"?''', caseSensitive: false).firstMatch(disposition);
  final name = match?.group(1)?.trim();
  if (name == null || name.isEmpty) return fallback;
  final decoded = Uri.decodeComponent(name);
  return decoded.toLowerCase().endsWith('.pdf') ? decoded : '$decoded.pdf';
}
