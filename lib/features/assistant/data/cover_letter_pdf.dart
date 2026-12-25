import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/network/api_client.dart';

/// The cover letter as a PDF, made by the server (it checks that this job's letter was bought or is
/// in the plan). For jobs applied for elsewhere, where copying the text was all there was.
Future<Uint8List> loadCoverLetterPdf({required String html, required int? jobId, String? jobTitle}) async {
  final response = await sl<ApiClient>().dio.post<List<int>>(
        '/cover-letter/download',
        data: {'content': html, 'job_id': jobId, 'job_title': jobTitle ?? 'Job'},
        options: Options(responseType: ResponseType.bytes, receiveTimeout: const Duration(seconds: 60)),
      );
  return Uint8List.fromList(response.data ?? const []);
}

/// "Cover_Letter_Sales_Manager.pdf"
String coverLetterFileName(String? jobTitle) {
  final slug = (jobTitle ?? 'Job').trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  return 'Cover_Letter_${slug.isEmpty ? 'Job' : slug}.pdf';
}
