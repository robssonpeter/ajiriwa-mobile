import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/network/api_client.dart';

/// The PDF of an optimized CV: made on the server first if it does not exist yet (that takes a few
/// seconds), then downloaded from its signed link.
Future<Uint8List> loadOptimizedCvPdf(
  int optimizationId, {
  ApiClient? api,
  Dio? download,
  Duration interval = const Duration(seconds: 3),
  int attempts = 40,
}) async {
  final client = api ?? sl<ApiClient>();

  Future<Map<String, dynamic>> status() async {
    final response = await client.get('/cv-optimizations/$optimizationId/pdf-status');
    return response is Map<String, dynamic> ? response : const {};
  }

  var current = await status();
  if (current['pdf_status'] != 'completed' || current['download_url'] == null) {
    await client.post('/cv-optimizations/$optimizationId/generate-pdf');
    for (var i = 0; i < attempts; i++) {
      await Future<void>.delayed(interval);
      current = await status();
      if (current['pdf_status'] == 'completed' && current['download_url'] != null) break;
      if (current['pdf_status'] == 'failed') throw StateError('The PDF could not be made');
    }
  }

  final url = current['download_url'];
  if (url is! String || url.isEmpty) throw StateError('The PDF is taking too long');

  // A signed storage link: fetched without the API's headers, which it would reject.
  final response = await (download ?? Dio()).get<List<int>>(
    url,
    options: Options(responseType: ResponseType.bytes, receiveTimeout: const Duration(seconds: 60)),
  );
  return Uint8List.fromList(response.data ?? const []);
}
