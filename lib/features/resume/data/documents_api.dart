import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

/// A document added to the CV (a CV file, a certificate...), as the apply screen lists them.
class UploadedDocument {
  final int id;
  final String name;

  const UploadedDocument({required this.id, required this.name});
}

/// Adds a document to the selected CV: the file and a name, saved as one of its certificates (the
/// same records the website's Certifications page and the apply screen's attachments use). The
/// server shrinks big PDFs and photos.
class DocumentsApi {
  /// The server's limit (10 MB).
  static const maxBytes = 10 * 1024 * 1024;
  static const extensions = ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'];

  final ApiClient apiClient;

  DocumentsApi({required this.apiClient});

  Future<UploadedDocument> upload({
    required String filePath,
    required String fileName,
    required String name,
    void Function(double progress)? onProgress,
  }) async {
    final response = await apiClient.post(
      '/certificates',
      data: FormData.fromMap({
        'name': name,
        'attachment': await MultipartFile.fromFile(filePath, filename: fileName),
      }),
      onSendProgress: onProgress == null ? null : (sent, total) => onProgress(total > 0 ? sent / total : 0),
    );
    final cert = (response is Map ? response['certificate'] : null) as Map?;
    final id = cert?['id'];
    if (id is! int) throw StateError('The document was not saved.');
    return UploadedDocument(id: id, name: (cert?['name'] ?? name).toString());
  }
}
