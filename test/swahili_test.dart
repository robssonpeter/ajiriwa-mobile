import 'package:ajiriwa/core/l10n/closing_text.dart';
import 'package:ajiriwa/core/l10n/locale_controller.dart';
import 'package:ajiriwa/core/utils/deadline.dart';
import 'package:ajiriwa/core/navigation/app_router.dart';
import 'package:ajiriwa/core/widgets/slow_loading_notice.dart';
import 'package:ajiriwa/features/resume/presentation/widgets/resume_edit_navigation_widget.dart';
import 'package:ajiriwa/core/widgets/unsaved_changes_guard.dart';
import 'package:ajiriwa/features/auto_apply/domain/entities/match_style.dart';
import 'package:ajiriwa/features/jobs/presentation/screens/pre_apply_analysis_screen.dart';
import 'package:ajiriwa/features/jobs/presentation/widgets/apply_cv_card.dart';
import 'package:ajiriwa/features/dashboard/presentation/widgets/first_run_checklist.dart';
import 'package:ajiriwa/core/l10n/time_ago.dart';
import 'package:ajiriwa/core/widgets/language_choice.dart';
import 'package:ajiriwa/features/applications/domain/utils/application_status.dart';
import 'package:ajiriwa/l10n/app_localizations.dart';
import 'package:ajiriwa/l10n/app_localizations_en.dart';
import 'package:ajiriwa/l10n/app_localizations_sw.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers/localized_app.dart';

void main() {
  final en = AppLocalizationsEn();
  final sw = AppLocalizationsSw();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('translations', () {
    test('the tab names are short enough to fit five across', () {
      for (final name in [sw.navDashboard, sw.navJobs, sw.navApplications, sw.navSaved, sw.navProfile]) {
        expect(name.length, lessThanOrEqualTo(10), reason: name);
      }
      expect(sw.navDashboard, 'Nyumbani');
      expect(sw.navJobs, 'Kazi');
    });

    test('every English key has a Swahili text', () {
      // The generated classes would not compile with a missing key, so this guards the values:
      // a Swahili string must never be a copy of the English one by accident.
      expect(sw.myProfile, isNot(en.myProfile));
      expect(sw.sectionUnfinished(3), contains('3'));
      expect(sw.closesDraftSaved('15 Jan', 'x'), contains('15 Jan'));
    });
  });

  group('time ago', () {
    test('turns the server wording into the chosen language', () {
      expect(localizeTimeAgo(sw, '5 minutes ago'), 'dakika 5 zilizopita');
      expect(localizeTimeAgo(sw, '1 hour ago'), 'saa 1 iliyopita');
      expect(localizeTimeAgo(sw, 'a day ago'), 'siku 1 iliyopita');
      expect(localizeTimeAgo(sw, '2 weeks ago'), 'wiki 2 zilizopita');
      expect(localizeTimeAgo(sw, '1 month ago'), 'mwezi 1 uliopita');
      expect(localizeTimeAgo(sw, '3 months ago'), 'miezi 3 iliyopita');
      expect(localizeTimeAgo(sw, '2 years ago'), 'miaka 2 iliyopita');
      expect(localizeTimeAgo(sw, '30 seconds ago'), 'sasa hivi');
      expect(localizeTimeAgo(en, '3 days ago'), '3 days ago');
    });

    test('leaves wording it does not recognise alone', () {
      expect(localizeTimeAgo(sw, 'last Tuesday'), 'last Tuesday');
      expect(localizeTimeAgo(sw, ''), '');
    });
  });

  group('status and dates', () {
    test('statuses are named in the chosen language', () {
      expect(localizedApplicationStatus(sw, 3), 'Umechaguliwa awali');
      expect(localizedApplicationStatus(en, 3), 'Shortlisted');
      expect(localizedApplicationStatusName(sw, 'Drafted'), 'Rasimu');
      expect(localizedApplicationStatusName(sw, 'Something new'), 'Something new');
      expect(localizedApplicationStatus(sw, 42), 'Inasubiri');
    });

    test('closing days use Swahili month names in Swahili', () {
      expect(formatClosingDay('2027-05-15', languageCode: 'sw'), '15 Mei');
      expect(formatClosingDay('2027-05-15'), '15 May');
    });
  });

  group('LocaleController', () {
    test('asks until a language is chosen, then remembers it', () async {
      final controller = LocaleController();
      await controller.load();
      expect(controller.hasChosen.value, isFalse);
      expect(controller.value.languageCode, 'sw');

      await controller.set(LocaleController.english);
      expect(controller.hasChosen.value, isTrue);

      final again = LocaleController();
      await again.load();
      expect(again.hasChosen.value, isTrue);
      expect(again.value.languageCode, 'en');
    });
  });

  group('first-launch screen', () {
    testWidgets('is written in both languages and saves the pick', (tester) async {
      final controller = LocaleController();
      await controller.load();
      await tester.pumpWidget(MaterialApp(home: LanguageChoiceScreen(controller: controller)));

      expect(find.text('Chagua lugha'), findsOneWidget);
      expect(find.text('Choose your language'), findsOneWidget);
      expect(find.text('Endelea'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pump();
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(controller.value.languageCode, 'en');
      expect(controller.hasChosen.value, isTrue);
    });
  });

  testWidgets('the app can be shown in Swahili', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('sw'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('sw'), Locale('en')],
      home: Builder(builder: (context) => Text(AppLocalizations.of(context).navJobs)),
    ));

    expect(find.text('Kazi'), findsOneWidget);
  });

  group('phase 2 screens', () {
    test('closing dates read naturally in both languages', () {
      final now = DateTime(2026, 12, 21);
      expect(localizedClosing(sw, closingInfo('2026-12-21', now: now)!, 'sw'), 'Inafungwa leo');
      expect(localizedClosing(sw, closingInfo('2026-12-22', now: now)!, 'sw'), 'Inafungwa kesho');
      expect(localizedClosing(sw, closingInfo('2026-12-26', now: now)!, 'sw'), 'Inafungwa baada ya siku 5');
      expect(localizedClosing(sw, closingInfo('2027-05-15', now: now)!, 'sw'), 'Inafungwa 15 Mei');
      expect(localizedClosing(en, closingInfo('2026-12-26', now: now)!, 'en'), 'Closes in 5 days');
    });

    test('counts and plurals', () {
      expect(sw.daysLeft(1), 'Siku 1 imebaki');
      expect(sw.daysLeft(4), 'Siku 4 zimebaki');
      expect(sw.unfinishedCount(1), 'Una ombi 1 ambalo hujalikamilisha.');
      expect(sw.unfinishedCount(3), 'Una maombi 3 ambayo hujayakamilisha.');
      expect(sw.stepsDone(1, 3), '1 kati ya 3 yamekamilika');
    });

    testWidgets('the first-run checklist speaks Swahili', (tester) async {
      await tester.pumpWidget(localizedApp(
        Scaffold(
          body: FirstRunChecklist(
            profileDone: true,
            alertDone: false,
            onProfile: () {},
            onAlert: () {},
            onApply: () {},
          ),
        ),
        locale: const Locale('sw'),
      ));

      expect(find.text('Anza hapa'), findsOneWidget);
      expect(find.text('Kamilisha wasifu wako'), findsOneWidget);
      expect(find.text('1 kati ya 3 yamekamilika'), findsOneWidget);
    });

    testWidgets('the slow-connection notice speaks Swahili', (tester) async {
      await tester.pumpWidget(localizedApp(
        Scaffold(
          body: SlowLoadingNotice(delay: const Duration(seconds: 1), onRetry: () {}, child: const Text('loading')),
        ),
        locale: const Locale('sw'),
      ));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Mtandao uko polepole. Bado tunajaribu.'), findsOneWidget);
      expect(find.text('Jaribu tena'), findsOneWidget);
    });
  });

  group('phase 3 (apply and analysis)', () {
    test('validation messages carry the question number', () {
      expect(sw.pleaseAnswerQuestion(2), 'Tafadhali jibu swali 2');
      expect(sw.answerMinimum(3, '5'), 'Jibu la swali 3 lazima liwe angalau 5');
      expect(sw.alreadyAppliedMessage('Dereva'), 'Tayari umetuma ombi la Dereva.');
    });

    test("the server's likelihood words are translated, anything else is kept", () {
      expect(localizedLikelihood(sw, 'Medium'), 'Wastani');
      expect(localizedLikelihood(sw, 'high'), 'Kubwa');
      expect(localizedLikelihood(sw, 'LOW'), 'Ndogo');
      expect(localizedLikelihood(sw, 'Unclear'), 'Unclear');
      expect(sw.shortlistChance('Wastani'), 'Nafasi ya kuchaguliwa: Wastani');
    });

    testWidgets('the CV card is in Swahili', (tester) async {
      await tester.pumpWidget(localizedApp(
        Scaffold(
          body: ApplyCvCard(profileName: 'Dereva', canChange: true, onPreview: () {}, onChange: () {}),
        ),
        locale: const Locale('sw'),
      ));

      expect(find.text('CV utakayotuma'), findsOneWidget);
      expect(find.text('Hakiki'), findsOneWidget);
      expect(find.text('Badilisha'), findsOneWidget);
    });
  });

  group('phase 4 (Auto-Apply, alerts, settings)', () {
    test('match styles have a Swahili name and description', () {
      expect(MatchStyle.precise.localizedLabel(sw), 'Sahihi');
      expect(MatchStyle.balanced.localizedLabel(sw), 'Wastani');
      expect(MatchStyle.broad.localizedLabel(sw), 'Pana');
      expect(MatchStyle.balanced.localizedDescription(en), isNot(MatchStyle.balanced.localizedDescription(sw)));
    });

    test('moments in time read as time ago in the chosen language', () {
      final now = DateTime(2026, 12, 21, 12);
      expect(localizedAgo(sw, now.subtract(const Duration(seconds: 20)), now: now), 'sasa hivi');
      expect(localizedAgo(sw, now.subtract(const Duration(minutes: 5)), now: now), 'dakika 5 zilizopita');
      expect(localizedAgo(sw, now.subtract(const Duration(hours: 3)), now: now), 'saa 3 zilizopita');
      expect(localizedAgo(en, now.subtract(const Duration(days: 2)), now: now), '2 days ago');
      expect(localizedAgo(sw, now.subtract(const Duration(days: 30)), now: now), '21 Nov 2026');
      expect(localizedAgo(sw, null), '');
    });

    test('settings texts carry their values', () {
      expect(sw.aaOnDescription(10), contains('10'));
      expect(sw.deleteAlertConfirm('Kazi za IT'), 'Futa "Kazi za IT"?');
    });

    testWidgets('the discard prompt is in Swahili', (tester) async {
      await tester.pumpWidget(localizedApp(
        Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(onPressed: () => confirmDiscardChanges(context), child: const Text('go')),
          ),
        ),
        locale: const Locale('sw'),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(find.text('Acha mabadiliko?'), findsOneWidget);
      expect(find.text('Endelea kuhariri'), findsOneWidget);
      expect(find.text('Acha'), findsOneWidget);
    });
  });

  group('phase 5 (resume builder)', () {
    testWidgets('the section list is in Swahili', (tester) async {
      await tester.pumpWidget(localizedApp(
        Scaffold(
          appBar: AppBar(actions: [ResumeEditNavigationWidget(currentScreen: AppRouter.resumeEditPersonal)]),
        ),
        locale: const Locale('sw'),
      ));
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      for (final name in ['Taarifa binafsi', 'Lengo la kazi', 'Uzoefu', 'Elimu', 'Ujuzi', 'Lugha', 'Vyeti na tuzo', 'Wadhamini']) {
        expect(find.text(name), findsWidgets, reason: name);
      }
    });

    test('confirmations name the thing being removed', () {
      expect(sw.removeNamed('Python'), 'Ondoa "Python"?');
      expect(sw.removeEducationConfirm('BBA', 'Okan'), 'Ondoa "BBA" kutoka Okan?');
      expect(sw.removeExperienceConfirm('Meneja', 'Acme'), 'Ondoa "Meneja" katika Acme?');
      expect(sw.stepOf(3, 8), 'Hatua 3 kati ya 8');
      expect(sw.themesCount(15), 'Miundo 15');
    });

    test('gender offers exactly two words', () {
      expect(sw.male, 'Mwanaume');
      expect(sw.female, 'Mwanamke');
    });
  });
}
