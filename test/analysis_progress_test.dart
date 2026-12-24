import 'package:ajiriwa/features/jobs/presentation/widgets/analysis_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

void main() {
  testWidgets('the steps are ticked off in turn and the last one waits for the result', (tester) async {
    await tester.pumpWidget(localizedApp(const Scaffold(
      body: AnalysisProgress(jobTitle: 'Sales Representative', hasCoverLetter: true, stepDuration: Duration(seconds: 1)),
    )));
    expect(find.text('Reading the requirements for Sales Representative'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    // Long after: three steps done, the scoring step still working, never "finished".
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    expect(find.text('Scoring your match and writing your fixes'), findsOneWidget);
  });

  testWidgets('without a cover letter that step says one will be suggested', (tester) async {
    await tester.pumpWidget(localizedApp(const Scaffold(
      body: AnalysisProgress(jobTitle: 'Sales', hasCoverLetter: false),
    )));
    expect(find.text("No cover letter yet: we'll suggest one"), findsOneWidget);
  });
}
