import 'package:ajiriwa/core/widgets/cover_letter_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: [...testLocalizationsDelegates, FlutterQuillLocalizations.delegate],
      supportedLocales: testSupportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

const _letter = '<p>Dear Hiring Manager,</p>'
    '<p>I am applying for the Technical Sales Representative role.</p>'
    '<p>I look forward to hearing from you.</p>'
    '<p>Sincerely,<br>Peter Mgembe</p>';

Future<CoverLetterEditorState> _editor(WidgetTester tester, String html) async {
  final key = GlobalKey<CoverLetterEditorState>();
  await tester.pumpWidget(_app(CoverLetterEditor(key: key)));
  key.currentState!.setHtml(html); // as the app loads a generated letter
  await tester.pumpAndSettle();
  return key.currentState!;
}

void main() {
  group('where new text goes in a letter', () {
    test('before the closing remark and the sign-off', () {
      const plain = 'Dear Sir,\n\nI am applying.\n\nI look forward to hearing from you.\n\nSincerely,\nPeter\n';
      expect(plain.substring(closingOffset(plain)!), startsWith('I look forward'));
    });

    test('before the sign-off when there is no closing remark, also in Swahili', () {
      const en = 'Dear Sir,\n\nI am applying.\n\nKind regards,\nPeter\n';
      expect(en.substring(closingOffset(en)!), startsWith('Kind regards'));
      const sw = 'Ndugu,\n\nNinaomba nafasi hii.\n\nWako mtiifu,\nPeter\n';
      expect(sw.substring(closingOffset(sw)!), startsWith('Wako mtiifu'));
    });

    test('nowhere special when the letter has no sign-off', () {
      expect(closingOffset('Dear Sir,\n\nI am applying.\n'), isNull);
    });
  });

  testWidgets('an added sentence goes before the closing; the sign-off and paragraphs stay', (tester) async {
    final editor = await _editor(tester, _letter);
    editor.insertParagraph('I bring two years of related work.');
    await tester.pumpAndSettle();
    final plain = editor.getPlainText();

    final added = plain.indexOf('I bring two years');
    expect(added, greaterThan(plain.indexOf('I am applying')));
    expect(added, lessThan(plain.indexOf('I look forward')));
    expect(plain, contains('Sincerely,\nPeter Mgembe'));
    expect(plain.trimRight(), endsWith('Peter Mgembe'));
    // Still separate paragraphs, not run together.
    expect(plain, contains('role.\n'));
  });

  testWidgets('a replacing fix changes the sentence where it is', (tester) async {
    final editor = await _editor(tester, _letter);
    editor.replaceOrInsert('I am applying for the Technical Sales Representative role.',
        'I am applying for the Technical Sales Representative role, where my sales work fits.');
    await tester.pumpAndSettle();
    final plain = editor.getPlainText();
    expect(plain, contains('where my sales work fits.'));
    expect(plain.indexOf('where my sales work fits'), lessThan(plain.indexOf('I look forward')));
    expect(plain, contains('Sincerely,\nPeter Mgembe'));
  });

  testWidgets('a replacing fix whose sentence has gone is added before the closing', (tester) async {
    final editor = await _editor(tester, _letter);
    editor.replaceOrInsert('A sentence that is no longer there.', 'A new sentence.');
    await tester.pumpAndSettle();
    final plain = editor.getPlainText();
    expect(plain.indexOf('A new sentence.'), lessThan(plain.indexOf('I look forward')));
  });

  group('a whole letter from the assistant keeps its layout (it arrived as one block)', () {
    const letter = 'Dear Hiring Manager,\n\nI am applying for the role.\n\nI have sold equipment for two years.\n\n'
        'Sincerely,\nPeter Mgembe';

    test('paragraphs become paragraphs, the sign-off keeps its line break', () {
      expect(plainTextToLetterHtml(letter),
          '<p>Dear Hiring Manager,</p><p>I am applying for the role.</p><p>I have sold equipment for two years.</p>'
          '<p>Sincerely,<br>Peter Mgembe</p>');
      expect(plainTextToLetterHtml('A & <b>'), '<p>A &amp; &lt;b&gt;</p>');
    });

    test('a whole letter is told apart from a sentence or two', () {
      expect(isWholeLetter(letter), isTrue);
      expect(isWholeLetter('I have sold equipment for two years.'), isFalse);
      expect(isWholeLetter('One.\n\nTwo.\n\nThree.'), isFalse);
    });

    testWidgets('in the editor it shows as separate paragraphs', (tester) async {
      final editor = await _editor(tester, plainTextToLetterHtml(letter));
      final plain = editor.getPlainText();
      expect(plain, startsWith('Dear Hiring Manager,\n'));
      expect(plain, contains('the role.\n'));
      expect(plain, contains('Sincerely,\nPeter Mgembe'));
    });
  });
}
