import 'package:ajiriwa/core/di/injection_container.dart';
import 'package:ajiriwa/features/jobs/domain/entities/pre_apply_analysis.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_bloc.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_event.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_state.dart';
import 'package:ajiriwa/features/jobs/presentation/screens/pre_apply_analysis_screen.dart';
import 'package:ajiriwa/features/profile/data/notification_preferences_api.dart';
import 'package:ajiriwa/features/profile/presentation/screens/notification_settings_screen.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

class _FakePrefs implements NotificationPreferencesApi {
  final List<Map<String, bool>> saved = [];
  bool failSaves = false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<Map<String, bool>> load() async => {'job_alerts': true, 'application_updates': true, 'messages': true};

  @override
  Future<Map<String, bool>> save(Map<String, bool> values) async {
    if (failSaves) throw Exception('offline');
    saved.add(Map.of(values));
    return values;
  }
}

class _FakeAnalysisBloc extends Bloc<PreApplyEvent, PreApplyState> implements PreApplyBloc {
  _FakeAnalysisBloc(PreApplyAnalysis analysis) : super(PreApplyLoaded(analysis)) {
    // The screen asks for an analysis when it opens; the fake already has its result.
    on<RunAnalysisEvent>((event, emit) {});
    on<LoadExistingAnalysisEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _repeating = PreApplyAnalysis(
  score: 55,
  screeningSummary: 'x',
  matchedKeywords: [],
  missingKeywords: [],
  rankingScore: 6,
  shortlistLikelihood: 'Medium',
  shortlistReasoning: 'x',
  improvementTips: ['Add numbers', 'Mention React'],
  pros: [],
  cons: ['Add numbers', 'mention react ', 'No degree'],
  recommendation: 'Moderate',
);

const _analysis = PreApplyAnalysis(
  score: 55,
  screeningSummary: 'Same sentence.',
  matchedKeywords: ['Javascript'],
  missingKeywords: ['React'],
  rankingScore: 6,
  shortlistLikelihood: 'Medium',
  shortlistReasoning: 'Same sentence.',
  improvementTips: [],
  pros: ['You know Javascript.'],
  cons: ["You haven't written a cover letter", 'No frameworks mentioned.'],
  recommendation: 'Moderate',
);

void main() {
  setUp(() async {
    await sl.reset();
  });

  group('notification settings', () {
    testWidgets('a switch saves the moment it is tapped and there is no Save button', (tester) async {
      final api = _FakePrefs();
      sl.registerSingleton<NotificationPreferencesApi>(api);
      await tester.pumpWidget(localizedApp(const NotificationSettingsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Save Settings'), findsNothing);

      await tester.tap(find.byType(Switch).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(api.saved.single['job_alerts'], isFalse);
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('a switch goes back when the save fails', (tester) async {
      final api = _FakePrefs()..failSaves = true;
      sl.registerSingleton<NotificationPreferencesApi>(api);
      await tester.pumpWidget(localizedApp(const NotificationSettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
      expect(find.text("Couldn't save that. Please try again."), findsOneWidget);
    });
  });

  group('analysis screen', () {
    Future<void> open(WidgetTester tester, void Function(PreApplyAction?) onResult) async {
      sl.registerFactory<PreApplyBloc>(() => _FakeAnalysisBloc(_analysis));
      await tester.pumpWidget(localizedApp(
        Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.of(context).push<PreApplyAction>(MaterialPageRoute(
                  builder: (_) => const PreApplyAnalysisScreen(jobSlug: 'job', jobTitle: 'Job', runNow: true),
                ));
                onResult(result);
              },
              child: const Text('go'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows one score and says each thing once', (tester) async {
      await open(tester, (_) {});

      expect(find.text('55/100'), findsOneWidget);
      expect(find.text('Shortlist chance: Medium'), findsOneWidget);
      expect(find.textContaining('Ranking'), findsNothing);
      expect(find.textContaining('Recommendation'), findsNothing);
      expect(find.text('Summary'), findsNothing);
      expect(find.text('Same sentence.'), findsOneWidget);
      expect(find.text('Re-analyze'), findsNothing);
      expect(find.text('Strengths'), findsOneWidget);
      expect(find.text('To improve'), findsOneWidget);
      expect(find.text('Improve my application'), findsOneWidget);
    });

    testWidgets('a missing cover letter can be fixed from the analysis', (tester) async {
      PreApplyAction? result;
      await open(tester, (r) => result = r);

      await tester.ensureVisible(find.text('Write it for me'));
      await tester.tap(find.text('Write it for me'));
      await tester.pumpAndSettle();

      expect(result, PreApplyAction.writeCoverLetter);
    });
  });

  test('each improvement is listed once, even when it is both a weakness and a tip', () {
    final lines = uniqueLines([..._repeating.cons, ..._repeating.improvementTips]);

    expect(lines, ['Add numbers', 'mention react ', 'No degree']);
    expect(uniqueLines(['', '  ', 'A', 'a']), ['A']);
  });
}
