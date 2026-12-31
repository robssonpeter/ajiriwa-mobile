import 'package:ajiriwa/core/di/injection_container.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/jobs/data/analysis_fixes_api.dart';
import 'package:ajiriwa/features/jobs/data/models/pre_apply_analysis_model.dart';
import 'package:ajiriwa/features/jobs/domain/entities/pre_apply_analysis.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_bloc.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_event.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_state.dart';
import 'package:ajiriwa/features/jobs/presentation/screens/pre_apply_analysis_screen.dart';
import 'package:ajiriwa/features/jobs/presentation/widgets/analysis_fix_card.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

class _FakeBloc extends Bloc<PreApplyEvent, PreApplyState> implements PreApplyBloc {
  _FakeBloc(PreApplyAnalysis analysis) : super(PreApplyLoaded(analysis)) {
    on<RunAnalysisEvent>((event, emit) {});
    on<LoadExistingAnalysisEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFixes implements AnalysisFixesApi {
  final calls = <(String, String?)>[];

  @override
  Future<FixResult> apply({required String jobSlug, required String fixId, String? text}) async {
    calls.add((fixId, text));
    return const FixResult(ok: true);
  }

  @override
  Future<FixResult> keyword({required String jobSlug, required String keyword, required String choice}) async =>
      const FixResult(ok: true);

  @override
  ApiClient get apiClient => throw UnimplementedError();
}

PreApplyAnalysis _analysis(List<AnalysisFix> fixes, {int? rechecksLeft = 2}) => PreApplyAnalysis(
      score: 55,
      screeningSummary: 'x',
      matchedKeywords: const [],
      missingKeywords: const [],
      rankingScore: 6,
      shortlistLikelihood: 'Medium',
      shortlistReasoning: 'x',
      improvementTips: const [],
      pros: const [],
      cons: const [],
      recommendation: 'Moderate',
      fixes: fixes,
      freeRechecksLeft: rechecksLeft,
    );

const _letter = AnalysisFix(
    id: 'f1', target: 'cover_letter', title: 'Say why you want to sell', why: '', action: 'add', before: '',
    after: 'I enjoy meeting targets.');
const _answer = AnalysisFix(
    id: 'f2', target: 'screening', title: 'Answer the location question', why: '', action: 'replace', before: '',
    after: 'Yes, I live in Dar es Salaam.', screeningId: 7);
const _locked = AnalysisFix(
    id: 'f3', target: 'cv_summary', title: 'Hidden', why: '', action: 'replace', before: '', after: '', locked: true);

Future<_FakeFixes> _open(WidgetTester tester, PreApplyAnalysis analysis, {AnalysisHandlers? handlers}) async {
  final api = _FakeFixes();
  sl.registerFactory<PreApplyBloc>(() => _FakeBloc(analysis));
  sl.registerSingleton<AnalysisFixesApi>(api);
  await tester.pumpWidget(localizedApp(PreApplyAnalysisScreen(
    jobSlug: 'job',
    jobTitle: 'Job',
    runNow: true,
    handlers: handlers ?? AnalysisHandlers(onCoverLetterFix: (_, __) {}, onScreeningFix: (_, __) {}),
  )));
  await tester.pumpAndSettle();
  return api;
}

void main() {
  setUp(() async => sl.reset());

  test('an applied fix shows the text that went into the application, not the suggestion', () {
    final a = PreApplyAnalysisModel.fromJson({
      'analysis': {
        'score': 55,
        'fixes': [
          {'id': 'f1', 'target': 'cover_letter', 'title': 'Add a letter', 'after': '', 'applied': true,
            'applied_text': 'Dear Hiring Manager, I am applying...'},
        ],
      },
    });
    expect(a.fixes.single.shownText, 'Dear Hiring Manager, I am applying...');
  });

  testWidgets('fixes are counted, locked ones apart, with Next fix while some are left', (tester) async {
    await _open(tester, _analysis([_letter, _answer, _locked]));

    expect(find.text('0 / 2'), findsOneWidget);
    expect(find.text('0 of 2 added · 2 left'), findsOneWidget);
    expect(find.text('Next fix'), findsOneWidget);
    expect(find.text('Back to application'), findsOneWidget);
    expect(find.textContaining('1 more fix is locked'), findsOneWidget);
    expect(find.text('Fix with AI'), findsNothing);
    expect(find.text('Edit it myself'), findsNothing);
  });

  testWidgets('Use this adds the fix, shows the used text, and the bar moves on', (tester) async {
    String? letter;
    final api = await _open(tester, _analysis([_letter, _answer]),
        handlers: AnalysisHandlers(onCoverLetterFix: (_, text) => letter = text, onScreeningFix: (_, __) {}));

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Use this').first);
    await tester.tap(find.text('Use this').first);
    await tester.pumpAndSettle();

    expect(api.calls.single, ('f1', 'I enjoy meeting targets.'));
    expect(letter, 'I enjoy meeting targets.');
    expect(find.text('Added to your cover letter'), findsOneWidget);
    expect(find.text('This text is in your cover letter now'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('1 of 2 added · 1 left'), findsOneWidget);
  });

  testWidgets('when every fix is added: Back to application leads, with Check again', (tester) async {
    await _open(tester, _analysis([_letter.copyApplied(), _answer.copyApplied()]));

    expect(find.text('✓ All 2 fixes added'), findsOneWidget);
    expect(find.text('Next fix'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Back to application'), findsOneWidget);
    expect(find.textContaining('Check again'), findsOneWidget);
  });

  testWidgets('Next fix brings the next fix into view from the bottom of the page', (tester) async {
    final long = PreApplyAnalysis(
      score: 55, screeningSummary: 'x', matchedKeywords: List.generate(30, (i) => 'match $i'),
      missingKeywords: List.generate(30, (i) => 'missing $i'), rankingScore: 6, shortlistLikelihood: 'Medium',
      shortlistReasoning: 'x', improvementTips: const [], pros: List.generate(10, (i) => 'Strength number $i'),
      cons: const [], recommendation: 'Moderate', fixes: const [_letter, _answer], freeRechecksLeft: 2);
    await _open(tester, long);
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(find.text('Say why you want to sell').hitTestable(), findsNothing);

    await tester.tap(find.text('Next fix'));
    await tester.pumpAndSettle();
    expect(find.text('Say why you want to sell').hitTestable(), findsOneWidget);
  });

  testWidgets('fixes added in an earlier visit count in the bar from the first frame', (tester) async {
    sl.registerFactory<PreApplyBloc>(() => _FakeBloc(_analysis([_letter.copyApplied(), _answer.copyApplied()])));
    sl.registerSingleton<AnalysisFixesApi>(_FakeFixes());
    await tester.pumpWidget(localizedApp(PreApplyAnalysisScreen(
      jobSlug: 'job', jobTitle: 'Job', runNow: true,
      handlers: AnalysisHandlers(onCoverLetterFix: (_, __) {}, onScreeningFix: (_, __) {}),
    )));
    await tester.pump(); // one frame, no settling: the bar must already be right
    expect(find.text('✓ All 2 fixes added'), findsOneWidget);
    expect(find.text('Next fix'), findsNothing);
  });

  test('a whole letter is previewed from its greeting, not its date and name lines', () {
    expect(fixPreview('December 31, 2026\nAmina Chipalata\nDar es Salaam\nDear Hiring Manager,\nI am applying for the role.'),
        'Dear Hiring Manager,\nI am applying for the role.');
    expect(fixPreview('Short answer.'), 'Short answer.');
  });

  testWidgets('no checks left: offers to buy another check', (tester) async {
    await _open(tester, _analysis([_letter.copyApplied()], rechecksLeft: 0));

    // Not a dead end: buy another check, with the reason under it
    final button = tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Buy another check'));
    expect(button.onPressed, isNotNull);
    expect(find.text('No checks left for this job'), findsOneWidget);
  });
}

extension on AnalysisFix {
  AnalysisFix copyApplied() => AnalysisFix(
      id: id, target: target, title: title, why: why, action: action, before: before, after: after,
      screeningId: screeningId, applied: true, appliedText: after);
}
