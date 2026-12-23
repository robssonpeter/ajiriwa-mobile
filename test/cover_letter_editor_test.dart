import 'package:ajiriwa/core/widgets/cover_letter_editor.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the editor would show, as plain text.
String _shown(String html) =>
    Document.fromDelta(HtmlToDelta().convert(prepareCoverLetterHtml(html))).toPlainText().trimRight();

void main() {
  test('a letter of paragraphs keeps its lines: address block, then subject, greeting, body, sign-off', () {
    const html = '<p><strong>Peter Mgembe</strong><br>Dar es Salaam<br>+255 700 000 000</p>'
        '<p>Subject: Application for Sales Rep</p><p>Dear Hiring Manager,</p>'
        '<p>First paragraph.</p><p>Second paragraph.</p><p>Sincerely,<br>Peter</p>';

    expect(
      _shown(html),
      'Peter Mgembe\nDar es Salaam\n+255 700 000 000\n\n'
      'Subject: Application for Sales Rep\n\nDear Hiring Manager,\n\n'
      'First paragraph.\n\nSecond paragraph.\n\nSincerely,\nPeter',
    );
  });

  test('the subject no longer runs on from the address', () {
    expect(_shown('<p>+255 700 000 000</p><p>Subject: X</p>'), isNot(contains('000Subject')));
    expect(_shown('<p>+255 700 000 000</p><p>Subject: X</p>'), '+255 700 000 000\n\nSubject: X');
  });

  test('newlines the model puts between tags are not extra blank lines', () {
    expect(_shown('<p>A</p>\n<p>B</p>\n'), 'A\n\nB');
  });

  test('empty paragraphs do not pile up into a gap', () {
    expect(_shown('<p>A</p><p></p><p>B</p><p><br></p><p>C</p>'), 'A\n\nB\n\nC');
  });

  test('a list is followed by a blank line before the next paragraph', () {
    expect(_shown('<p>Intro</p><ul><li>One</li><li>Two</li></ul><p>End</p>'), 'Intro\n\nOne\nTwo\n\nEnd');
  });

  test('text with only line breaks is left as it was', () {
    expect(_shown('Peter<br>Dar<br><br>Body.'), 'Peter\nDar\n\nBody.');
  });
}
