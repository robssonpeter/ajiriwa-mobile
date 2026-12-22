import 'package:ajiriwa/core/widgets/step_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

void main() {
  testWidgets('the sign-up steps are in the app language', (tester) async {
    await tester.pumpWidget(localizedApp(const Scaffold(body: StepProgress(current: 0)), locale: const Locale('sw')));
    expect(find.text('Akaunti'), findsOneWidget);
    expect(find.text('CV yako'), findsOneWidget);
    expect(find.text('Imekamilika'), findsOneWidget);
    expect(find.text('Account'), findsNothing);
  });

  testWidgets('and in English', (tester) async {
    await tester.pumpWidget(localizedApp(const Scaffold(body: StepProgress(current: 1))));
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Your CV'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });
}
