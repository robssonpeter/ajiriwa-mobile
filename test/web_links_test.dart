import 'dart:io';

import 'package:ajiriwa/core/navigation/app_router.dart';
import 'package:ajiriwa/core/navigation/web_links.dart';
import 'package:ajiriwa/core/push/push_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

String? _app(String url) => WebLinks.appLocationFor(Uri.parse(url));

void main() {
  group('website links as app screens', () {
    test('a shared job link, its AMP copy, the apply page and the browse panel open the job', () {
      expect(_app('https://www.ajiriwa.net/view-job/accountant-at-crdb'), '/job/accountant-at-crdb');
      expect(_app('https://www.ajiriwa.net/job-amp/accountant-at-crdb'), '/job/accountant-at-crdb');
      expect(_app('https://www.ajiriwa.net/apply/accountant-at-crdb'), '/job/accountant-at-crdb?apply=1');
      expect(_app('https://www.ajiriwa.net/browse/jobs?job=accountant-at-crdb'), '/job/accountant-at-crdb');
      expect(_app('https://www.ajiriwa.net/browse/jobs?q=nurse'), AppRouter.jobsPath);
    });

    test('an assessment opens the test, landing page or not', () {
      expect(_app('https://www.ajiriwa.net/assessment/tok123'), '/assessments/tok123');
      expect(_app('/assessment/tok123/take'), '/assessments/tok123');
    });

    test('the candidate\'s own pages open their screens', () {
      expect(_app('https://www.ajiriwa.net/my-applications'), AppRouter.applicationsPath);
      expect(_app('https://www.ajiriwa.net/my-interviews'), AppRouter.interviewsPath);
      expect(_app('https://www.ajiriwa.net/interview/schedule/abc'), AppRouter.interviewsPath);
      expect(_app('https://www.ajiriwa.net/save-jobs'), AppRouter.savedJobsPath);
      expect(_app('https://www.ajiriwa.net/my-resume'), AppRouter.resumeViewPath);
      expect(_app('https://www.ajiriwa.net/my-resume/edit'), AppRouter.resumeEditPath);
      expect(_app('https://www.ajiriwa.net/candidate/job-alerts'), AppRouter.jobAlertsPath);
      expect(_app('https://www.ajiriwa.net/subscription/select'), AppRouter.subscriptionPath);
    });

    test('pages the app does not have, and other sites, stay on the web', () {
      expect(_app('https://www.ajiriwa.net/'), isNull);
      expect(_app('https://www.ajiriwa.net/blog/how-to-write-a-cv'), isNull);
      expect(_app('https://www.ajiriwa.net/company/view/crdb'), isNull);
      expect(_app('https://example.com/view-job/accountant'), isNull);
    });

    test('the app\'s own locations are left alone', () {
      expect(WebLinks.redirectFor(Uri.parse('/job/accountant')), isNull);
      expect(WebLinks.redirectFor(Uri.parse('/dashboard')), isNull);
      expect(WebLinks.redirectFor(Uri.parse('/assessments/tok')), isNull);
      expect(WebLinks.redirectFor(Uri.parse('/view-job/accountant')), '/job/accountant');
    });

    test('a push carrying the assessment link opens the test', () {
      expect(PushService.pathFor({'url': '/assessment/tok123'}), '/assessments/tok123');
    });

    test('the Android manifest claims exactly the paths the app maps', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      final claimed = RegExp(r'android:pathPrefix="([^"]+)"').allMatches(manifest).map((m) => m.group(1)).toSet();
      expect(claimed, WebLinks.appLinkPathPrefixes.toSet());
      // Every claimed page leads to a screen.
      for (final prefix in WebLinks.appLinkPathPrefixes) {
        final sample = prefix.endsWith('/') ? '${prefix}x' : prefix;
        expect(_app('https://www.ajiriwa.net$sample'), isNotNull, reason: prefix);
      }
    });
  });

  group('the router', () {
    tearDown(() => AppRouter.deferredLocation = null);

    testWidgets('a website path opens the app screen', (tester) async {
      final router = GoRouter(
        initialLocation: '/view-job/accountant',
        redirect: (_, state) => WebLinks.redirectFor(state.uri),
        routes: [GoRoute(path: AppRouter.jobViewPath, builder: (_, s) => Text('JOB ${s.pathParameters['slug']}'))],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('JOB accountant'), findsOneWidget);
    });

    test('a waiting destination is handed out once', () {
      AppRouter.deferredLocation = '/assessments/tok';
      expect(AppRouter.takeDeferredLocation(), '/assessments/tok');
      expect(AppRouter.takeDeferredLocation(), isNull);
    });
  });
}
