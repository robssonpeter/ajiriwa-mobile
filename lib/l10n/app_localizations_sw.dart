// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swahili (`sw`).
class AppLocalizationsSw extends AppLocalizations {
  AppLocalizationsSw([String locale = 'sw']) : super(locale);

  @override
  String get navDashboard => 'Nyumbani';

  @override
  String get navJobs => 'Kazi';

  @override
  String get navApplications => 'Maombi';

  @override
  String get navSaved => 'Hifadhi';

  @override
  String get navProfile => 'Wasifu';

  @override
  String get language => 'Lugha';

  @override
  String get chooseLanguage => 'Chagua lugha';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSwahili => 'Kiswahili';

  @override
  String get continueLabel => 'Endelea';

  @override
  String get myProfile => 'Wasifu wangu';

  @override
  String get editProfile => 'Hariri wasifu';

  @override
  String get logOut => 'Ondoka';

  @override
  String get logOutConfirm => 'Una uhakika unataka kuondoka?';

  @override
  String get cancel => 'Ghairi';

  @override
  String get switchProfile => 'Badili wasifu';

  @override
  String get myResume => 'CV yangu';

  @override
  String get jobSearch => 'Kutafuta kazi';

  @override
  String get account => 'Akaunti';

  @override
  String get support => 'Msaada';

  @override
  String get viewResume => 'Tazama CV';

  @override
  String get editResume => 'Hariri CV';

  @override
  String get uploadDocuments => 'Pakia nyaraka';

  @override
  String get autoApply => 'Omba kiotomatiki';

  @override
  String get autoApplySubtitle => 'Omba kazi zinazokufaa kiotomatiki';

  @override
  String get jobAlerts => 'Arifa za kazi';

  @override
  String get jobAlertsSubtitle => 'Pata taarifa za kazi zinazokufaa';

  @override
  String get personalInformation => 'Taarifa binafsi';

  @override
  String get changePassword => 'Badilisha nenosiri';

  @override
  String get notificationSettings => 'Mipangilio ya arifa';

  @override
  String get appearance => 'Mwonekano';

  @override
  String get appearanceLight => 'Mwanga';

  @override
  String get appearanceDark => 'Giza';

  @override
  String get appearanceSystem => 'Fuata simu yangu';

  @override
  String get helpCenter => 'Kituo cha msaada';

  @override
  String get contactSupport => 'Wasiliana na msaada';

  @override
  String get aboutAjiriwa => 'Kuhusu Ajiriwa';

  @override
  String get visitUs => 'Tutembelee ajiriwa.net';

  @override
  String get myApplications => 'Maombi yangu';

  @override
  String get tabAll => 'Yote';

  @override
  String get tabSubmitted => 'Yaliyotumwa';

  @override
  String get tabDrafts => 'Rasimu';

  @override
  String sectionUnfinished(int count) {
    return 'Hayajakamilika ($count)';
  }

  @override
  String get sectionSubmitted => 'Yaliyotumwa';

  @override
  String get sectionClosedDrafts => 'Rasimu za kazi zilizofungwa';

  @override
  String get retry => 'Jaribu tena';

  @override
  String get continueApplication => 'Endelea';

  @override
  String get autoTag => 'Kiotomatiki';

  @override
  String get browseJobs => 'Angalia kazi';

  @override
  String get emptySubmittedTitle => 'Hakuna maombi yaliyotumwa';

  @override
  String get emptySubmittedMessage => 'Maombi unayotuma yataonekana hapa.';

  @override
  String get emptyDraftsTitle => 'Hakuna rasimu';

  @override
  String get emptyDraftsMessage =>
      'Maombi uliyoanza lakini hukumaliza huhifadhiwa hapa.';

  @override
  String get emptyApplicationsTitle => 'Bado hujaomba kazi yoyote';

  @override
  String get emptyApplicationsMessage =>
      'Tafuta kazi unayoipenda na uombe kwa kugusa mara chache.';

  @override
  String get statusDraft => 'Rasimu';

  @override
  String get statusApplied => 'Umeomba';

  @override
  String get statusRejected => 'Imekataliwa';

  @override
  String get statusShortlisted => 'Umechaguliwa awali';

  @override
  String get statusToBeInterviewed => 'Utafanyiwa usaili';

  @override
  String get statusInterviewed => 'Umefanyiwa usaili';

  @override
  String get statusSelected => 'Umechaguliwa';

  @override
  String get statusPending => 'Inasubiri';

  @override
  String closedDraftSaved(String when) {
    return 'Imefungwa · rasimu ilihifadhiwa $when';
  }

  @override
  String closesDraftSaved(String day, String when) {
    return 'Inafungwa $day · ilihifadhiwa $when';
  }

  @override
  String draftSaved(String when) {
    return 'Rasimu ilihifadhiwa $when';
  }

  @override
  String appliedWhen(String when, String date) {
    return 'Uliomba $when · $date';
  }

  @override
  String get timeAgoJustNow => 'sasa hivi';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dakika $count zilizopita',
      one: 'dakika 1 iliyopita',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saa $count zilizopita',
      one: 'saa 1 iliyopita',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'siku $count zilizopita',
      one: 'siku 1 iliyopita',
    );
    return '$_temp0';
  }

  @override
  String timeAgoWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'wiki $count zilizopita',
      one: 'wiki 1 iliyopita',
    );
    return '$_temp0';
  }

  @override
  String timeAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'miezi $count iliyopita',
      one: 'mwezi 1 uliopita',
    );
    return '$_temp0';
  }

  @override
  String timeAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'miaka $count iliyopita',
      one: 'mwaka 1 uliopita',
    );
    return '$_temp0';
  }
}
