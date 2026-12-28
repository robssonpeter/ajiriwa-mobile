import 'package:ajiriwa/features/jobs/presentation/widgets/application_sent_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _view({bool reduceMotion = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(
          body: ApplicationSentView(
            title: 'Application sent successfully!',
            message: 'Your application for Accountant has been submitted.',
            actions: [ElevatedButton(onPressed: () {}, child: const Text('Browse more jobs'))],
          ),
        ),
      ),
    );

double _opacityOf(WidgetTester tester, String text) =>
    tester.widget<Opacity>(find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first).opacity;

void main() {
  testWidgets('the tick comes first, then the text and buttons rise in', (tester) async {
    await tester.pumpWidget(_view());
    await tester.pump(const Duration(milliseconds: 300));
    expect(_opacityOf(tester, 'Application sent successfully!'), 0, reason: 'the text waits for the tick');

    await tester.pumpAndSettle();
    expect(_opacityOf(tester, 'Application sent successfully!'), 1);
    expect(_opacityOf(tester, 'Browse more jobs'), 1);
  });

  testWidgets('with animations switched off everything shows at once', (tester) async {
    await tester.pumpWidget(_view(reduceMotion: true));
    await tester.pump();
    expect(_opacityOf(tester, 'Application sent successfully!'), 1);
    expect(_opacityOf(tester, 'Browse more jobs'), 1);
  });
}
