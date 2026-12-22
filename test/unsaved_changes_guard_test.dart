import 'package:ajiriwa/core/widgets/unsaved_changes_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

/// Opens a page with a sheet-style form; returns after the sheet route is pushed.
Future<void> _openForm(WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: testLocalizationsDelegates,
    supportedLocales: testSupportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              enableDrag: false,
              builder: (_) => GuardedForm(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextFormField(key: const Key('field')),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('closes without a prompt when nothing was edited', (tester) async {
    await _openForm(tester);
    expect(find.byKey(const Key('field')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('field')), findsNothing);
    expect(find.text('Discard changes?'), findsNothing);
  });

  testWidgets('asks first once the user has typed, and Keep editing stays', (tester) async {
    await _openForm(tester);
    await tester.enterText(find.byKey(const Key('field')), 'draft');
    await tester.pump(); // a real user always has a frame between typing and leaving

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('field')), findsOneWidget);
  });

  testWidgets('Discard closes the form', (tester) async {
    await _openForm(tester);
    await tester.enterText(find.byKey(const Key('field')), 'draft');
    await tester.pump(); // a real user always has a frame between typing and leaving

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('field')), findsNothing);
  });
}
