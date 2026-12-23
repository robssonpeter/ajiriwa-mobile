import 'package:ajiriwa/features/jobs/presentation/widgets/cover_letter_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

var _elapsed = Duration.zero;
final _t0 = DateTime(2026, 12, 24, 12);

Future<void> _pump(WidgetTester tester, Future<String?> Function(String) stageOf, {Locale locale = const Locale('en')}) {
  _elapsed = Duration.zero;
  return tester.pumpWidget(localizedApp(
    Scaffold(body: CoverLetterProgress(progressId: 'app-abc12345', stageOf: stageOf, now: () => _t0.add(_elapsed))),
    locale: locale,
  ));
}

void main() {
  testWidgets('starts with "Getting started" and no seconds', (tester) async {
    await _pump(tester, (_) async => null);

    expect(find.text('Getting started…'), findsOneWidget);
  });

  testWidgets('says what the server is doing, as it moves through the stages', (tester) async {
    var stage = 'reading';
    final asked = <String>[];
    await _pump(tester, (id) async {
      asked.add(id);
      return stage;
    });

    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Reading the job advert and your profile'), findsOneWidget);

    stage = 'drafting';
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Writing your first draft'), findsOneWidget);

    stage = 'checking';
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Checking every claim against your profile'), findsOneWidget);

    expect(asked.toSet(), {'app-abc12345'});
  });

  testWidgets('shows the seconds once they are worth showing', (tester) async {
    await _pump(tester, (_) async => 'drafting');

    for (var i = 0; i < 4; i++) {
      _elapsed += const Duration(seconds: 1);
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Writing your first draft…'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      _elapsed += const Duration(seconds: 1);
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Writing your first draft… 7s'), findsOneWidget);
  });

  testWidgets('a stage it does not know keeps the last label, and the page is in Swahili when the app is', (tester) async {
    await _pump(tester, (_) async => 'something-new', locale: const Locale('sw'));

    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Inaanza…'), findsOneWidget);
  });
}
