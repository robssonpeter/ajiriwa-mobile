import 'package:ajiriwa/features/applications/domain/entities/application_details.dart';
import 'package:ajiriwa/features/applications/presentation/widgets/employer_replies_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

EmployerReply _reply({
  String direction = 'employer',
  String summary = 'They would like to interview you on Friday.',
  String outcome = 'interview',
  String action = 'Confirm that you will attend.',
  String body = 'Dear Peter,\nWe invite you for an interview on Friday at 10:00.',
}) =>
    EmployerReply.fromJson({
      'id': 1,
      'direction': direction,
      'from_name': 'Acme HR',
      'from_address': 'hr@acme.com',
      'subject': 'Interview invitation',
      'body': body,
      'summary': summary,
      'outcome': outcome,
      'action_required': action,
      'received_at': '2026-12-20T09:30:00+03:00',
    });

void main() {
  group('EmployerReply', () {
    test('reads what the server sends', () {
      final reply = _reply();

      expect(reply.fromName, 'Acme HR');
      expect(reply.outcome, 'interview');
      expect(reply.receivedAt, isNotNull);
      expect(reply.fromCandidate, isFalse);
      expect(_reply(direction: 'candidate').fromCandidate, isTrue);
    });

    test('falls back to the address when there is no name, and survives missing fields', () {
      final reply = EmployerReply.fromJson({'id': 2, 'from_address': 'jobs@acme.com'});

      expect(reply.fromName, 'jobs@acme.com');
      expect(reply.summary, '');
      expect(reply.receivedAt, isNull);
    });
  });

  group('EmployerRepliesCard', () {
    testWidgets('says nothing when there are no messages', (tester) async {
      await tester.pumpWidget(localizedApp(const Scaffold(body: EmployerRepliesCard(replies: []))));

      expect(find.text('Messages from the employer'), findsNothing);
    });

    testWidgets('shows the reading, what is needed, and the full text on request', (tester) async {
      await tester.pumpWidget(localizedApp(Scaffold(body: SingleChildScrollView(child: EmployerRepliesCard(replies: [_reply()])))));

      expect(find.text('Messages from the employer'), findsOneWidget);
      expect(find.text('Interview invitation'), findsOneWidget);
      expect(find.text('They would like to interview you on Friday.'), findsOneWidget);
      expect(find.textContaining('Confirm that you will attend.'), findsOneWidget);
      expect(find.textContaining('We invite you for an interview'), findsNothing);

      await tester.tap(find.text('Show full message'));
      await tester.pump();
      expect(find.textContaining('We invite you for an interview'), findsOneWidget);

      await tester.tap(find.text('Hide'));
      await tester.pump();
      expect(find.textContaining('We invite you for an interview'), findsNothing);
    });

    testWidgets('is in Swahili in Swahili', (tester) async {
      await tester.pumpWidget(localizedApp(
        Scaffold(body: SingleChildScrollView(child: EmployerRepliesCard(replies: [_reply()]))),
        locale: const Locale('sw'),
      ));

      expect(find.text('Ujumbe kutoka kwa mwajiri'), findsOneWidget);
      expect(find.text('Mwaliko wa usaili'), findsOneWidget);
      expect(find.text('Onyesha ujumbe wote'), findsOneWidget);
    });

    testWidgets('your own answers are marked as yours', (tester) async {
      await tester.pumpWidget(localizedApp(Scaffold(
        body: SingleChildScrollView(
          child: EmployerRepliesCard(replies: [_reply(direction: 'candidate', outcome: '', action: '', summary: 'I will attend.')]),
        ),
      )));

      expect(find.textContaining('You'), findsWidgets);
      expect(find.text('I will attend.'), findsOneWidget);
    });
  });
}
