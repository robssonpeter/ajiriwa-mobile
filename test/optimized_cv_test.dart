import 'dart:typed_data';

import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/cv_optimization/data/models/cv_optimization_model.dart';
import 'package:ajiriwa/features/cv_optimization/data/optimized_cv_pdf.dart';
import 'package:ajiriwa/features/jobs/data/models/job_apply_request_model.dart';
import 'package:ajiriwa/features/jobs/presentation/widgets/apply_cv_card.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

/// The server: the PDF does not exist until generate-pdf, then is ready on the second check.
class _FakeApi implements ApiClient {
  final calls = <String>[];
  int checks = 0;
  bool generated = false;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    calls.add('GET $path');
    checks++;
    if (generated && checks >= 3) {
      return {'success': true, 'pdf_status': 'completed', 'download_url': 'https://files.example/cv.pdf?sig=1'};
    }
    return {'success': true, 'pdf_status': generated ? 'processing' : 'not_started'};
  }

  @override
  Future<dynamic> post(String path, {dynamic data, Map<String, dynamic>? headers, Duration? receiveTimeout, void Function(int sent, int total)? onSendProgress}) async {
    calls.add('POST $path');
    generated = true;
    return {'success': true};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _PdfAdapter implements HttpClientAdapter {
  String? requestedUrl;
  Map<String, dynamic>? headers;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requestedUrl = options.uri.toString();
    headers = options.headers;
    return ResponseBody.fromBytes([0x25, 0x50, 0x44, 0x46], 200); // %PDF
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('an optimized CV with no PDF yet is made on the server, then downloaded from its link', () async {
    final api = _FakeApi();
    final adapter = _PdfAdapter();
    final bytes = await loadOptimizedCvPdf(7, api: api, download: Dio()..httpClientAdapter = adapter, interval: Duration.zero);

    expect(bytes, [0x25, 0x50, 0x44, 0x46]);
    expect(api.calls.first, 'GET /cv-optimizations/7/pdf-status');
    expect(api.calls, contains('POST /cv-optimizations/7/generate-pdf'));
    expect(adapter.requestedUrl, 'https://files.example/cv.pdf?sig=1');
    expect(adapter.headers?['Authorization'], isNull, reason: 'a signed link rejects the API token');
  });

  test('the server\'s optimization reads (profile is base_cv_id, focus inside user_inputs)', () {
    final o = CvOptimizationModel.fromJson(_serverReply);
    expect(o.id, 311);
    expect(o.candidateId, 9);
    expect(o.version, 2);
    expect(o.isProcessing, isTrue);
    expect(o.progressPercent, 40);
    expect(o.matchScore, 86.5);
    expect(o.refinementInstruction, 'Focus on sales');
    expect(o.jobTitle, 'Technical Sales Representative');
  });

  test('applying with an optimized CV sends it; without one nothing extra is sent', () {
    const withCv = JobApplyRequestModel(screeningAnswers: [], resumeId: null, coverLetter: 'x', cvOptimizationId: 42);
    const without = JobApplyRequestModel(screeningAnswers: [], resumeId: null, coverLetter: 'x');
    expect(withCv.toJson()['cv_optimization_id'], 42);
    expect(without.toJson().containsKey('cv_optimization_id'), isFalse);
  });

  testWidgets('the CV card says the optimized version of the profile goes, and switches', (tester) async {
    var useOptimized = true;
    var previewed = false;
    await tester.pumpWidget(localizedApp(StatefulBuilder(
      builder: (context, setState) => Scaffold(
        body: ApplyCvCard(
          profileName: 'Business Manager/ System Developer',
          canChange: true,
          hasOptimized: true,
          useOptimized: useOptimized,
          onUseOptimized: (v) => setState(() => useOptimized = v),
          onPreview: () => previewed = true,
          onChange: () {},
        ),
      ),
    )));

    // One statement, not two that contradict each other: the optimized version of this profile.
    expect(find.text('CV you will send · optimized for this job'), findsOneWidget);
    expect(find.text('Business Manager/ System Developer'), findsOneWidget);
    await tester.tap(find.text('Preview'));
    expect(previewed, isTrue);

    await tester.tap(find.text('Use my usual CV'));
    await tester.pumpAndSettle();
    expect(useOptimized, isFalse);
    expect(find.text('CV you will send · optimized for this job'), findsNothing);

    await tester.tap(find.text('Use the optimized CV'));
    await tester.pumpAndSettle();
    expect(useOptimized, isTrue);
  });

  testWidgets('without an optimized CV the card is as before, with no switch', (tester) async {
    await tester.pumpWidget(localizedApp(Scaffold(
      body: ApplyCvCard(profileName: 'Accountant', canChange: false, onPreview: () {}, onChange: () {}),
    )));
    expect(find.text('Use my usual CV'), findsNothing);
    expect(find.text('Use the optimized CV'), findsNothing);
  });
}

// The server's CvJobOptimization as /jobs/{id}/cv-optimizations and POST /cv-optimizations return it.
final _serverReply = {
  'id': 311,
  'user_id': 7,
  'job_id': 5120,
  'base_cv_id': 9,
  'template_id': null,
  'version': 2,
  'match_score': '86.50',
  'status': 'processing',
  'progress_message': 'Rewriting experience',
  'progress_percent': 40,
  'error_message': null,
  'user_inputs': {'refinement_instruction': 'Focus on sales'},
  'pdf_status': 'not_started',
  'created_at': '2026-12-24T07:10:00.000000Z',
  'job': {'id': 5120, 'title': 'Technical Sales Representative'},
};
