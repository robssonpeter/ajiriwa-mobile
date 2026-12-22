import 'package:ajiriwa/features/applications/data/models/application_details_model.dart';
import 'package:ajiriwa/features/applications/presentation/widgets/draft_application_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

ApplicationJobModel _job({String? slug = 'concord-ai-job', String deadline = '2099-01-15', bool expired = false}) =>
    ApplicationJobModel.fromJson({
      'id': 7,
      'slug': slug,
      'title': 'Entry-Level Full Stack Developer',
      'deadline': deadline,
      'expired': expired,
      'company': {'id': 1, 'name': 'Concord AI'},
      'type': {'id': 1, 'name': 'Full-Time'},
    });

Widget _host(Widget bar) => localizedApp(Scaffold(bottomNavigationBar: bar));

void main() {
  testWidgets('an open draft offers Continue and hands over the job slug', (tester) async {
    String? opened;
    await tester.pumpWidget(_host(DraftApplicationBar(job: _job(), onContinue: (slug) => opened = slug)));

    expect(find.text('Continue application'), findsOneWidget);
    expect(find.text('Open until 15 Jan 2099'), findsOneWidget);

    await tester.tap(find.text('Continue application'));
    expect(opened, 'concord-ai-job');
  });

  testWidgets('a draft whose deadline passed explains that it has closed', (tester) async {
    await tester.pumpWidget(_host(DraftApplicationBar(job: _job(deadline: '2026-12-05'), onContinue: (_) {})));

    expect(find.text('Continue application'), findsNothing);
    expect(find.textContaining('has closed'), findsOneWidget);
  });

  testWidgets('a job flagged expired is closed even with a future deadline', (tester) async {
    await tester.pumpWidget(_host(DraftApplicationBar(job: _job(expired: true), onContinue: (_) {})));
    expect(find.textContaining('has closed'), findsOneWidget);
  });

  testWidgets('an open draft without a slug shows nothing rather than a dead button', (tester) async {
    await tester.pumpWidget(_host(DraftApplicationBar(job: _job(slug: null), onContinue: (_) {})));
    expect(find.text('Continue application'), findsNothing);
    expect(find.textContaining('has closed'), findsNothing);
  });
}
