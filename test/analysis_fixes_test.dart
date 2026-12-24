import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/jobs/data/analysis_fixes_api.dart';
import 'package:ajiriwa/features/jobs/data/models/pre_apply_analysis_model.dart';
import 'package:ajiriwa/features/jobs/domain/entities/pre_apply_analysis.dart';
import 'package:ajiriwa/features/jobs/presentation/screens/pre_apply_analysis_screen.dart';
import 'package:ajiriwa/features/jobs/presentation/widgets/analysis_fix_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

class _FakeFixes implements AnalysisFixesApi {
  final calls = <(String, String?)>[];
  int? optimizationId;

  @override
  Future<FixResult> apply({required String jobSlug, required String fixId, String? text}) async {
    calls.add((fixId, text));
    return FixResult(ok: true, optimizationId: optimizationId);
  }

  @override
  ApiClient get apiClient => throw UnimplementedError();
}

const _cvFix = AnalysisFix(
  id: 'f1',
  target: 'cv_summary',
  title: 'Connect your skills to sales and customer retention',
  why: 'The job is about selling and keeping customers.',
  action: 'replace',
  before: 'A dynamic professional.',
  after: 'A business manager who has sold [which products] to [how many] customers.',
);

const _letterFix = AnalysisFix(
  id: 'f2',
  target: 'cover_letter',
  title: 'Say why you want to sell',
  why: 'They ask for passion for sales.',
  action: 'add',
  before: '',
  after: 'I enjoy meeting targets and keeping customers coming back.',
);

void main() {
  test('the analysis reads its fixes and the requirements not met', () {
    final a = PreApplyAnalysisModel.fromJson({
      'analysis': {
        'screening_score': 48,
        'previous_score': 41,
        'fixes': [
          {'id': 'f1', 'target': 'cv_summary', 'title': 'T', 'why': 'W', 'action': 'replace', 'before': 'b', 'after': 'a'},
          {'id': 'f3', 'target': 'screening', 'screening_id': 12, 'title': 'Q', 'after': 'answer', 'locked': true},
        ],
        'cant_fix': [
          {'gap': 'Less than 1 year of experience', 'how_to_handle': 'I bring two years of related work.'},
        ],
      },
    });
    expect(a.score, 48);
    expect(a.previousScore, 41);
    expect(a.fixes.map((f) => f.id), ['f1', 'f3']);
    expect(a.fixes.first.isCv, isTrue);
    expect(a.fixes.last.screeningId, 12);
    expect(a.fixes.last.locked, isTrue);
    expect(a.cantFix.single.howToHandle, 'I bring two years of related work.');
  });

  testWidgets('a fix with blanks is not used until they are filled; then it goes into the job CV', (tester) async {
    final api = _FakeFixes()..optimizationId = 77;
    int? cvId;
    await tester.pumpWidget(localizedApp(Scaffold(
      body: SingleChildScrollView(
        child: FixCard(
          fix: _cvFix,
          jobSlug: 'sales-job',
          jobTitle: 'Sales',
          api: api,
          handlers: AnalysisHandlers(onCvFixed: (id) => cvId = id),
        ),
      ),
    )));

    await tester.tap(find.text('Use this'));
    await tester.pump();
    expect(api.calls, isEmpty);
    expect(find.text('Fill in the parts in [brackets] first.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'A business manager who has sold software to 40 customers.');
    await tester.pump();
    await tester.tap(find.text('Use this'));
    await tester.pumpAndSettle();

    expect(api.calls.single, ('f1', 'A business manager who has sold software to 40 customers.'));
    expect(cvId, 77);
    expect(find.text('Added'), findsOneWidget);
  });

  testWidgets('a cover letter fix goes straight into the letter', (tester) async {
    final api = _FakeFixes();
    (String, String)? letter;
    await tester.pumpWidget(localizedApp(Scaffold(
      body: SingleChildScrollView(
        child: FixCard(
          fix: _letterFix,
          jobSlug: 'sales-job',
          jobTitle: 'Sales',
          api: api,
          handlers: AnalysisHandlers(onCoverLetterFix: (before, text) => letter = (before, text)),
        ),
      ),
    )));
    await tester.tap(find.text('Use this'));
    await tester.pumpAndSettle();
    expect(letter, ('', 'I enjoy meeting targets and keeping customers coming back.'));
  });
}
