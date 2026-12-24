import 'package:ajiriwa/core/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {bool still = false, Brightness brightness = Brightness.light}) => MaterialApp(
      theme: ThemeData(colorSchemeSeed: const Color(0xFF10B981), brightness: brightness),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Scaffold(body: Center(child: child)),
      ),
    );

List<double> _dotHeights(WidgetTester tester) => tester
    .widgetList<Transform>(find.descendant(of: find.byType(AppLoader), matching: find.byType(Transform)))
    .map((t) => t.transform.getTranslation().y)
    .toList();

void main() {
  testWidgets('three dots bounce one after the other, in the brand colour', (tester) async {
    await tester.pumpWidget(_app(const AppLoader()));
    // Over a cycle the dots are never all at the same height: they move one after the other.
    for (var ms = 0; ms < 1000; ms += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      final heights = _dotHeights(tester);
      expect(heights, hasLength(3));
      expect(heights.toSet().length, greaterThan(1), reason: 'staggered at ${ms}ms');
    }

    final dot = tester.widget<Container>(find.descendant(of: find.byType(AppLoader), matching: find.byType(Container)).first);
    final scheme = Theme.of(tester.element(find.byType(AppLoader))).colorScheme;
    expect((dot.decoration as BoxDecoration).color, scheme.primary);
  });

  testWidgets('inline in a button it takes the button text colour (light and dark)', (tester) async {
    for (final b in Brightness.values) {
      await tester.pumpWidget(_app(FilledButton(onPressed: () {}, child: const AppLoader.inline()), brightness: b));
      final dot = tester.widget<Container>(find.descendant(of: find.byType(AppLoader), matching: find.byType(Container)).first);
      final scheme = Theme.of(tester.element(find.byType(FilledButton))).colorScheme;
      expect((dot.decoration as BoxDecoration).color, scheme.onPrimary, reason: '$b');
    }
  });

  testWidgets('with "remove animations" the dots hold still', (tester) async {
    await tester.pumpWidget(_app(const AppLoader(), still: true));
    final before = _dotHeights(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_dotHeights(tester), before);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('content fades in once when it replaces the skeleton, not on every rebuild', (tester) async {
    Widget screen(bool ready, String text) => _app(ContentReveal(ready: ready, child: Text(text)));
    double opacity() => tester.widget<Opacity>(find.ancestor(of: find.byType(Text), matching: find.byType(Opacity))).opacity;

    await tester.pumpWidget(screen(false, 'skeleton'));
    expect(find.byType(Opacity), findsNothing, reason: 'the skeleton shows as it is');

    await tester.pumpWidget(screen(true, 'jobs'));
    expect(opacity(), lessThan(0.2));
    await tester.pumpAndSettle();
    expect(opacity(), 1);

    await tester.pumpWidget(screen(true, 'jobs, refreshed'));
    expect(opacity(), 1, reason: 'new data does not replay it');
  });
}
