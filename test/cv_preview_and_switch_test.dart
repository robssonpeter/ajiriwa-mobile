import 'dart:typed_data';

import 'package:ajiriwa/core/platform/screen_security.dart';
import 'package:ajiriwa/features/auth/domain/entities/user.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_state.dart';
import 'package:ajiriwa/features/auth/presentation/widgets/choose_cv_sheet.dart';
import 'package:ajiriwa/features/jobs/data/models/job_details_model.dart';
import 'package:ajiriwa/features/jobs/domain/entities/job_eligibility.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/bloc.dart';
import 'package:ajiriwa/features/jobs/presentation/widgets/apply_button.dart';
import 'package:ajiriwa/features/resume/presentation/screens/cv_pdf_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

final _pdf = Uint8List.fromList('%PDF-1.7\n'.codeUnits);

const _profiles = [
  {'id': 1, 'label': 'Peter Mgembe', 'title': 'Driver', 'completion_percentage': 45},
  {'id': 2, 'label': 'Peter Mgembe', 'title': 'Sales Officer', 'completion_percentage': 92},
];

void main() {
  group('CV preview', () {
    setUp(ScreenSecurity.resetForTest);

    testWidgets('says it is preparing, then shows the pages of the PDF', (tester) async {
      String? askedTemplate = 'unset';
      await tester.pumpWidget(localizedApp(CvPdfPreviewScreen(
        template: 'stockholm',
        loader: (t) async {
          askedTemplate = t;
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return _pdf;
        },
        canLeaveApp: () async => true,
        pdfBuilder: (_, bytes) => Text('pages: ${bytes.length}'),
      )));

      expect(find.text('Preparing your resume PDF...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 60));

      expect(askedTemplate, 'stockholm');
      expect(find.text('pages: ${_pdf.length}'), findsOneWidget);
    });

    testWidgets('something that is not a PDF offers to try again', (tester) async {
      var calls = 0;
      await tester.pumpWidget(localizedApp(CvPdfPreviewScreen(
        loader: (_) async {
          calls++;
          return Uint8List.fromList('<html>error</html>'.codeUnits);
        },
        canLeaveApp: () async => true,
        pdfBuilder: (_, __) => const Text('pages'),
      )));
      await tester.pumpAndSettle();

      expect(find.text('Try again'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });

    testWidgets('a locked CV keeps screenshots blocked; a CV that may leave the app does not', (tester) async {
      await tester.pumpWidget(localizedApp(CvPdfPreviewScreen(
        loader: (_) async => _pdf,
        canLeaveApp: () async => false,
        pdfBuilder: (_, __) => const Text('pages'),
      )));
      await tester.pumpAndSettle();
      expect(ScreenSecurity.holders, 1);

      await tester.pumpWidget(const SizedBox());
      expect(ScreenSecurity.holders, 0);

      await tester.pumpWidget(localizedApp(CvPdfPreviewScreen(
        loader: (_) async => _pdf,
        canLeaveApp: () async => true,
        pdfBuilder: (_, __) => const Text('pages'),
      )));
      await tester.pumpAndSettle();
      expect(ScreenSecurity.holders, 0);
    });
  });

  testWidgets('the CV choice shows how complete each profile is and returns the one picked', (tester) async {
    int? picked = -1;
    await tester.pumpWidget(localizedApp(Builder(
      builder: (context) => TextButton(
        onPressed: () async => picked = await showChooseCvSheet(context, profiles: _profiles, selectedId: 1),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Driver · 45% complete'), findsOneWidget);
    expect(find.text('Sales Officer · 92% complete'), findsOneWidget);

    await tester.tap(find.text('Sales Officer · 92% complete'));
    await tester.pumpAndSettle();
    expect(picked, 2);
  });

  group('Complete profile to apply', () {
    Future<void> pump(WidgetTester tester, List<Map<String, dynamic>> profiles) {
      final job = JobDetailsModel.fromJson({
        'id': 3,
        'slug': 'sales-officer',
        'title': 'Sales Officer',
        'deadline': '2099-01-01',
        'company': {'id': 2, 'name': 'Ajiriwa Network'},
        'type': {'id': 1, 'name': 'Full time'},
      }).toEntity();
      return tester.pumpWidget(localizedApp(MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(create: (_) => _FakeAuthBloc(profiles)),
          BlocProvider<ApplyBloc>(create: (_) => _FakeApplyBloc()),
        ],
        child: Scaffold(body: ApplyButton(jobDetails: job)),
      )));
    }

    testWidgets('offers another CV when the person has more than one', (tester) async {
      await pump(tester, _profiles);

      expect(find.text('Complete Profile to Apply'), findsOneWidget);
      expect(find.text('Use another CV'), findsOneWidget);
    });

    testWidgets('says nothing about other CVs when there is only one', (tester) async {
      await pump(tester, _profiles.take(1).toList());

      expect(find.text('Complete Profile to Apply'), findsOneWidget);
      expect(find.text('Use another CV'), findsNothing);
    });
  });
}

class _FakeAuthBloc extends Cubit<AuthState> implements AuthBloc {
  _FakeAuthBloc(List<Map<String, dynamic>> profiles)
      : super(Authenticated(User(
          id: 1,
          name: 'Peter',
          email: 'p@example.test',
          token: 't',
          candidates: profiles,
          selectedCandidateId: 1,
        )));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeApplyBloc extends Cubit<ApplyState> implements ApplyBloc {
  _FakeApplyBloc()
      : super(const ApplyEligibilityReady(
          eligible: false,
          details: JobEligibility(
            eligible: false,
            profileCompletion: ProfileCompletion(percentage: 45, missingSections: [], criticalMissing: []),
            jobRequirements: JobRequirements(requiredSkills: [], missingSkills: [], meetsRequirements: false),
            screeningRequired: false,
            hasExternalUrl: false,
            hasInstructionInDescription: false,
            applicationMethod: 'ajiriwa',
          ),
        ));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
