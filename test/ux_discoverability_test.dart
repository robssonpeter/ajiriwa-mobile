import 'package:ajiriwa/core/di/injection_container.dart';
import 'package:ajiriwa/features/applications/data/models/application_model.dart';
import 'package:ajiriwa/features/job_alerts/presentation/bloc/job_alerts_bloc.dart';
import 'package:ajiriwa/features/job_alerts/presentation/bloc/job_alerts_event.dart';
import 'package:ajiriwa/features/job_alerts/presentation/bloc/job_alerts_state.dart';
import 'package:ajiriwa/features/job_alerts/presentation/screens/job_alerts_screen.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

class _FakeAlertsBloc extends Bloc<JobAlertsEvent, JobAlertsState> implements JobAlertsBloc {
  _FakeAlertsBloc() : super(const JobAlertsLoaded([])) {
    on<LoadJobAlertsEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerFactory<JobAlertsBloc>(() => _FakeAlertsBloc());
  });

  testWidgets('a search turns into a new alert with its words filled in', (tester) async {
    await tester.pumpWidget(localizedApp(
      const JobAlertsScreen(prefill: JobAlertPrefill(keywords: 'driver', location: 'Arusha')),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Keywords'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'driver'), findsWidgets);
    expect(find.widgetWithText(TextFormField, 'Arusha'), findsOneWidget);
  });

  testWidgets('without a search the screen opens normally, with no form', (tester) async {
    await tester.pumpWidget(localizedApp(const JobAlertsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Keywords'), findsNothing);
  });

  test('applications remember whether Auto-Apply sent them', () {
    Map<String, dynamic> json(Object? auto) => {
          'job_title': 'Dev',
          'job_id': 1,
          'applied_on': '2026-12-01',
          'application_status': 'Applied',
          'current_status': 'Applied',
          'time_ago': 'a day ago',
          'company_name': 'Co',
          'application_id': 5,
          if (auto != null) 'auto_applied': auto,
        };

    expect(ApplicationModel.fromJson(json(true)).toEntity().autoApplied, isTrue);
    expect(ApplicationModel.fromJson(json(1)).toEntity().autoApplied, isTrue);
    expect(ApplicationModel.fromJson(json(false)).toEntity().autoApplied, isFalse);
    expect(ApplicationModel.fromJson(json(null)).toEntity().autoApplied, isFalse);
  });

  test('applications carry the company logo when the server sends one', () {
    Map<String, dynamic> json(String? logo) => {
          'job_title': 'Dev',
          'job_id': 1,
          'applied_on': '2026-12-01',
          'application_status': 'Applied',
          'current_status': 'Applied',
          'time_ago': 'a day ago',
          'company_name': 'Securiport',
          'application_id': 5,
          if (logo != null) 'company_logo_url': logo,
        };

    expect(ApplicationModel.fromJson(json('https://cdn.test/logo.png')).toEntity().companyLogoUrl, 'https://cdn.test/logo.png');
    expect(ApplicationModel.fromJson(json(null)).toEntity().companyLogoUrl, isNull);
  });
}
