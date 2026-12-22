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

  @override
  String get greetingMorning => 'Habari za asubuhi';

  @override
  String get greetingAfternoon => 'Habari za mchana';

  @override
  String get greetingEvening => 'Habari za jioni';

  @override
  String get recommendedForYou => 'Zilizopendekezwa kwako';

  @override
  String get seeAll => 'Ona zote';

  @override
  String get viewAll => 'Ona zote';

  @override
  String get notifications => 'Arifa';

  @override
  String get defaultCv => 'CV ya kawaida';

  @override
  String get noRecommendationsTitle => 'Bado hakuna mapendekezo';

  @override
  String get noRecommendationsMessage =>
      'Kamilisha wasifu wako ili upate kazi zinazokufaa';

  @override
  String get badgeNew => 'Mpya';

  @override
  String get badgeLastDay => 'Siku ya mwisho';

  @override
  String get noApplicationsTitle => 'Bado hakuna maombi';

  @override
  String get noApplicationsMessage =>
      'Anza kuomba kazi zilizo juu ili ufuatilie maendeleo yako hapa.';

  @override
  String get jobNoLongerAvailable => 'Kazi haipatikani tena';

  @override
  String get tryAgain => 'Jaribu tena';

  @override
  String get today => 'Leo';

  @override
  String get yesterday => 'Jana';

  @override
  String get autoApplyOnTitle => 'Kuomba kiotomatiki kumewashwa';

  @override
  String get autoApplyOffTitle => 'Ruhusu kuomba kiotomatiki kukutumia maombi';

  @override
  String get autoApplyWaiting => 'Tutakuomba kazi zinazokufaa';

  @override
  String get autoApplySetupHint =>
      'Weka mipangilio mara moja nayo itaomba kazi zinazokufaa.';

  @override
  String get manage => 'Simamia';

  @override
  String get setUp => 'Weka';

  @override
  String get getStarted => 'Anza hapa';

  @override
  String get stepProfile => 'Kamilisha wasifu wako';

  @override
  String get stepAlert => 'Weka arifa ya kazi';

  @override
  String get stepApply => 'Omba kazi yako ya kwanza';

  @override
  String get slowConnection => 'Mtandao uko polepole. Bado tunajaribu.';

  @override
  String get offlineJobs =>
      'Huna mtandao. Unaona kazi za mara ya mwisho uliposoma.';

  @override
  String get jobDetailsTitle => 'Maelezo ya kazi';

  @override
  String get aboutThisJob => 'Kuhusu kazi hii';

  @override
  String get shareJob => 'Shiriki kazi';

  @override
  String get saveJob => 'Hifadhi kazi';

  @override
  String get removeFromSaved => 'Ondoa kwenye zilizohifadhiwa';

  @override
  String get optimizeCvForJob => 'Boresha CV kwa kazi hii';

  @override
  String get applyNow => 'Omba sasa';

  @override
  String get viewApplication => 'Tazama ombi';

  @override
  String get closedLabel => 'Imefungwa';

  @override
  String get checkingEligibility => 'Inakagua kama unastahili';

  @override
  String get completeProfileToApply => 'Kamilisha wasifu ili uombe';

  @override
  String get submittingApplication => 'Inatuma ombi';

  @override
  String get loginRequiredTitle => 'Unahitaji kuingia';

  @override
  String get loginRequiredMessage =>
      'Lazima uingie kwenye akaunti ili uombe kazi hii.';

  @override
  String get loginLabel => 'Ingia';

  @override
  String get browseJobsTitle => 'Angalia kazi';

  @override
  String get jobAlertsTooltip => 'Arifa za kazi';

  @override
  String get searchJobsHint => 'Tafuta kazi...';

  @override
  String get alertMeToJobs => 'Nijulishe kazi kama hizi';

  @override
  String get clear => 'Futa';

  @override
  String get apply => 'Tumia';

  @override
  String get clearAll => 'Futa zote';

  @override
  String get viewSaved => 'Tazama zilizohifadhiwa';

  @override
  String get undo => 'Tendua';

  @override
  String get couldntLoadJobs => 'Imeshindwa kupakia kazi';

  @override
  String get checkConnection => 'Angalia mtandao wako kisha ujaribu tena.';

  @override
  String get noJobsFound => 'Hakuna kazi zilizopatikana';

  @override
  String get jobDetailsUnavailable => 'Maelezo ya kazi hayapatikani';

  @override
  String get filterByLocation => 'Chuja kwa eneo';

  @override
  String get enterLocation => 'Weka eneo';

  @override
  String get filterByJobType => 'Chuja kwa aina ya kazi';

  @override
  String get filterBySalary => 'Chuja kwa mshahara';

  @override
  String get minimumSalary => 'Mshahara wa chini';

  @override
  String get maximumSalary => 'Mshahara wa juu';

  @override
  String get enterMinimumSalary => 'Weka mshahara wa chini';

  @override
  String get enterMaximumSalary => 'Weka mshahara wa juu';

  @override
  String get closesToday => 'Inafungwa leo';

  @override
  String get closesTomorrow => 'Inafungwa kesho';

  @override
  String profileCompleteNudge(int percent) {
    return 'Wasifu umekamilika $percent% — gusa kukamilisha';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Siku $count zimebaki',
      one: 'Siku 1 imebaki',
    );
    return '$_temp0';
  }

  @override
  String autoApplySent(int count) {
    return 'Imekutumia maombi $count hadi sasa';
  }

  @override
  String unfinishedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Una maombi $count ambayo hujayakamilisha.',
      one: 'Una ombi 1 ambalo hujalikamilisha.',
    );
    return '$_temp0';
  }

  @override
  String stepsDone(int done, int total) {
    return '$done kati ya $total yamekamilika';
  }

  @override
  String closesInDays(int count) {
    return 'Inafungwa baada ya siku $count';
  }

  @override
  String closesOnDay(String day) {
    return 'Inafungwa $day';
  }

  @override
  String jobAddedToSaved(String title) {
    return '$title imehifadhiwa';
  }

  @override
  String jobRemovedFromSaved(String title) {
    return '$title imeondolewa kwenye zilizohifadhiwa';
  }

  @override
  String filterSearch(String value) {
    return 'Tafuta: $value';
  }

  @override
  String filterLocation(String value) {
    return 'Eneo: $value';
  }

  @override
  String filterType(String value) {
    return 'Aina: $value';
  }

  @override
  String filterCategory(String value) {
    return 'Kundi: $value';
  }

  @override
  String filterIndustry(String value) {
    return 'Sekta: $value';
  }

  @override
  String filterSalary(String value) {
    return 'Mshahara: $value';
  }

  @override
  String errorSavingJob(String message) {
    return 'Imeshindwa kuhifadhi kazi hii: $message';
  }

  @override
  String errorUnsavingJob(String message) {
    return 'Imeshindwa kuondoa kazi hii kwenye zilizohifadhiwa: $message';
  }

  @override
  String salaryMin(String value) {
    return 'Chini: $value';
  }

  @override
  String salaryMax(String value) {
    return 'Juu: $value';
  }

  @override
  String get close => 'Funga';
}
