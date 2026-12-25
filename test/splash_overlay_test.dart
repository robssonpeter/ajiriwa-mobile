import 'package:ajiriwa/core/widgets/splash_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the opening animation plays once, then gets out of the way', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Stack(children: [Text('app'), Positioned.fill(child: SplashOverlay())])));
    expect(find.byType(CustomPaint), findsWidgets);
    await tester.pump(const Duration(milliseconds: 1800));
    expect(find.textContaining('Ajiriwa.net', findRichText: true), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ajiriwa.net', findRichText: true), findsNothing);
    expect(find.text('app'), findsOneWidget);
  });
}
