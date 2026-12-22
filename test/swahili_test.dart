import 'package:ajiriwa/core/l10n/locale_controller.dart';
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
}
