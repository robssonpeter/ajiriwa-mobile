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
  String? failWith;

  @override
  Future<FixResult> apply({required String jobSlug, required String fixId, String? text}) async {
    calls.add((fixId, text));
    if (failWith != null) return FixResult(ok: false, message: failWith);
    return FixResult(ok: true, optimizationId: optimizationId);
  }

  @override
  Future<FixResult> keyword({required String jobSlug, required String keyword, required String choice}) async =>
      const FixResult(ok: true);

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
  impact: 6,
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
          {'id': 'f1', 'target': 'cv_summary', 'title': 'T', 'why': 'W', 'action': 'replace', 'before': 'b', 'after': 'a', 'impact': 7},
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
    expect(a.fixes.first.impact, 7);
    expect(a.fixes.last.impact, isNull);
    expect(a.fixes.last.screeningId, 12);
    expect(a.fixes.last.locked, isTrue);
    expect(a.cantFix.single.howToHandle, 'I bring two years of related work.');
    expect(a.analyzedAt, isNull);
    final stored = PreApplyAnalysisModel.fromJson({
      'id': 9,
      'analysis': {'screening_score': 50},
      'analyzed_at': '2026-12-24T09:10:00+00:00',
    });
    expect(stored.analyzedAt?.toUtc(), DateTime.utc(2026, 12, 24, 9, 10));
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
    expect(find.text('Improved with AI'), findsOneWidget);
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
    // Marked as improved by the AI, with what it is expected to add to the score.
    expect(find.text('Improved with AI · +6'), findsOneWidget);
  });

  testWidgets('when the server refuses, its reason is shown and the fix can be tried again', (tester) async {
    final api = _FakeFixes()..failWith = 'That part of your CV has changed since the check.';
    await tester.pumpWidget(localizedApp(Scaffold(
      body: SingleChildScrollView(
        child: FixCard(fix: _letterFix, jobSlug: 'sales-job', jobTitle: 'Sales', api: api, handlers: const AnalysisHandlers()),
      ),
    )));
    await tester.tap(find.text('Use this'));
    await tester.pump();
    expect(find.text('That part of your CV has changed since the check.'), findsOneWidget);
    expect(find.text('Use this'), findsOneWidget);
  });

  testWidgets('an empty fix (nothing written yet) has nothing to use until text is typed', (tester) async {
    final api = _FakeFixes();
    const empty = AnalysisFix(id: 'f3', target: 'cover_letter', title: 'Add a cover letter', why: '', action: 'add', before: '', after: '');
    await tester.pumpWidget(localizedApp(Scaffold(
      body: SingleChildScrollView(
        child: FixCard(fix: empty, jobSlug: 'sales-job', jobTitle: 'Sales', api: api, handlers: const AnalysisHandlers()),
      ),
    )));
    final useThis = find.widgetWithText(FilledButton, 'Use this');
    expect(tester.widget<FilledButton>(useThis).onPressed, isNull);
    expect(find.text('Write it here, or ask Ari to write it with you.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'I would love to join your sales team.');
    await tester.pump();
    expect(tester.widget<FilledButton>(useThis).onPressed, isNotNull);
    await tester.tap(useThis);
    await tester.pump();
    expect(api.calls.single, ('f3', 'I would love to join your sales team.'));
  });

  testWidgets('a locked fix (free preview) says where to unlock it', (tester) async {
    var unlockAsked = false;
    await tester.pumpWidget(localizedApp(Scaffold(
      body: SingleChildScrollView(
        child: FixCard(
          fix: const AnalysisFix(
              id: 'f4', target: 'cv_summary', title: 'Lead with sales', why: '', action: 'replace', before: '', after: '', locked: true),
          jobSlug: 'sales-job',
          jobTitle: 'Sales',
          api: _FakeFixes(),
          handlers: const AnalysisHandlers(),
          onUnlock: () => unlockAsked = true,
        ),
      ),
    )));
    expect(find.text('Use this'), findsNothing);
    await tester.tap(find.text('Unlock full analysis'));
    expect(unlockAsked, isTrue);
  });
}
