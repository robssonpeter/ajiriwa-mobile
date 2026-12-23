import 'dart:async';
import 'dart:typed_data';

import 'package:ajiriwa/features/applications/domain/utils/attachment_kind.dart';
import 'package:ajiriwa/features/applications/presentation/screens/attachment_viewer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

// A valid 1x1 PNG
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0, 0x1F, 0x00, 0x05, 0x00, 0x01, 0xFF, 0x89, 0x99, 0x3D, 0x1D, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);
final _pdf = Uint8List.fromList('%PDF-1.4\n1 0 obj\n<<>>\nendobj\n%%EOF'.codeUnits);

void main() {
  group('AttachmentKind', () {
    test('is read from the file name, whatever the case', () {
      expect(AttachmentKind.of(fileName: 'CV.PDF'), AttachmentKind.pdf);
      expect(AttachmentKind.of(fileName: 'degree.Jpeg'), AttachmentKind.image);
      expect(AttachmentKind.of(fileName: 'scan.png'), AttachmentKind.image);
      expect(AttachmentKind.of(fileName: 'letter.docx'), AttachmentKind.other);
      expect(AttachmentKind.of(fileName: 'archive.zip'), AttachmentKind.other);
    });

    test('falls back to the link, ignoring the query string', () {
      expect(AttachmentKind.of(fileName: '', url: 'https://cdn.example.com/files/12/cert.pdf?v=3'), AttachmentKind.pdf);
      expect(AttachmentKind.of(fileName: null, url: 'https://cdn.example.com/p/photo.webp'), AttachmentKind.image);
    });

    test('a name without an extension is not guessed at', () {
      expect(AttachmentKind.of(fileName: 'resume'), AttachmentKind.other);
      expect(AttachmentKind.of(fileName: '.hidden'), AttachmentKind.other);
      expect(AttachmentKind.of(), AttachmentKind.other);
    });

    test('the file name wins over the link', () {
      expect(AttachmentKind.of(fileName: 'a.pdf', url: 'https://x/y/b.png'), AttachmentKind.pdf);
    });

    test('only real PDF bytes pass as a PDF', () {
      expect(AttachmentKind.looksLikePdf(_pdf), isTrue);
      expect(AttachmentKind.looksLikePdf(_png), isFalse);
      expect(AttachmentKind.looksLikePdf(Uint8List.fromList('<html>nope</html>'.codeUnits)), isFalse);
      expect(AttachmentKind.looksLikePdf(Uint8List(0)), isFalse);
    });
  });

  group('the viewer', () {
    Future<void> open(WidgetTester tester, {required AttachmentLoader loader, AttachmentKind kind = AttachmentKind.image, Locale locale = const Locale('en')}) async {
      await tester.pumpWidget(localizedApp(
        AttachmentViewerScreen(
          url: 'https://cdn.example.com/f/cert.png',
          title: 'Software Engineer',
          kind: kind,
          loader: loader,
          pdfBuilder: (context, bytes) => Text('PDF PAGES ${bytes.length}'),
        ),
        locale: locale,
      ));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('a picture is shown in the app, zoomable', (tester) async {
      await open(tester, loader: (url, progress) async => _png);

      expect(find.text('Software Engineer'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('a PDF goes to the PDF renderer', (tester) async {
      await open(tester, kind: AttachmentKind.pdf, loader: (url, progress) async => _pdf);

      expect(find.textContaining('PDF PAGES'), findsOneWidget);
    });

    testWidgets('a file named .pdf that is not one is not handed to the renderer', (tester) async {
      await open(tester, kind: AttachmentKind.pdf, loader: (url, progress) async => Uint8List.fromList('<html>login</html>'.codeUnits));

      expect(find.textContaining('PDF PAGES'), findsNothing);
      expect(find.text("We couldn't load this file. Check your connection and try again."), findsOneWidget);
    });

    testWidgets('while it downloads, there is a progress indicator', (tester) async {
      final pending = Completer<Uint8List>();
      await tester.pumpWidget(localizedApp(AttachmentViewerScreen(
        url: 'https://cdn.example.com/f/cert.png',
        title: 'Cert',
        kind: AttachmentKind.image,
        loader: (url, progress) => pending.future,
      )));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      pending.complete(_png);
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
    });

    testWidgets('a failed download says so, and can be retried or opened in another app', (tester) async {
      var calls = 0;
      await open(tester, loader: (url, progress) async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return _png;
      });

      expect(find.text("We couldn't load this file. Check your connection and try again."), findsOneWidget);
      expect(find.text('Open in another app'), findsWidgets);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.byType(InteractiveViewer), findsOneWidget);
    });

    testWidgets('an empty file is an error, not a blank screen', (tester) async {
      await open(tester, loader: (url, progress) async => Uint8List(0));
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('bytes that are not a picture are an error, not a blank screen', (tester) async {
      await open(tester, loader: (url, progress) async => Uint8List.fromList('not an image at all'.codeUnits));
      await tester.pump();
      await tester.pump();

      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('speaks Swahili', (tester) async {
      await open(tester, locale: const Locale('sw'), loader: (url, progress) async => throw Exception('x'));

      expect(find.text('Jaribu tena'), findsOneWidget);
      expect(find.text('Fungua kwenye programu nyingine'), findsWidgets);
    });
  });
}
