import 'package:ajiriwa/features/applications/domain/entities/application.dart';
import 'package:ajiriwa/features/applications/domain/utils/application_status.dart';
import 'package:ajiriwa/features/jobs/presentation/widgets/apply_cv_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

Application _app(int id, String status, {String? deadline, bool? open}) => Application(
      jobTitle: 'Job $id',
      jobId: id,
      appliedOn: '2026-12-01',
      applicationStatus: status,
      currentStatus: status,
      timeAgo: 'a day ago',
      companyName: 'Co',
      applicationId: id,
      deadline: deadline,
      jobSlug: 'job-$id',
      jobOpen: open,
    );

void main() {
  final now = DateTime(2026, 12, 21);

  group('GroupedApplications', () {
    test('open drafts first, then submitted, then closed drafts', () {
      final groups = GroupedApplications.from([
        _app(1, 'Applied'),
        _app(2, 'Drafted', deadline: '2027-01-15', open: true),
        _app(3, 'Drafted', deadline: '2026-11-01', open: false),
        _app(4, 'Drafted', deadline: '2026-12-20'), // deadline passed, no flag
        _app(5, 'Drafted'), // an older server that sends nothing: assume it can be finished
      ], now: now);

      expect(groups.unfinished.map((a) => a.applicationId), [2, 5]);
      expect(groups.submitted.map((a) => a.applicationId), [1]);
      expect(groups.closedDrafts.map((a) => a.applicationId), [3, 4]);
    });

    test('a draft stays open through its closing day', () {
      final groups = GroupedApplications.from([_app(1, 'Drafted', deadline: '2026-12-21', open: true)], now: now);
      expect(groups.unfinished, hasLength(1));
    });
  });

  group('status words', () {
    test('every status the server sends has a name', () {
      expect(applicationStatusLabel(0), 'Draft');
      expect(applicationStatusLabel(1), 'Applied');
      expect(applicationStatusLabel(3), 'Shortlisted');
      expect(applicationStatusLabel(6), 'Selected');
    });

    test('an unknown number reads as Pending, never Unknown', () {
      expect(applicationStatusLabel(99), 'Pending');
      expect(applicationStatusLabel(null), 'Pending');
    });

    test('closing days read as day and month', () {
      expect(formatClosingDay('2027-01-15'), '15 Jan');
      expect(formatClosingDay('garbage'), isNull);
      expect(formatClosingDay(null), isNull);
    });
  });

  group('ApplyCvCard', () {
    Future<void> pump(WidgetTester tester, {required bool canChange, VoidCallback? onPreview, VoidCallback? onChange}) {
      return tester.pumpWidget(localizedApp(
        Scaffold(
          body: ApplyCvCard(
            profileName: 'Business Manager / System Developer',
            canChange: canChange,
            onPreview: onPreview ?? () {},
            onChange: onChange ?? () {},
          ),
        ),
      ));
    }

    testWidgets('names the CV and offers a preview', (tester) async {
      var previewed = false;
      await pump(tester, canChange: false, onPreview: () => previewed = true);

      expect(find.text('CV you will send'), findsOneWidget);
      expect(find.text('Business Manager / System Developer'), findsOneWidget);
      expect(find.text('Change'), findsNothing);

      await tester.tap(find.text('Preview'));
      expect(previewed, isTrue);
    });

    testWidgets('offers Change only when there is another profile', (tester) async {
      var changed = false;
      await pump(tester, canChange: true, onChange: () => changed = true);

      await tester.tap(find.text('Change'));
      expect(changed, isTrue);
    });
  });
}
