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

  @override
  String get applyForJob => 'Omba kazi';

  @override
  String get jobPastDeadline =>
      'Kazi hii imepita tarehe ya mwisho na haipokei maombi tena.';

  @override
  String get jobNotActive => 'Kazi hii haipo tena na haipokei maombi.';

  @override
  String get screeningQuestions => 'Maswali ya awali';

  @override
  String get coverLetterRequired => 'Barua ya maombi (inahitajika)';

  @override
  String get refineWithAi => 'Boresha kwa AI';

  @override
  String get writeItForMe => 'Niandikie';

  @override
  String get certificatesOptional => 'Vyeti (si lazima)';

  @override
  String get certificatesHint =>
      'Chagua vyeti unavyotaka kuambatanisha na ombi lako:';

  @override
  String get submittingEllipsis => 'Inatuma ombi...';

  @override
  String get applicationSentTitle => 'Ombi limetumwa!';

  @override
  String get browseMoreJobs => 'Angalia kazi zaidi';

  @override
  String get navigatingToStatus => 'Inafungua hali ya ombi...';

  @override
  String get viewApplicationStatus => 'Tazama hali ya ombi';

  @override
  String get alreadyAppliedTitle => 'Umeshaomba kazi hii';

  @override
  String get jobNotAvailable => 'Kazi haipatikani';

  @override
  String get enterNumber => 'Weka namba';

  @override
  String get enterAnswer => 'Andika jibu lako hapa...';

  @override
  String get noOptions => 'Hakuna chaguo';

  @override
  String get pickDate => 'Chagua tarehe';

  @override
  String get fileUploadSoon => 'Kupakia faili kutapatikana hivi karibuni';

  @override
  String get uploadFile => 'Pakia faili';

  @override
  String get analyzeMyApplication => 'Chambua ombi langu';

  @override
  String get submitApplication => 'Tuma ombi';

  @override
  String get pleaseWriteCoverLetter =>
      'Tafadhali andika barua ya maombi, au bonyeza \"Niandikie\".';

  @override
  String get yourCv => 'CV yako';

  @override
  String get applyWithWhichCv => 'Omba kwa CV ipi?';

  @override
  String get profileSwitched =>
      'Wasifu umebadilishwa. Bonyeza \"Omba sasa\" kuendelea nao.';

  @override
  String get refineInstruction =>
      'Mwambie AI jinsi unavyotaka kuboresha barua yako:';

  @override
  String get refineHint =>
      'mfano: Iwe rasmi zaidi, sisitiza ujuzi wangu wa uongozi, n.k.';

  @override
  String get refine => 'Boresha';

  @override
  String get coverLetterGenerated => 'Barua ya maombi imeandikwa!';

  @override
  String get coverLetterPlaceholder => 'Andika barua yako ya maombi hapa...';

  @override
  String get cvYouWillSend => 'CV utakayotuma';

  @override
  String get preview => 'Hakiki';

  @override
  String get change => 'Badilisha';

  @override
  String get applicationAnalysis => 'Uchambuzi wa ombi';

  @override
  String get noAnalysisTitle => 'Bado hakuna uchambuzi wa kazi hii';

  @override
  String get noAnalysisMessage =>
      'Nenda kwenye fomu ya kuomba, andika barua ya maombi na majibu ya maswali, kisha bonyeza \"Chambua ombi langu\" upate maoni ya AI.';

  @override
  String get backToJob => 'Rudi kwenye kazi';

  @override
  String get analysisNotOn => 'Huduma haijawashwa';

  @override
  String get analysisFailed => 'Uchambuzi umeshindwa';

  @override
  String get analysisNotSwitchedOn =>
      'Uchambuzi wa ombi haujawashwa kwenye akaunti yako.';

  @override
  String get viewPlans => 'Angalia mipango';

  @override
  String get strengths => 'Nguvu zako';

  @override
  String get toImprove => 'Cha kuboresha';

  @override
  String get matchedKeywords => 'Maneno muhimu yaliyopatikana';

  @override
  String get missingKeywords => 'Maneno muhimu yasiyopatikana';

  @override
  String get onlyAddSkills => 'Ongeza ujuzi ulio nao kweli tu.';

  @override
  String get addSkillsIHave => 'Ongeza ujuzi nilio nao';

  @override
  String get improveMyApplication => 'Boresha ombi langu';

  @override
  String get analyzing => 'Inachambua ombi lako...';

  @override
  String get analyzingDetail =>
      'AI yetu inalinganisha wasifu na ombi lako na mahitaji ya kazi.';

  @override
  String get likelihoodHigh => 'Kubwa';

  @override
  String get likelihoodMedium => 'Wastani';

  @override
  String get likelihoodLow => 'Ndogo';

  @override
  String applicationSentMessage(String job) {
    return 'Ombi lako la $job limetumwa.';
  }

  @override
  String alreadyAppliedMessage(String job) {
    return 'Tayari umetuma ombi la $job.';
  }

  @override
  String applicationIdLabel(String id) {
    return 'Namba ya ombi: $id';
  }

  @override
  String appliedOnLabel(String date) {
    return 'Uliomba tarehe: $date';
  }

  @override
  String selectedDate(String date) {
    return 'Tarehe uliyochagua: $date';
  }

  @override
  String selectedFile(String name) {
    return 'Faili uliyochagua: $name';
  }

  @override
  String pleaseSelectOption(int n) {
    return 'Tafadhali chagua jibu la swali $n';
  }

  @override
  String pleaseAnswerQuestion(int n) {
    return 'Tafadhali jibu swali $n';
  }

  @override
  String answerMinimum(int n, String min) {
    return 'Jibu la swali $n lazima liwe angalau $min';
  }

  @override
  String pleaseEnterValidNumber(int n) {
    return 'Tafadhali weka namba sahihi kwa swali $n';
  }

  @override
  String coverLetterFailed(String message) {
    return 'Imeshindwa kuandika barua ya maombi: $message';
  }

  @override
  String errorWithMessage(String message) {
    return 'Hitilafu: $message';
  }

  @override
  String shortlistChance(String value) {
    return 'Nafasi ya kuchaguliwa: $value';
  }

  @override
  String get theJob => 'kazi hiyo';

  @override
  String get thisJob => 'kazi hii';

  @override
  String get preferences => 'Mapendeleo';

  @override
  String get aaPreferencesLocked =>
      'Utaweza kuweka haya Auto-Apply ikiwashwa kwenye akaunti yako.';

  @override
  String get recentlyApplied => 'Zilizoombwa hivi karibuni';

  @override
  String get aaNothingYet =>
      'Bado hakuna. Tutaorodhesha hapa kila kazi tunayokuombea.';

  @override
  String get aaTurnOnHint =>
      'Washa kuomba kiotomatiki na kazi tunazokuombea zitaonekana hapa.';

  @override
  String get notSwitchedOn => 'Huduma hii haijawashwa kwenye akaunti yako.';

  @override
  String get aaOffDescription =>
      'Imezimwa. Iwashe nasi tutakuombea kazi zinazokufaa.';

  @override
  String get last7Days => 'Siku 7 zilizopita';

  @override
  String get total => 'Jumla';

  @override
  String get matchStyle => 'Kiwango cha kulingana';

  @override
  String get matchStyleQuestion =>
      'Kazi ilingane kiasi gani na wasifu wako kabla hatujaomba?';

  @override
  String get jobPreferences => 'Mapendeleo ya kazi';

  @override
  String get jobTitles => 'Majina ya kazi';

  @override
  String get leaveEmptyAll => 'Acha wazi ili kuomba zote.';

  @override
  String get locations => 'Maeneo';

  @override
  String get locationExample => 'mfano: Dar es Salaam';

  @override
  String get leaveEmptyLocations => 'Acha wazi ili kuomba maeneo yote.';

  @override
  String get industries => 'Sekta';

  @override
  String get leaveEmptyIndustries => 'Acha wazi ili kuomba sekta zote.';

  @override
  String get remoteJobsOnly => 'Kazi za mtandaoni pekee';

  @override
  String get filters => 'Vichujio';

  @override
  String get filtersSubtitle => 'Kampuni na maneno ya kujumuisha au kuruka';

  @override
  String get excludedCompanies => 'Kampuni zilizoondolewa';

  @override
  String get companyExample => 'mfano: Acme Corp';

  @override
  String get weSkipCompanies => 'Tunaruka kazi za kampuni hizi.';

  @override
  String get keywordsInclude => 'Maneno ya kujumuisha';

  @override
  String get onlyApplyContaining =>
      'Omba kazi ambazo maelezo yake yana maneno haya tu.';

  @override
  String get keywordsExclude => 'Maneno ya kuondoa';

  @override
  String get skipContaining =>
      'Ruka kazi ambazo maelezo yake yana maneno haya.';

  @override
  String get maxPerDay => 'Idadi ya juu kwa siku';

  @override
  String get tailorCv => 'Rekebisha CV yangu kwa kila kazi';

  @override
  String get tailorCvHint =>
      'AI hurekebisha maneno ya CV yako kulingana na kila kazi kabla ya kuomba.';

  @override
  String get coverLetterInstructions => 'Maelekezo ya barua ya maombi';

  @override
  String get coverLetterInstructionsHint =>
      'Mtindo, sauti, au mambo ya kusisitiza';

  @override
  String get sendFollowUp => 'Tuma ukumbusho';

  @override
  String get followUpAfter => 'Kumbusha baada ya';

  @override
  String get save => 'Hifadhi';

  @override
  String get add => 'Ongeza';

  @override
  String get activateAutoApply => 'Washa kuomba kiotomatiki';

  @override
  String get activateIntro =>
      'Maswali mawili mafupi tu. Unaweza kubadilisha haya wakati wowote.';

  @override
  String get whatRoles => 'Unatafuta kazi za aina gani?';

  @override
  String get weWillPrioritise =>
      'Tutapa kipaumbele kazi zenye majina kama haya. Acha wazi ili kuomba zote.';

  @override
  String get activate => 'Washa';

  @override
  String get matchBefore => 'Kazi zilingane kiasi gani kabla hatujaomba?';

  @override
  String get aaSent => 'Imetumwa';

  @override
  String get aaUnderReview => 'Inakaguliwa';

  @override
  String get aaInterview => 'Usaili';

  @override
  String get matchPrecise => 'Sahihi';

  @override
  String get matchPreciseDescription =>
      'Zinazolingana karibu kabisa tu. Maombi machache yaliyolengwa sana.';

  @override
  String get matchBalanced => 'Wastani';

  @override
  String get matchBalancedDescription =>
      'Zinazolingana vizuri katika fani yako — mchanganyiko mzuri wa ubora na wingi.';

  @override
  String get matchBroad => 'Pana';

  @override
  String get matchBroadDescription =>
      'Pamoja na kazi zinazohusiana kwa karibu. Maombi mengi zaidi.';

  @override
  String get newAlertTooltip => 'Arifa mpya';

  @override
  String get newAlert => 'Arifa mpya';

  @override
  String get noAlertsTitle => 'Bado hakuna arifa za kazi';

  @override
  String get noAlertsMessage =>
      'Tengeneza arifa nasi tutakujulisha kazi zinazokufaa zikitangazwa.';

  @override
  String get createAlert => 'Tengeneza arifa';

  @override
  String get remote => 'Mtandaoni';

  @override
  String get edit => 'Hariri';

  @override
  String get delete => 'Futa';

  @override
  String get deleteAlert => 'Futa arifa';

  @override
  String get editJobAlert => 'Hariri arifa ya kazi';

  @override
  String get createJobAlert => 'Tengeneza arifa ya kazi';

  @override
  String get alertName => 'Jina la arifa *';

  @override
  String get alertNameHint => 'mfano: Kazi za IT jijini Dar';

  @override
  String get nameRequired => 'Jina linahitajika';

  @override
  String get keywords => 'Maneno muhimu';

  @override
  String get keywordsHint => 'Tenganisha maneno kwa koma';

  @override
  String get locationLabel => 'Eneo';

  @override
  String get remoteOnly => 'Mtandaoni pekee';

  @override
  String get updateAlert => 'Sasisha arifa';

  @override
  String get couldntLoadSettings => 'Hatukuweza kupakia mipangilio yako.';

  @override
  String get saved => 'Imehifadhiwa';

  @override
  String get couldntSaveThat => 'Imeshindwa kuhifadhi. Tafadhali jaribu tena.';

  @override
  String get nsIntro =>
      'Chagua arifa zipi zitumwe kwenye simu yako. Zote bado zitaonekana kwenye orodha ya arifa.';

  @override
  String get nsJobAlertsSub => 'Kazi mpya zinazolingana na wasifu wako';

  @override
  String get applicationUpdates => 'Taarifa za maombi';

  @override
  String get nsApplicationUpdatesSub => 'Mabadiliko kwenye maombi yako ya kazi';

  @override
  String get messages => 'Ujumbe';

  @override
  String get nsMessagesSub => 'Ujumbe mpya kutoka kwa waajiri';

  @override
  String get passwordUpdated => 'Nenosiri limebadilishwa';

  @override
  String get updateYourPassword => 'Badilisha nenosiri lako';

  @override
  String get currentPassword => 'Nenosiri la sasa';

  @override
  String get enterCurrentPassword => 'Tafadhali weka nenosiri lako la sasa';

  @override
  String get newPassword => 'Nenosiri jipya';

  @override
  String get enterNewPassword => 'Tafadhali weka nenosiri jipya';

  @override
  String get passwordMin8 => 'Nenosiri lazima liwe na angalau herufi 8';

  @override
  String get confirmNewPassword => 'Thibitisha nenosiri jipya';

  @override
  String get confirmYourPassword => 'Tafadhali thibitisha nenosiri lako jipya';

  @override
  String get passwordsDontMatch => 'Manenosiri hayalingani';

  @override
  String get updatePassword => 'Badilisha nenosiri';

  @override
  String get noFurtherDetails => 'Hakuna maelezo zaidi.';

  @override
  String get markAllRead => 'Weka zote kama zimesomwa';

  @override
  String get couldntLoadNotifications => 'Imeshindwa kupakia arifa';

  @override
  String get allCaughtUp => 'Umeshapata taarifa zote';

  @override
  String get allCaughtUpMessage =>
      'Taarifa kuhusu maombi yako, usaili na arifa za kazi zitaonekana hapa.';

  @override
  String get savedJobs => 'Kazi zilizohifadhiwa';

  @override
  String get salaryNotSpecified => 'Mshahara haujatajwa';

  @override
  String get viewDetails => 'Tazama maelezo';

  @override
  String get noSavedTitle => 'Bado hakuna kazi zilizohifadhiwa';

  @override
  String get noSavedMessage =>
      'Gusa alama ya hifadhi kwenye kazi yoyote ili iwe hapa kwa baadaye.';

  @override
  String get discardChangesTitle => 'Acha mabadiliko?';

  @override
  String get discardChangesMessage =>
      'Una mabadiliko ambayo hayajahifadhiwa. Ukiondoka sasa, yatapotea.';

  @override
  String get keepEditing => 'Endelea kuhariri';

  @override
  String get discard => 'Acha';

  @override
  String aaOnDescription(int count) {
    return 'Imewashwa. Tunaomba kazi zinazolingana na mapendeleo yako, hadi $count kwa siku.';
  }

  @override
  String deleteAlertConfirm(String name) {
    return 'Futa \"$name\"?';
  }

  @override
  String get sectionPersonalInfo => 'Taarifa binafsi';

  @override
  String get sectionCareerObjective => 'Lengo la kazi';

  @override
  String get sectionExperience => 'Uzoefu';

  @override
  String get sectionEducation => 'Elimu';

  @override
  String get sectionSkills => 'Ujuzi';

  @override
  String get sectionLanguages => 'Lugha';

  @override
  String get sectionCertifications => 'Vyeti na tuzo';

  @override
  String get sectionReferees => 'Wadhamini';

  @override
  String get sections => 'Sehemu';

  @override
  String get profileBuilder => 'Kujenga wasifu';

  @override
  String get previous => 'Nyuma';

  @override
  String get next => 'Mbele';

  @override
  String get required => 'Inahitajika';

  @override
  String get country => 'Nchi';

  @override
  String get present => 'Hadi sasa';

  @override
  String get current => 'Sasa';

  @override
  String get personalSaved => 'Taarifa binafsi zimehifadhiwa!';

  @override
  String get personalSub => 'Mawasiliano na utambulisho wako wa msingi';

  @override
  String get firstNameLabel => 'Jina la kwanza *';

  @override
  String get lastNameLabel => 'Jina la mwisho *';

  @override
  String get headline => 'Cheo cha kitaaluma';

  @override
  String get headlineHint => 'mfano: Mhandisi Mwandamizi wa Programu';

  @override
  String get phoneNumber => 'Namba ya simu';

  @override
  String get whereBased => 'Unaishi wapi?';

  @override
  String get address => 'Anwani';

  @override
  String get personalDetails => 'Taarifa za ziada';

  @override
  String get optionalDemographic => 'Taarifa za hiari kukuhusu';

  @override
  String get gender => 'Jinsia';

  @override
  String get male => 'Mwanaume';

  @override
  String get female => 'Mwanamke';

  @override
  String get dateOfBirth => 'Tarehe ya kuzaliwa';

  @override
  String get professionalSuggestions => 'Mapendekezo ya kitaaluma';

  @override
  String get tapOptionYouLike =>
      'Gusa chaguo unalopenda. Unaweza kulihariri baadaye.';

  @override
  String get personaliseThis => 'Libinafsishe';

  @override
  String get useThis => 'Tumia hili';

  @override
  String get refineSuggestion => 'Boresha pendekezo';

  @override
  String get provideDetails =>
      'Toa maelezo machache zaidi ili kubinafsisha lengo hili:';

  @override
  String get complete => 'Kamilisha';

  @override
  String get careerSaved => 'Lengo la kazi limehifadhiwa!';

  @override
  String get careerObjectiveSub =>
      'Muhtasari mfupi wa malengo yako ya kitaaluma';

  @override
  String get careerHint =>
      'Andika muhtasari wenye mvuto unaoonyesha ujuzi, uzoefu na malengo yako ya kazi.';

  @override
  String get getSuggestions => 'Pata mapendekezo';

  @override
  String get careerPlaceholder =>
      'Andika lengo lako la kazi au muhtasari wako hapa...';

  @override
  String get aiExperienceSuggestions => 'Mapendekezo ya AI ya uzoefu';

  @override
  String get chooseRefinedRole =>
      'Chagua maelezo yaliyoboreshwa ya nafasi yako.';

  @override
  String get addWorkExperience => 'Ongeza uzoefu wa kazi';

  @override
  String get editWorkExperience => 'Hariri uzoefu wa kazi';

  @override
  String get jobTitleLabel => 'Cheo cha kazi *';

  @override
  String get companyLabel => 'Kampuni *';

  @override
  String get startDateLabel => 'Tarehe ya kuanza *';

  @override
  String get endDateLabel => 'Tarehe ya kuisha *';

  @override
  String get currentlyWorkHere => 'Ninafanya kazi hapa sasa';

  @override
  String get description => 'Maelezo';

  @override
  String get saveExperience => 'Hifadhi uzoefu';

  @override
  String get deleteExperience => 'Futa uzoefu';

  @override
  String get experienceAdded => 'Uzoefu umeongezwa!';

  @override
  String get experienceUpdated => 'Uzoefu umesasishwa!';

  @override
  String get experienceRemoved => 'Uzoefu umeondolewa!';

  @override
  String get workExperience => 'Uzoefu wa kazi';

  @override
  String get workExperienceSub => 'Ongeza historia yako ya kazi';

  @override
  String get noExperienceTitle => 'Bado hujaongeza uzoefu wa kazi';

  @override
  String get noExperienceHint =>
      'Gusa kitufe hapa chini kuongeza uzoefu wako wa kwanza';

  @override
  String get addExperience => 'Ongeza uzoefu';

  @override
  String get aiEducationSuggestions => 'Mapendekezo ya AI ya elimu';

  @override
  String get chooseRefinedEducation =>
      'Chagua maelezo yaliyoboreshwa ya elimu yako.';

  @override
  String get addEducation => 'Ongeza elimu';

  @override
  String get editEducation => 'Hariri elimu';

  @override
  String get institutionLabel => 'Taasisi / Shule *';

  @override
  String get degreeLabel => 'Shahada / Sifa *';

  @override
  String get fieldOfStudy => 'Fani ya masomo';

  @override
  String get educationLevel => 'Kiwango cha elimu';

  @override
  String get startYearLabel => 'Mwaka wa kuanza *';

  @override
  String get endYearLabel => 'Mwaka wa kuhitimu *';

  @override
  String get enterValidYear => 'Weka mwaka sahihi';

  @override
  String get currentlyStudying => 'Ninasoma hapa sasa';

  @override
  String get mustBeAfterStart => 'Lazima uwe baada ya mwaka wa kuanza';

  @override
  String get saveEducation => 'Hifadhi elimu';

  @override
  String get deleteEducation => 'Futa elimu';

  @override
  String get educationAdded => 'Elimu imeongezwa!';

  @override
  String get educationUpdated => 'Elimu imesasishwa!';

  @override
  String get educationRemoved => 'Elimu imeondolewa!';

  @override
  String get educationSub => 'Sifa zako za kitaaluma na mafunzo';

  @override
  String get noEducationTitle => 'Bado hujaongeza elimu';

  @override
  String get noEducationHint => 'Gusa kitufe hapa chini kuongeza sifa zako';

  @override
  String get addSkill => 'Ongeza ujuzi';

  @override
  String get editSkill => 'Hariri ujuzi';

  @override
  String get skillNameLabel => 'Jina la ujuzi *';

  @override
  String get skillNameHint => 'mfano: Flutter, Python, Usimamizi wa Miradi';

  @override
  String get proficiencyLevel => 'Kiwango cha ujuzi';

  @override
  String get saveSkill => 'Hifadhi ujuzi';

  @override
  String get removeSkill => 'Ondoa ujuzi';

  @override
  String get deleteSkill => 'Futa ujuzi';

  @override
  String get skillAdded => 'Ujuzi umeongezwa!';

  @override
  String get skillUpdated => 'Ujuzi umesasishwa!';

  @override
  String get skillRemoved => 'Ujuzi umeondolewa!';

  @override
  String get skillsSub => 'Onyesha ujuzi wako muhimu wa kitaaluma';

  @override
  String get noSkillsTitle => 'Bado hujaongeza ujuzi';

  @override
  String get skillsTapHint => 'Gusa ujuzi ili kuubadilisha au kuuondoa';

  @override
  String get addLanguage => 'Ongeza lugha';

  @override
  String get editLanguage => 'Hariri lugha';

  @override
  String get languageNameLabel => 'Lugha *';

  @override
  String get overallLevel => 'Kiwango cha jumla';

  @override
  String get proficiencyBreakdown => 'Kiwango kwa kila ujuzi';

  @override
  String get listening => 'Kusikiliza';

  @override
  String get speaking => 'Kuzungumza';

  @override
  String get reading => 'Kusoma';

  @override
  String get writing => 'Kuandika';

  @override
  String get saveLanguage => 'Hifadhi lugha';

  @override
  String get deleteLanguage => 'Futa lugha';

  @override
  String get languageAdded => 'Lugha imeongezwa!';

  @override
  String get languageUpdated => 'Lugha imesasishwa!';

  @override
  String get languageRemoved => 'Lugha imeondolewa!';

  @override
  String get languagesSub => 'Lugha unazozungumza na kiwango chako';

  @override
  String get noLanguagesTitle => 'Bado hujaongeza lugha';

  @override
  String get addCertificationAward => 'Ongeza cheti / tuzo';

  @override
  String get editCertificationAward => 'Hariri cheti / tuzo';

  @override
  String get awardNameLabel => 'Jina la tuzo / cheti *';

  @override
  String get issuerLabel => 'Taasisi iliyotoa *';

  @override
  String get dateIssued => 'Tarehe ya kutolewa';

  @override
  String get industry => 'Sekta';

  @override
  String get currentAttachment => 'Kiambatisho cha sasa';

  @override
  String get chooseFile => 'Chagua faili';

  @override
  String get changeFile => 'Badilisha faili';

  @override
  String get deleteAward => 'Futa tuzo';

  @override
  String get certificationAdded => 'Cheti kimeongezwa!';

  @override
  String get certificationUpdated => 'Cheti kimesasishwa!';

  @override
  String get certificationRemoved => 'Cheti kimeondolewa!';

  @override
  String get certificationsSub => 'Vyeti vya kitaaluma, tuzo na mafanikio';

  @override
  String get noCertificationsTitle => 'Bado hujaongeza vyeti';

  @override
  String get noCertificationsHint => 'Ongeza vyeti na tuzo zako za kitaaluma';

  @override
  String get addCertification => 'Ongeza cheti';

  @override
  String get addReferee => 'Ongeza mdhamini';

  @override
  String get editReferee => 'Hariri mdhamini';

  @override
  String get fullNameLabel => 'Jina kamili *';

  @override
  String get positionLabel => 'Nafasi / Cheo *';

  @override
  String get refCompanyLabel => 'Kampuni / Taasisi *';

  @override
  String get email => 'Barua pepe';

  @override
  String get phone => 'Simu';

  @override
  String get relationship => 'Uhusiano';

  @override
  String get relationshipHint => 'mfano: Meneja wa zamani, Mfanyakazi mwenzako';

  @override
  String get saveReferee => 'Hifadhi mdhamini';

  @override
  String get deleteReferee => 'Futa mdhamini';

  @override
  String get refereeAdded => 'Mdhamini ameongezwa!';

  @override
  String get refereeUpdated => 'Mdhamini amesasishwa!';

  @override
  String get refereeRemoved => 'Mdhamini ameondolewa!';

  @override
  String get refereesSub => 'Watu wa kitaaluma wanaoweza kukuthibitisha';

  @override
  String get noRefereesTitle => 'Bado hujaongeza wadhamini';

  @override
  String get noRefereesHint =>
      'Ongeza watu wa kitaaluma wanaoweza kuthibitisha kazi yako';

  @override
  String get doneViewProfile => 'Nimemaliza – Tazama wasifu';

  @override
  String get refresh => 'Onyesha upya';

  @override
  String get errorLoadingResume => 'Imeshindwa kupakia CV';

  @override
  String get download => 'Pakua';

  @override
  String get changeTheme => 'Badilisha muundo';

  @override
  String get chooseCvTheme => 'Chagua muundo wa CV';

  @override
  String get noInternetCheck =>
      'Huna mtandao. Angalia mipangilio ya mtandao kisha ujaribu tena.';

  @override
  String get authTokenMissing =>
      'Kumbukumbu ya kuingia haijapatikana. Tafadhali ingia tena.';

  @override
  String get resumeNetworkError =>
      'Hitilafu ya mtandao: imeshindwa kuunganisha na seva. Angalia mtandao wako.';

  @override
  String get resumeTimeout => 'Muda umeisha. Seva inachelewa kujibu.';

  @override
  String get sessionExpired => 'Kikao chako kimeisha. Tafadhali ingia tena.';

  @override
  String get accessDenied => 'Hairuhusiwi: huna ruhusa ya kuona CV hii.';

  @override
  String get resumeNotFound => 'CV haijapatikana.';

  @override
  String get serverError =>
      'Hitilafu ya seva: kuna tatizo upande wetu. Tafadhali jaribu tena baadaye.';

  @override
  String get checkingResumeStatus => 'Inakagua hali ya CV...';

  @override
  String get couldNotCheckStatus =>
      'Imeshindwa kukagua hali ya CV. Tafadhali jaribu tena.';

  @override
  String get preparingPdf => 'Inaandaa PDF ya CV yako...';

  @override
  String get pdfTakingLong =>
      'Maandalizi ya CV yanachukua muda mrefu kuliko ilivyotarajiwa. Tafadhali jaribu tena baadaye kidogo.';

  @override
  String get downloadStarted => 'Upakuaji wa CV umeanza';

  @override
  String get couldNotStartDownload =>
      'Imeshindwa kuanza kupakua. Tafadhali jaribu tena baadaye.';

  @override
  String stepOf(int current, int total) {
    return 'Hatua $current kati ya $total';
  }

  @override
  String fetchSuggestionsFailed(String error) {
    return 'Imeshindwa kupata mapendekezo: $error';
  }

  @override
  String completeTemplateFailed(String error) {
    return 'Imeshindwa kukamilisha kiolezo: $error';
  }

  @override
  String aiFetchFailed(String error) {
    return 'Imeshindwa kupata mapendekezo ya AI: $error';
  }

  @override
  String ratingOutOf(int rating) {
    return 'Kiwango: $rating / 5';
  }

  @override
  String themesCount(int count) {
    return 'Miundo $count';
  }

  @override
  String get descriptionOptional => 'Maelezo (si lazima)';

  @override
  String get attachmentOptional => 'Kiambatisho (si lazima)';

  @override
  String get certificationsAndAwards => 'Vyeti na tuzo';

  @override
  String get saving => 'Inahifadhi...';

  @override
  String get saveAndContinue => 'Hifadhi na uendelee';

  @override
  String get aiSuggestions => 'Mapendekezo ya AI';

  @override
  String get achievementsDescription => 'Mafanikio / Maelezo';

  @override
  String get languageNameHint => 'mfano: Kiingereza, Kifaransa, Kiswahili';

  @override
  String removeNamed(String name) {
    return 'Ondoa \"$name\"?';
  }

  @override
  String optionNumber(int n) {
    return 'Chaguo $n';
  }

  @override
  String removeEducationConfirm(String degree, String institution) {
    return 'Ondoa \"$degree\" kutoka $institution?';
  }

  @override
  String removeExperienceConfirm(String title, String company) {
    return 'Ondoa \"$title\" katika $company?';
  }

  @override
  String get loginButton => 'Ingia';

  @override
  String get registerButton => 'Jisajili';

  @override
  String get password => 'Nenosiri';

  @override
  String get enterEmail => 'Weka barua pepe yako';

  @override
  String get pleaseEnterEmail => 'Tafadhali weka barua pepe yako';

  @override
  String get pleaseEnterValidEmail => 'Tafadhali weka barua pepe sahihi';

  @override
  String get enterPassword => 'Weka nenosiri lako';

  @override
  String get pleaseEnterPassword => 'Tafadhali weka nenosiri lako';

  @override
  String get rememberMe => 'Nikumbuke';

  @override
  String get forgotPasswordQ => 'Umesahau nenosiri?';

  @override
  String get dontHaveAccount => 'Huna akaunti?';

  @override
  String get welcomeBack => 'Karibu tena';

  @override
  String get signInSubtitle => 'Ingia ili utafute na uombe kazi';

  @override
  String get continueWithGoogle => 'Endelea na Google';

  @override
  String get continueWithApple => 'Endelea na Apple';

  @override
  String get forgotPassword => 'Umesahau nenosiri';

  @override
  String get forgotInstructions =>
      'Weka barua pepe yako ili upokee maelekezo ya kubadilisha nenosiri';

  @override
  String get resetPassword => 'Badilisha nenosiri';

  @override
  String get rememberPasswordQ => 'Unakumbuka nenosiri lako?';

  @override
  String get couldNotOpenLink => 'Imeshindwa kufungua kiungo';

  @override
  String get createYourAccount => 'Fungua akaunti yako';

  @override
  String get registerSub =>
      'Tafuta na uombe kazi kwa haraka. Inachukua takriban dakika moja.';

  @override
  String get fullName => 'Jina kamili';

  @override
  String get pleaseEnterName => 'Tafadhali weka jina lako';

  @override
  String get alreadyHaveAccount => 'Tayari una akaunti?';

  @override
  String get signIn => 'Ingia';

  @override
  String get tooWeak => 'Dhaifu sana';

  @override
  String get okay => 'Sawa';

  @override
  String get good => 'Nzuri';

  @override
  String get strong => 'Imara';

  @override
  String get almostThere => 'Karibu kumaliza';

  @override
  String get addPhoneChoosePassword =>
      'Weka namba yako ya simu na uchague nenosiri.';

  @override
  String get employersUseThis => 'Waajiri hutumia hii kukufikia.';

  @override
  String get pleaseEnterPhone => 'Tafadhali weka namba yako ya simu';

  @override
  String get numberTooShort => 'Namba hiyo inaonekana fupi sana';

  @override
  String get pleaseChoosePassword => 'Tafadhali chagua nenosiri';

  @override
  String get useAtLeast8 => 'Tumia angalau herufi 8';

  @override
  String get createAccount => 'Fungua akaunti';

  @override
  String get termsPrefix => 'Kwa kufungua akaunti unakubali ';

  @override
  String get termsWord => 'Masharti';

  @override
  String get termsAnd => ' na ';

  @override
  String get privacyPolicy => 'Sera ya Faragha';

  @override
  String get welcomeToAjiriwa => 'Karibu Ajiriwa';

  @override
  String get cvChoiceIntro =>
      'Waajiri wanakupata kupitia CV yako. Chagua njia ya kuiongeza.';

  @override
  String get uploadMyCv => 'Pakia CV yangu';

  @override
  String get uploadDescription =>
      'Tunaisoma na kujaza wasifu wako. Unaweza kukagua kila kitu baadaye.';

  @override
  String get fastestBadge => 'Haraka zaidi · takriban dakika 1';

  @override
  String get fillMyself => 'Nitajaza mwenyewe';

  @override
  String get fillDescription =>
      'Jibu maswali machache rahisi, sehemu moja kwa wakati.';

  @override
  String get about5Minutes => 'Takriban dakika 5';

  @override
  String get cvPrivate =>
      'CV yako ni siri hadi utakapoomba. Unaweza kubadilisha chochote baadaye.';

  @override
  String get allSet => 'Umekamilisha';

  @override
  String get cvReadSuccess =>
      'Tumesoma CV yako na kujaza wasifu wako. Angalia haraka, kisha anza kutafuta kazi.';

  @override
  String get addMoreDetails =>
      'Ongeza maelezo zaidi kwenye wasifu wako ili waajiri wakupate kwa urahisi.';

  @override
  String get reviewEditProfile => 'Kagua na hariri wasifu';

  @override
  String get uploadYourCv => 'Pakia CV yako';

  @override
  String get readItFills =>
      'Tutaisoma na kujaza wasifu wako. Inachukua muda mfupi tu.';

  @override
  String get supportedFormats =>
      'Miundo inayokubalika: PDF, DOC, DOCX (hadi MB 10)';

  @override
  String get readingCv => 'Inasoma CV yako…';

  @override
  String get tapToChooseCv => 'Gusa kuchagua CV yako';

  @override
  String get leavePayment => 'Kuondoka kwenye malipo?';

  @override
  String get alreadyPaidNote =>
      'Kama umeshalipa, malipo yatawekwa kwenye akaunti yako.';

  @override
  String get stay => 'Baki';

  @override
  String get leave => 'Ondoka';

  @override
  String get securePayment => 'Malipo salama';

  @override
  String get paymentStarting => 'Inaanza malipo yako…';

  @override
  String get paymentFailedTryAgain =>
      'Malipo hayakukamilika. Tafadhali jaribu tena.';

  @override
  String get payingFromBalance => 'Inalipa kutoka salio lako…';

  @override
  String get balanceNotConfirmed =>
      'Malipo kutoka salio lako hayakuthibitishwa.';

  @override
  String get openingSecurePage => 'Inafungua ukurasa salama wa malipo…';

  @override
  String get paymentPageCouldNotOpen =>
      'Ukurasa wa malipo haukuweza kufunguliwa.';

  @override
  String get enterMpesaNumber =>
      'Weka namba yako ya simu ya M-Pesa, mfano 0712 345 678.';

  @override
  String get checkPhonePin => 'Angalia simu yako na uweke PIN yako ya M-Pesa…';

  @override
  String get paymentNotConfirmed => 'Malipo hayakuthibitishwa.';

  @override
  String get checkingPayment => 'Inakagua malipo yako…';

  @override
  String get getPaymentPrompt => 'Pata ombi la malipo kwenye simu yako';

  @override
  String get cardOrMobileMoney => 'Kadi au huduma nyingine ya pesa mtandaoni';

  @override
  String get cardSubtitle =>
      'Visa, Mastercard na huduma nyingine za pesa mtandaoni';

  @override
  String get ajiriwaBalance => 'Salio la Ajiriwa';

  @override
  String get sendRequestToNumber => 'Tutatuma ombi la malipo kwenye namba hii.';

  @override
  String get chooseAnotherWay => 'Chagua njia nyingine ya kulipa';

  @override
  String get notHeardBack =>
      'Bado hatujapata jibu. Kama uliweka PIN yako, malipo yako yatawekwa baada ya muda mfupi.';

  @override
  String get paymentReceived => 'Malipo yamepokelewa';

  @override
  String get payOnceForJob => 'Lipa mara moja kwa kazi hii. Huhitaji usajili.';

  @override
  String get payOnce => 'Lipa mara moja. Huhitaji usajili.';

  @override
  String get upgradeOnWebsite => 'Boresha kwenye tovuti';

  @override
  String get notNow => 'Si sasa';

  @override
  String get notIncluded => 'Haijajumuishwa kwenye mpango wako wa sasa.';

  @override
  String get notIncludedPayOnce =>
      'Haijajumuishwa kwenye mpango wako wa sasa. Unaweza kulipia matumizi haya mara moja tu, au kuchukua mpango.';

  @override
  String get seeSubscriptionPlans => 'Angalia mipango ya usajili';

  @override
  String get couldntOpenWebsite => 'Imeshindwa kufungua tovuti.';

  @override
  String get featureCvOptimization => 'Kuboresha CV';

  @override
  String get featureAiCoverLetters => 'Barua za maombi za AI';

  @override
  String get featureAnalysis => 'uchambuzi wa ombi';

  @override
  String get subscriptionPlans => 'Mipango ya usajili';

  @override
  String get billedMonthly => 'Hulipwa kila mwezi';

  @override
  String get unlockPremium => 'Fungua huduma za ziada';

  @override
  String get premiumHint =>
      'Pata uboreshaji wa CV usio na kikomo, barua za maombi za AI na zaidi kwa mpango wa ziada.';

  @override
  String get paymentSuccessful => 'Malipo yamefanikiwa!';

  @override
  String get subscriptionActivated => 'Usajili wako umewashwa.';

  @override
  String get done => 'Nimemaliza';

  @override
  String get paymentPending => 'Malipo yanasubiri';

  @override
  String get loadingSecurePayment => 'Inapakia malipo salama...';

  @override
  String get exitPayment => 'Kuondoka kwenye malipo?';

  @override
  String get exitPaymentMessage =>
      'Una uhakika unataka kuondoka? Malipo yako huenda yasikamilike.';

  @override
  String get exit => 'Ondoka';

  @override
  String get optimizationStarted =>
      'Uboreshaji umeanza! Unaweza kuchukua takriban sekunde 30.';

  @override
  String get tailorHero => 'Rekebisha CV yako ilingane na mahitaji ya kazi';

  @override
  String get refinementHint => 'Si lazima: ongeza maelekezo ya kuboresha...';

  @override
  String get optimizeMyCv => 'Boresha CV yangu kwa kazi hii';

  @override
  String get generatePdf => 'Tengeneza PDF';

  @override
  String get statusCompleted => 'Imekamilika';

  @override
  String get statusProcessing => 'Inachakatwa';

  @override
  String get statusFailed => 'Imeshindwa';

  @override
  String get deleteOptimization => 'Futa uboreshaji';

  @override
  String get deleteOptimizationConfirm =>
      'Una uhakika unataka kufuta uboreshaji huu wa CV?';

  @override
  String get cvEmptyForJob => 'CV ulizoboresha kwa kazi hii zitaonekana hapa.';

  @override
  String get cvEmptyGeneral =>
      'Fungua kazi kisha gusa \"Boresha CV kwa kazi hii\" ili kurekebisha CV yako.';

  @override
  String get optimizedReady => 'CV yako iliyoboreshwa iko tayari!';

  @override
  String get tapToOpenPdf => 'Gusa hapa chini kufungua PDF';

  @override
  String get openPdf => 'Fungua PDF';

  @override
  String get aiOptimizing => 'AI inaboresha CV yako...';

  @override
  String get applicationWithdrawn => 'Ombi limeondolewa';

  @override
  String get applicationDetails => 'Maelezo ya ombi';

  @override
  String get couldntLoadApplication => 'Imeshindwa kupakia ombi hili';

  @override
  String get somethingWentWrong => 'Kuna tatizo';

  @override
  String get applicationStatusTitle => 'Hali ya ombi';

  @override
  String get draftSavedLabel => 'Rasimu imehifadhiwa';

  @override
  String get appliedOnShort => 'Uliomba tarehe';

  @override
  String get coverLetter => 'Barua ya maombi';

  @override
  String get attachedDocuments => 'Nyaraka zilizoambatishwa';

  @override
  String get statusHistory => 'Historia ya hali';

  @override
  String get processingDots => 'Inachakata...';

  @override
  String get withdrawApplication => 'Ondoa ombi';

  @override
  String get interviewFaceToFace => 'Ana kwa ana';

  @override
  String get interviewTelephone => 'Simu';

  @override
  String get interviewVirtual => 'Mtandaoni';

  @override
  String get interview => 'Usaili';

  @override
  String get interviewScheduled => 'Usaili umepangwa';

  @override
  String get virtualMeetingLink =>
      'Kiungo cha mkutano wa mtandaoni kinapatikana';

  @override
  String get preparationTips => 'Vidokezo vya maandalizi';

  @override
  String get likelyQuestions => 'Maswali yanayoweza kuulizwa';

  @override
  String get questionsToAsk => 'Maswali ya kuuliza';

  @override
  String get refreshTips => 'Onyesha vidokezo upya';

  @override
  String get generatingTips => 'Inaandaa vidokezo vyako...';

  @override
  String get tipsIntro =>
      'Pata vidokezo vya AI, maswali yanayoweza kuulizwa kwenye usaili, na maswali mazuri ya kumuuliza mhoji.';

  @override
  String get generatePrepTips => 'Tengeneza vidokezo';

  @override
  String get withdrawConfirm =>
      'Kuondoa ombi hili? Litaondolewa kwenye maombi yako na huwezi kulirudisha. Kama mwajiri tayari amelipokea kwa barua pepe, hatuwezi kuirudisha barua pepe hiyo.';

  @override
  String get withdraw => 'Ondoa';

  @override
  String get finishBeforeCloses => 'Kamilisha na utume kabla kazi haijafungwa.';

  @override
  String get jobClosedDraft =>
      'Kazi hii imefungwa, kwa hiyo rasimu hii haiwezi kutumwa tena.';

  @override
  String get continueApplicationLong => 'Endelea na ombi';

  @override
  String get notSpecified => 'Haijatajwa';

  @override
  String get jobDetailsNotLoaded => 'Hitilafu: maelezo ya kazi hayajapakiwa';

  @override
  String get jobDetailsNotAvailable => 'Hitilafu: maelezo ya kazi hayapatikani';

  @override
  String get applicationUrlMissing =>
      'Hitilafu: kiungo cha kuomba hakipatikani';

  @override
  String get jobApplicationTitle => 'Ombi la kazi';

  @override
  String get applicationInstructions => 'Maelekezo ya kuomba';

  @override
  String get followedInstructions => 'Nimefuata maelekezo';

  @override
  String get appliedViaInstructions => 'Umeomba kwa maelekezo';

  @override
  String get invalidJobId => 'Hitilafu: namba ya kazi si sahihi';

  @override
  String get applicationEmailMissing =>
      'Hitilafu: barua pepe ya kuomba haipatikani';

  @override
  String get applicationSubmitted => 'Ombi limetumwa';

  @override
  String get applicationSubmittedSuccess =>
      'Ombi lako limetumwa kwa mafanikio.';

  @override
  String get ok => 'Sawa';

  @override
  String get failedToLoadPage => 'Imeshindwa kupakia ukurasa';

  @override
  String get didYouApply => 'Je, umeomba?';

  @override
  String get didYouCompleteExternal =>
      'Je, umekamilisha ombi kwenye tovuti ya nje?';

  @override
  String get noIDidnt => 'Hapana, sijaomba';

  @override
  String get yesIApplied => 'Ndiyo, nimeomba';

  @override
  String niceToMeetYou(String name) {
    return 'Karibu, $name';
  }

  @override
  String welcomeName(String name) {
    return 'Karibu, $name';
  }

  @override
  String balanceAvailable(String amount) {
    return 'Linapatikana: $amount';
  }

  @override
  String balanceNotEnough(String amount) {
    return 'Halitoshi: una $amount';
  }

  @override
  String payAmount(String amount) {
    return 'Lipa $amount';
  }

  @override
  String payAmountOnce(String amount) {
    return 'Lipa $amount mara moja';
  }

  @override
  String unlockFeature(String feature) {
    return 'Fungua $feature';
  }

  @override
  String featureNotSwitchedOn(String feature) {
    return '$feature haijawashwa kwenye akaunti yako.';
  }

  @override
  String subscribeTo(String plan) {
    return 'Jiunge na $plan';
  }

  @override
  String paymentStatusLater(String status) {
    return 'Hali ya malipo yako: $status. Tafadhali angalia tena baadaye.';
  }

  @override
  String optimizedCvVersion(int version) {
    return 'CV iliyoboreshwa v$version';
  }

  @override
  String cannotOpenFile(String name) {
    return 'Haiwezi kufungua $name';
  }

  @override
  String openUntil(String date) {
    return 'Wazi hadi $date';
  }

  @override
  String fromAmount(String amount) {
    return 'Kuanzia $amount';
  }

  @override
  String upToAmount(String amount) {
    return 'Hadi $amount';
  }

  @override
  String couldNotLaunch(String url) {
    return 'Imeshindwa kufungua $url';
  }

  @override
  String get uploading => 'Inapakia…';

  @override
  String get processingEllipsis => 'Inachakata…';

  @override
  String get aboutAjiriwaText =>
      'Ajiriwa ni jukwaa la kazi linalounganisha wanaotafuta kazi na waajiri kote Afrika.';

  @override
  String profilePercentComplete(int percent) {
    return 'Wasifu wako umekamilika $percent%';
  }

  @override
  String couldNotOpenUrl(String url) {
    return 'Imeshindwa kufungua $url';
  }

  @override
  String statusLine(String status) {
    return 'Hali: $status';
  }

  @override
  String get errServer => 'Hitilafu ya seva';

  @override
  String get errNetwork => 'Hitilafu ya mtandao';

  @override
  String get errCache => 'Hitilafu ya hifadhi';

  @override
  String get errAuth => 'Hitilafu ya kuingia';

  @override
  String get errNoInternet => 'Huna mtandao';

  @override
  String get errTimeout => 'Muda wa muunganisho umeisha';

  @override
  String get errNotFound => 'Haijapatikana';

  @override
  String get errBadRequest => 'Ombi si sahihi';

  @override
  String get errValidation => 'Taarifa si sahihi';

  @override
  String get errPaymentRequired => 'Malipo yanahitajika';

  @override
  String get errUnexpected => 'Kuna tatizo lisilotarajiwa';

  @override
  String get myInterviews => 'Usaili Wangu';

  @override
  String get interviewsUpcoming => 'Unaokuja';

  @override
  String get interviewsAwaitingDetails => 'Unasubiri maelezo';

  @override
  String get interviewsPast => 'Uliopita';

  @override
  String get noInterviewsTitle => 'Bado huna usaili';

  @override
  String get noInterviewsMessage =>
      'Mwajiri akikualika kwenye usaili, utaonekana hapa.';

  @override
  String get interviewToday => 'Leo';

  @override
  String get interviewTomorrow => 'Kesho';

  @override
  String get interviewConfirmAttend => 'Thibitisha nitahudhuria';

  @override
  String get interviewConfirming => 'Inathibitisha…';

  @override
  String get interviewConfirmed => 'Umethibitisha kuhudhuria';

  @override
  String get interviewPrepare => 'Jiandae';

  @override
  String get interviewPrepTitle => 'Jiandae kwa usaili wako';

  @override
  String get interviewPrepMaking => 'Inaandaa vidokezo vyako…';

  @override
  String get interviewPrepTips => 'Vidokezo';

  @override
  String get interviewPrepLikely => 'Maswali wanayoweza kuuliza';

  @override
  String get interviewPrepAsk => 'Maswali unayoweza kuuliza';

  @override
  String get interviewPrepRefresh => 'Tengeneza vidokezo vipya';

  @override
  String get interviewJoin => 'Jiunge na mkutano';

  @override
  String get interviewTypeFaceToFace => 'Ana kwa ana';

  @override
  String get interviewTypePhone => 'Simu';

  @override
  String get interviewTypeVirtual => 'Mtandaoni';

  @override
  String get interviewDateFromEmail =>
      'Tarehe imesomwa kwenye barua pepe ya mwajiri. Mahali au kiungo havijathibitishwa kwenye Ajiriwa.';

  @override
  String get interviewDetailsPending =>
      'Umealikwa. Mwajiri bado hajatuma tarehe.';

  @override
  String get interviewSelfReported =>
      'Uliutuambia kuwa umealikwa. Hatuna tarehe kutoka kwa mwajiri.';

  @override
  String get interviewViewApplication => 'Tazama ombi';

  @override
  String interviewInDays(int days) {
    return 'Baada ya siku $days';
  }

  @override
  String get sortedForYou => 'Zinazokufaa zaidi kwanza';

  @override
  String get signInToContinue => 'Ingia ili uendelee';

  @override
  String get signInToContinueMessage =>
      'Fungua akaunti bila malipo au ingia ili uombe kazi, uzihifadhi na uweke arifa.';

  @override
  String get browseWithoutSignIn => 'Angalia kazi bila kuingia';

  @override
  String get signInToApply => 'Ingia ili uombe';

  @override
  String get makeCvForMe => 'Nitengenezee CV';

  @override
  String get makeCvDescription =>
      'Tuambie kidogo kuhusu wewe nasi tutakuandikia CV ya kitaalamu.';

  @override
  String get cvaStepAbout => 'Kuhusu wewe';

  @override
  String get cvaStepWork => 'Kazi';

  @override
  String get cvaStepStudy => 'Elimu';

  @override
  String get cvaStepSkills => 'Ujuzi';

  @override
  String get cvaFirstName => 'Jina la kwanza';

  @override
  String get cvaLastName => 'Jina la mwisho';

  @override
  String get cvaPhone => 'Simu';

  @override
  String get cvaEmail => 'Barua pepe';

  @override
  String get cvaLocation => 'Unapoishi';

  @override
  String get cvaJobTitle => 'Kazi unayofanya au unayotaka';

  @override
  String get cvaJobTitleHint => 'mf. Mhasibu';

  @override
  String get cvaObjective => 'Unatafuta kazi ya aina gani?';

  @override
  String get cvaObjectiveHint => 'Sentensi moja au mbili zinatosha';

  @override
  String get cvaWorkIntro =>
      'Ongeza kazi ulizofanya, mpya kwanza. Bado huna uzoefu? Ruka hatua hii.';

  @override
  String get cvaCompany => 'Mwajiri';

  @override
  String get cvaRole => 'Cheo chako';

  @override
  String get cvaStarted => 'Ulianza';

  @override
  String get cvaStartedHint => 'mf. Machi 2021';

  @override
  String get cvaEnded => 'Uliacha';

  @override
  String get cvaStillWorking => 'Bado nafanya kazi hapa';

  @override
  String get cvaDidWhat => 'Ulifanya nini hapo?';

  @override
  String get cvaDidWhatHint =>
      'Andika kwa urahisi. Sisi tutaipa sauti ya kitaalamu.';

  @override
  String get cvaAddJob => 'Ongeza kazi';

  @override
  String get cvaStudyIntro =>
      'Ongeza shule na mafunzo yako, ya hivi karibuni kwanza.';

  @override
  String get cvaSchool => 'Shule au chuo';

  @override
  String get cvaQualification => 'Ulichosomea';

  @override
  String get cvaQualificationHint => 'mf. Stashahada ya Uhasibu';

  @override
  String get cvaYearDone => 'Mwaka uliomaliza';

  @override
  String get cvaStillStudying => 'Bado nasoma';

  @override
  String get cvaAddSchool => 'Ongeza elimu';

  @override
  String get cvaSkillsIntro => 'Andika ujuzi au lugha kisha gusa Ongeza.';

  @override
  String get cvaSkillsLabel => 'Ujuzi';

  @override
  String get cvaLanguagesLabel => 'Lugha unazozungumza';

  @override
  String get cvaAdd => 'Ongeza';

  @override
  String get cvaRemove => 'Ondoa';

  @override
  String get cvaNeedName => 'Tafadhali weka jina lako la kwanza na la mwisho.';

  @override
  String get cvaNeedSomething =>
      'Tuambie kuhusu wewe, au ongeza kazi, shule au ujuzi, ili tuwe na cha kuandika.';

  @override
  String get cvaNext => 'Endelea';

  @override
  String get cvaBack => 'Rudi';

  @override
  String get cvaWriteMyCv => 'Andika CV yangu';

  @override
  String get cvaWriting => 'Inaandika CV yako…';

  @override
  String get cvaWritingWait => 'Hii inaweza kuchukua hadi dakika moja.';

  @override
  String get cvaQuestionsTitle => 'Maswali machache';

  @override
  String get cvaQuestionsIntro =>
      'Majibu yako yatafanya CV yako iwe bora zaidi.';

  @override
  String get cvaYourAnswer => 'Jibu lako';

  @override
  String get cvaSendAnswers => 'Sasisha CV yangu';

  @override
  String get cvaSkipQuestions => 'Ruka maswali';

  @override
  String get cvaReadyTitle => 'CV yako iko tayari';

  @override
  String get cvaReadyIntro =>
      'Isome yote. Unaweza kubadilisha chochote baadaye kwenye wasifu wako.';

  @override
  String get cvaSummary => 'Muhtasari';

  @override
  String get cvaWorkHeading => 'Uzoefu wa kazi';

  @override
  String get cvaEducationHeading => 'Elimu';

  @override
  String get cvaSaveToProfile => 'Hifadhi kwenye wasifu wangu';

  @override
  String get cvaStartOver => 'Anza upya';

  @override
  String get cvaSaved => 'CV yako imehifadhiwa kwenye wasifu wako.';

  @override
  String get cvaSavedDraft =>
      'CV yako imehifadhiwa kama rasimu. Chagua mpango ili kuifungua na kuombea kazi nayo.';

  @override
  String get cvaChoosePlan => 'Chagua mpango';

  @override
  String get cvaGoToDashboard => 'Nenda kwenye dashibodi';

  @override
  String get cvaSaveFailed =>
      'Hatukuweza kuhifadhi CV yako. Tafadhali jaribu tena.';

  @override
  String get cvaBuildFailed =>
      'Hatukuweza kuandika CV yako sasa hivi. Tafadhali jaribu tena.';

  @override
  String get makeCvBadge => 'Tunakuandikia';

  @override
  String get myAssessments => 'Majaribio Yangu';

  @override
  String get assessmentsToDo => 'Ya kufanya';

  @override
  String get assessmentsDone => 'Yaliyokamilika';

  @override
  String get assessmentsMissed => 'Yaliyopita muda';

  @override
  String get noAssessmentsTitle => 'Bado huna jaribio';

  @override
  String get noAssessmentsMessage =>
      'Mwajiri akikutumia jaribio lenye muda, litaonekana hapa.';

  @override
  String get assessmentContinue => 'Endelea';

  @override
  String get assessmentStart => 'Anza jaribio';

  @override
  String assessmentQuestionsCount(int count) {
    return 'Maswali $count';
  }

  @override
  String assessmentMinutes(int minutes) {
    return 'Dakika $minutes';
  }

  @override
  String assessmentPassMark(int percent) {
    return 'Alama ya kufaulu: $percent%';
  }

  @override
  String assessmentDueBy(String date) {
    return 'Likamilishe kabla ya $date';
  }

  @override
  String get assessmentInstructionsTitle => 'Kabla ya kuanza';

  @override
  String get assessmentRulesTitle => 'Jinsi inavyofanya kazi';

  @override
  String get assessmentRuleTimer =>
      'Saa inaanza ukigusa Anza na haiwezi kusimamishwa, hata ukifunga programu.';

  @override
  String get assessmentRuleLeave =>
      'Kutoka kwenye programu wakati wa jaribio kunarekodiwa na kuonyeshwa kwa mwajiri. Mara nyingi sana huhitimisha jaribio.';

  @override
  String get assessmentRuleSaved => 'Majibu yako huhifadhiwa unapoendelea.';

  @override
  String get assessmentStartFailed =>
      'Hatukuweza kuanza jaribio. Angalia mtandao wako kisha ujaribu tena.';

  @override
  String assessmentQuestionOf(int current, int total) {
    return 'Swali $current kati ya $total';
  }

  @override
  String get assessmentRequired => 'Lazima';

  @override
  String assessmentPoints(int points) {
    return 'Alama $points';
  }

  @override
  String get assessmentTypeAnswer => 'Andika jibu lako';

  @override
  String get assessmentFileNotSupported =>
      'Majibu ya faili hayawezi kutolewa kwenye programu. Unaweza kuruka swali hili.';

  @override
  String get assessmentPrevious => 'Lililopita';

  @override
  String get assessmentNext => 'Linalofuata';

  @override
  String get assessmentSubmit => 'Wasilisha';

  @override
  String get assessmentSubmitTitle => 'Kuwasilisha majibu yako?';

  @override
  String assessmentSubmitAnswered(int answered, int total) {
    return 'Umejibu maswali $answered kati ya $total. Huwezi kuyabadilisha baada ya kuwasilisha.';
  }

  @override
  String assessmentSubmitMissing(int missing) {
    return 'Maswali $missing ya lazima bado hayajajibiwa.';
  }

  @override
  String get assessmentKeepGoing => 'Endelea kujibu';

  @override
  String get assessmentSubmitting => 'Inawasilisha majibu yako…';

  @override
  String get assessmentSubmitFailed =>
      'Hatukuweza kuwasilisha. Angalia mtandao wako kisha ujaribu tena. Muda wako bado unaenda.';

  @override
  String get assessmentLeaveTitle => 'Kuondoka kwenye jaribio?';

  @override
  String get assessmentLeaveMessage =>
      'Saa inaendelea na kuondoka kunarekodiwa. Unaweza kurudi kupitia Majaribio Yangu.';

  @override
  String get assessmentLeave => 'Ondoka';

  @override
  String get assessmentSubmittedTitle => 'Jaribio limewasilishwa';

  @override
  String get assessmentSubmittedMessage => 'Mwajiri ataona majibu yako.';

  @override
  String get assessmentTimeUp => 'Muda umeisha. Majibu yako yamewasilishwa.';

  @override
  String get assessmentEndedLeaving =>
      'Jaribio limekatishwa kwa sababu uliondoka kwenye programu mara nyingi sana. Majibu yako yamewasilishwa.';

  @override
  String assessmentScore(int percent) {
    return 'Alama yako: $percent%';
  }

  @override
  String get assessmentPassed => 'Umefaulu';

  @override
  String get assessmentNotPassed => 'Hukufikia alama ya kufaulu';

  @override
  String get assessmentBackToList => 'Rudi kwenye majaribio yangu';

  @override
  String get assessmentStatusPending => 'Halijaanza';

  @override
  String get assessmentStatusInProgress => 'Linaendelea';

  @override
  String get assessmentStatusExpired => 'Limepita muda';

  @override
  String get assessmentStatusCompleted => 'Limewasilishwa';

  @override
  String get unlockCvToApply => 'Fungua CV yako ili uombe';

  @override
  String get cvLockedExplanation =>
      'CV iliyotengenezwa na msaidizi wa CV hufunguliwa ukichagua mpango.';

  @override
  String get cvLockedTitle => 'CV yako imefungwa';

  @override
  String get cvLockedDownloadMessage =>
      'CV iliyotengenezwa na msaidizi wa CV hufunguliwa ukichagua mpango. Kisha unaweza kuipakua na kuombea kazi nayo.';

  @override
  String get cvaStepDetails => 'Taarifa zako';

  @override
  String get cvaStepReferees => 'Wadhamini';

  @override
  String get cvaStepLanguage => 'Lugha';

  @override
  String get cvaMiddleName => 'Jina la kati (si lazima)';

  @override
  String get cvaStoryTitle => 'Tuambie kuhusu wewe';

  @override
  String get cvaStoryIntro =>
      'Andika kwa uhuru, kwa Kiswahili au Kiingereza. Kadiri unavyotuambia zaidi, ndivyo CV yako itakavyokuwa bora.';

  @override
  String get cvaStoryIdeasHeading => 'Unaweza kuzungumzia:';

  @override
  String get cvaStoryIdea1 =>
      'Wewe ni nani na kazi unayofanya au unayotaka kufanya';

  @override
  String get cvaStoryIdea2 => 'Unachokiweza vizuri';

  @override
  String get cvaStoryIdea3 => 'Ulichofanikisha na unachojivunia';

  @override
  String get cvaStoryIdea4 => 'Unapotaka kuwa baada ya miaka michache';

  @override
  String get cvaStoryIdea5 => 'Aina ya kazi na mahali pa kazi unayotafuta';

  @override
  String get cvaStoryLabel => 'Kuhusu mimi';

  @override
  String get cvaStoryHint => 'Anza kuandika hapa…';

  @override
  String get cvaRefIntro =>
      'Ongeza watu wanaoweza kukushuhudia kuhusu kazi yako. Unaweza kuruka hatua hii.';

  @override
  String get cvaRefName => 'Jina';

  @override
  String get cvaRefPosition => 'Cheo chao';

  @override
  String get cvaRefCompany => 'Wanapofanya kazi';

  @override
  String get cvaRefPhone => 'Simu';

  @override
  String get cvaAddReferee => 'Ongeza mdhamini';

  @override
  String get cvaLangTitle => 'CV yako iandikwe kwa lugha gani?';

  @override
  String get cvaLangIntro =>
      'Unaweza kutuambia kuhusu wewe kwa Kiswahili na bado ukapata CV ya Kiingereza, au kinyume chake.';

  @override
  String get cvaLangSwahili => 'Kiswahili';

  @override
  String get cvaLangSwahiliDesc => 'CV yako itaandikwa kwa Kiswahili';

  @override
  String get cvaLangEnglish => 'Kiingereza';

  @override
  String get cvaLangEnglishDesc => 'CV yako itaandikwa kwa Kiingereza';

  @override
  String get cvaNeedLanguage => 'Tafadhali chagua lugha ya CV yako.';

  @override
  String get stepAccount => 'Akaunti';

  @override
  String get stepYourCv => 'CV yako';

  @override
  String get stepDone => 'Imekamilika';

  @override
  String get orUseEmail => 'au tumia barua pepe';

  @override
  String get doThisLater => 'Nitafanya hii baadaye';

  @override
  String get makeCvEntrySubtitle => 'Jibu maswali machache nasi tunakuandikia';

  @override
  String get cvaReplaceTitle => 'Kubadilisha taarifa za wasifu wako?';

  @override
  String get cvaReplaceMessage =>
      'CV tutakayoiandika itachukua nafasi ya kazi, elimu, ujuzi na lugha zilizopo sasa kwenye wasifu huu.';

  @override
  String get cvaYearStarted => 'Mwaka uliyoanza';

  @override
  String get cvaDesignTitle => 'Chagua muundo';

  @override
  String get cvaDesignHint =>
      'Chagua muundo na rangi ya CV yako. Unaweza kubadilisha baadaye.';

  @override
  String get cvaDesignTapHint =>
      'Gusa muundo uone CV yako kwenye mwonekano huo.';

  @override
  String get cvaPreviewTitle => 'Onyesho la CV yako';

  @override
  String get cvaPreviewLine => 'Ifungue ili kupakua PDF.';

  @override
  String get cvaUnlock => 'Fungua';

  @override
  String cvaPremiumTitle(String name) {
    return '$name ni muundo wa Premium';
  }

  @override
  String get cvaPremiumLine => 'Unaweza kuuona tu. Ufungue ili kuutumia.';

  @override
  String get cvaUseThisDesign => 'Tumia muundo huu';

  @override
  String get cvaUnlockThisDesign => 'Fungua muundo huu';

  @override
  String get cvaDesignDone => 'Nimemaliza';

  @override
  String get cvColour => 'Rangi';

  @override
  String get cvThemeSaveFailed =>
      'Hatukuweza kuhifadhi chaguo lako. Tafadhali jaribu tena.';

  @override
  String get cvaSaveAndDesign => 'Hifadhi na uchague muundo';

  @override
  String get keepBrowsing => 'Endelea kuvinjari';

  @override
  String get openInBrowser => 'Fungua kwenye kivinjari';

  @override
  String get goBackTooltip => 'Rudi nyuma';

  @override
  String get goForwardTooltip => 'Mbele';

  @override
  String get reloadTooltip => 'Pakia upya';

  @override
  String get closeTooltip => 'Funga';

  @override
  String get employerMessages => 'Ujumbe kutoka kwa mwajiri';

  @override
  String get youLabel => 'Wewe';

  @override
  String get actionNeeded => 'Hatua inahitajika';

  @override
  String get showFullMessage => 'Onyesha ujumbe wote';

  @override
  String get hideFullMessage => 'Ficha';

  @override
  String get replyInterview => 'Mwaliko wa usaili';

  @override
  String get replyRejected => 'Hukuchaguliwa';

  @override
  String get replyOffer => 'Ofa ya kazi';

  @override
  String get replyShortlisted => 'Umechaguliwa awali';

  @override
  String get replyAcknowledged => 'Ombi limepokelewa';

  @override
  String fromLabel(String name) {
    return 'Kutoka kwa $name';
  }

  @override
  String get errSocialSignIn =>
      'Hatukuweza kukuingiza kwa akaunti hiyo. Tafadhali jaribu tena.';

  @override
  String get errSocialCancelled => 'Umeghairi kuingia.';

  @override
  String get continueWithLinkedIn => 'Endelea na LinkedIn';

  @override
  String assessmentMcqResult(int correct, int total) {
    return 'Maswali ya chaguo: $correct kati ya $total sahihi';
  }

  @override
  String get assessmentAwaitingMarking =>
      'Majibu yako yaliyoandikwa yatapimwa na mwajiri. Alama yako ya mwisho itaonekana hapa akishamaliza.';

  @override
  String get assessmentBeingMarked => 'Linapimwa';

  @override
  String get openInAnotherApp => 'Fungua kwenye programu nyingine';

  @override
  String get attachmentLoadFailed =>
      'Hatukuweza kupakia faili hii. Angalia mtandao wako kisha ujaribu tena.';

  @override
  String attachmentCompleted(String date) {
    return 'Imekamilika $date';
  }

  @override
  String get viewFile => 'Tazama';

  @override
  String get interviewsChooseTime => 'Chagua wakati';

  @override
  String get interviewChooseTimeButton => 'Chagua wakati';

  @override
  String get interviewChooseTimeTitle => 'Chagua wakati wa usaili wako';

  @override
  String interviewChooseTimeIntro(String company) {
    return '$company walipendekeza nyakati hizi. Chagua inayokufaa.';
  }

  @override
  String get interviewBookThis => 'Weka wakati huu';

  @override
  String get interviewBooking => 'Inaweka…';

  @override
  String get interviewBooked => 'Usaili wako umewekwa.';

  @override
  String interviewChooseBefore(String date) {
    return 'Chagua kabla ya $date';
  }

  @override
  String get interviewTimeToBeConfirmed => 'Wakati utathibitishwa';

  @override
  String get errInviteUsed => 'Mwaliko huu tayari umejibiwa.';

  @override
  String get errInviteExpired => 'Mwaliko huu umeisha muda.';

  @override
  String get errInviteBadSlot =>
      'Wakati huo haupatikani tena. Tafadhali chagua mwingine.';

  @override
  String get interviewCantAttend => 'Siwezi kuhudhuria';

  @override
  String get interviewDeclineTitle => 'Huwezi kuhudhuria usaili huu?';

  @override
  String interviewDeclineMessage(String company) {
    return 'Tutawaambia $company kwamba huwezi kuhudhuria. Unaweza kuongeza sababu ukipenda.';
  }

  @override
  String get interviewTheEmployer => 'mwajiri';

  @override
  String get interviewDeclineReasonLabel => 'Sababu (si lazima)';

  @override
  String get interviewDeclineConfirm => 'Mwambie mwajiri';

  @override
  String get interviewDeclineSent =>
      'Mwajiri ameambiwa kwamba huwezi kuhudhuria.';

  @override
  String get interviewDeclinedNote =>
      'Umemwambia mwajiri kwamba huwezi kuhudhuria';

  @override
  String get coverLetterWriteOwnHint =>
      'Bado unaweza kuandika barua yako mwenyewe kwenye kisanduku kilicho chini.';

  @override
  String get coverLetterWriteOwn => 'Nitaandika mwenyewe';

  @override
  String featureNeedsUpgrade(String feature) {
    return 'Unahitaji mpango wa juu zaidi kutumia $feature';
  }

  @override
  String get coverLetterEmpty => 'Barua haikupatikana. Tafadhali jaribu tena.';

  @override
  String get generateAnyway => 'Andika hata hivyo';

  @override
  String get coverLetterWriteAgainInstructions =>
      'Andika barua kamili ya maombi upya tangu mwanzo.';

  @override
  String get coverLetterAlreadyUsed =>
      'Tayari umetumia barua ya maombi uliyonunua kwa kazi hii.';

  @override
  String coverLetterCheckClaims(String claims) {
    return 'Hakiki kabla ya kutuma. Hatukuweza kuthibitisha haya kutoka kwenye wasifu wako: $claims. Yahariri au yaondoe kama si kweli.';
  }

  @override
  String get coverLetterStageStarting => 'Inaanza';

  @override
  String get coverLetterStageReading =>
      'Inasoma tangazo la kazi na wasifu wako';

  @override
  String get coverLetterStageDrafting => 'Inaandika rasimu ya kwanza';

  @override
  String get coverLetterStagePolishing =>
      'Inaboresha maneno yasikike kama wewe';

  @override
  String get coverLetterStageChecking =>
      'Inakagua kila dai dhidi ya wasifu wako';

  @override
  String get coverLetterStageFixing => 'Inarekebisha maelezo yasiyothibitishwa';

  @override
  String get useAnotherCv => 'Tumia CV nyingine';

  @override
  String cvPercentComplete(int percent) {
    return 'Imekamilika $percent%';
  }

  @override
  String get customizeCv => 'Badili Mwonekano';

  @override
  String cvPageLabel(int number) {
    return 'Ukurasa wa $number';
  }

  @override
  String get cvSavedToPhone => 'CV imehifadhiwa';

  @override
  String get storeCycleWeekly => 'Kwa Wiki';

  @override
  String get storeCycleMonthly => 'Kwa mwezi';

  @override
  String get storeCycleYearly => 'Kwa mwaka';

  @override
  String get chooseBillingPeriod => 'Ungependa kulipa mara ngapi?';

  @override
  String get manageStoreSubscription =>
      'Simamia uwanachama wako kwenye Google Play';

  @override
  String planActive(String plan) {
    return '$plan sasa imewezeshwa kwenye akaunti yako.';
  }

  @override
  String get assistantTitle => 'Ari';

  @override
  String get assistantOpenTooltip => 'Muulize Ari';

  @override
  String get assistantAskAboutJob => 'Muulize Ari kuhusu kazi hii';

  @override
  String assistantGreeting(String name) {
    return 'Habari $name, mimi ni Ari. Nikusaidie nini?';
  }

  @override
  String get assistantGreetingNoName => 'Nikusaidiaje?';

  @override
  String get assistantIntro =>
      'Niulize kuhusu kazi, CV yako au maombi yako. Ninaweza pia kukufanyia mabadiliko.';

  @override
  String assistantIntroJob(String job) {
    return 'Niulize chochote kuhusu $job.';
  }

  @override
  String get assistantStartFindJobs =>
      'Nitafutie kazi zinazoendana na CV yangu';

  @override
  String get assistantStartImproveCv => 'Nawezaje kuboresha CV yangu?';

  @override
  String get assistantStartApplications => 'Maombi yangu yanaendeleaje?';

  @override
  String get assistantStartHowTo => 'Ninatumiaje programu hii?';

  @override
  String get assistantStartFit => 'Je, ninafaa kwa kazi hii?';

  @override
  String get assistantStartJobSummary => 'Kazi hii inahitaji nini?';

  @override
  String get assistantStartCoverLetter =>
      'Niandikie barua ya maombi ya kazi hii';

  @override
  String get assistantInputHint => 'Uliza chochote…';

  @override
  String get assistantSend => 'Tuma';

  @override
  String get assistantStop => 'Simamisha';

  @override
  String get assistantNewChat => 'Mazungumzo mapya';

  @override
  String get assistantThinking => 'Inafikiri…';

  @override
  String get assistantToolJobs => 'Inatafuta kazi…';

  @override
  String get assistantToolJob => 'Inalisoma tangazo la kazi…';

  @override
  String get assistantToolSaved => 'Inaangalia kazi ulizohifadhi…';

  @override
  String get assistantToolApplications => 'Inaangalia maombi yako…';

  @override
  String get assistantToolCoverLetter =>
      'Inakuandikia barua ya maombi… inaweza kuchukua dakika moja';

  @override
  String get assistantToolApply => 'Ombi lako linatumwa…';

  @override
  String get assistantToolAnalysis => 'Inalinganisha CV yako na kazi…';

  @override
  String get assistantToolCvRead => 'Inasoma CV yako…';

  @override
  String get assistantToolCvWrite => 'Inasasisha CV yako…';

  @override
  String get assistantToolGeneric => 'Inashughulikia…';

  @override
  String get assistantErrorBusy =>
      'Umetuma jumbe nyingi kwa muda mfupi. Subiri dakika moja kisha ujaribu tena.';

  @override
  String get assistantErrorFailed =>
      'Ari hakuweza kujibu. Tafadhali jaribu tena.';

  @override
  String get assistantOpen => 'Fungua';

  @override
  String assistantOpenScreen(String screen) {
    return 'Fungua $screen';
  }

  @override
  String get assistantHelpful => 'Imesaidia';

  @override
  String get assistantNotHelpful => 'Haijasaidia';

  @override
  String get assistantSaveFailed =>
      'Imeshindwa kuhifadhi kazi. Tafadhali jaribu tena.';

  @override
  String get assistantDraft => 'Bado halijatumwa';

  @override
  String get assistantCurrentTemplate => 'Ya Sasa';

  @override
  String assistantUseTemplate(String name) {
    return 'Tumia templeti ya $name kwenye CV yangu';
  }

  @override
  String get assistantCoverLetter => 'Barua ya maombi';

  @override
  String assistantCoverLetterFor(String job) {
    return 'Barua ya maombi ya $job';
  }

  @override
  String get assistantShowAll => 'Onyesha yote';

  @override
  String get assistantShowLess => 'Onyesha kidogo';

  @override
  String get assistantCopy => 'Nakili';

  @override
  String get assistantCopied => 'Imenakiliwa';

  @override
  String assistantApplied(String job) {
    return 'Ombi limetumwa kwa $job';
  }

  @override
  String get assistantAppliedNoJob => 'Ombi limetumwa';

  @override
  String get assistantUpgradeTitle => 'Hii inahitaji kifurushi';

  @override
  String get assistantUpgradeBody =>
      'Kuhariri CV, kuandika barua za maombi na kuboresha CV kupitia Ari kunapatikana kwenye kifurushi chenye msaidizi wa CV.';

  @override
  String get assistantToolPlan => 'Inaangalia kifurushi chako…';

  @override
  String get assistantOutcomePending => 'Inasubiri majibu';

  @override
  String get assistantOutcomeNoResponse => 'Hakuna majibu';

  @override
  String get assistantOutcomeAssessment => 'Umeombwa kufanya jaribio';

  @override
  String get assistantOutcomeHired => 'Umeajiriwa';

  @override
  String get assistantOutcomeWithdrawn => 'Umeondoa ombi';

  @override
  String get cvoTitle => 'Boresha CV yako';

  @override
  String get cvoIntro =>
      'Tunaiandika upya CV yako kwa ajili ya kazi hii: maneno muhimu ambayo mwajiri anatafuta, na uzoefu wako unaohusika zaidi kwanza. CV yako ya awali inabaki kama ilivyo.';

  @override
  String get cvoRefineLabel => 'Je kuna jambo la kuzingatia? (si lazima)';

  @override
  String get cvoOptimizeAgain => 'Boresha tena';

  @override
  String get cvoVersions => 'CV zako zilizoboreshwa';

  @override
  String cvoVersion(int version) {
    return 'Toleo la $version';
  }

  @override
  String get cvoNewest => 'Mpya kuliko zote';

  @override
  String get cvoViewCv => 'Tazama CV';

  @override
  String get cvoApplyWithThis => 'Omba kwa CV hii';

  @override
  String get cvoWorking =>
      'Tunaboresha CV yako… kwa kawaida huchukua chini ya dakika moja.';

  @override
  String get cvoFailed => 'Uboreshaji huu haukufanikiwa. Jaribu tena.';

  @override
  String get applyUseNormalCv => 'Tumia CV yangu ya kawaida';

  @override
  String get applyUseOptimizedAgain => 'Tumia CV iliyoboreshwa';

  @override
  String get pushActionStartNow => 'Anza sasa';

  @override
  String get pushActionViewInterview => 'Tazama usaili';

  @override
  String get pushActionContinueApplying => 'Endelea kuomba';

  @override
  String get pushActionViewJob => 'Tazama kazi';

  @override
  String get pushActionOpen => 'Fungua';

  @override
  String get pushActionRemind1h => 'Nikumbushe baada ya saa 1';

  @override
  String get pushActionRemindLater => 'Nikumbushe baadaye';

  @override
  String pushReminderTitle(String title) {
    return 'Ukumbusho: $title';
  }

  @override
  String cvoMatchScore(int score) {
    return 'Inaendana na kazi hii kwa: $score%';
  }

  @override
  String get cvYouWillSendOptimized =>
      'CV utakayotuma · imeboreshwa kwa kazi hii';

  @override
  String get coverLetterFromOtherCv =>
      'Barua yako ya maombi iliandikwa kutoka kwenye CV nyingine. Unaweza kuiandika upya.';

  @override
  String get fixesTitle => 'Jinsi ya kurekebisha';

  @override
  String get fixesIntro =>
      'Kila marekebisho yameandikwa kutoka kwenye CV yako. Yahariri ukipenda, kisha bonyeza Tumia hili.';

  @override
  String get fixUseThis => 'Tumia hili';

  @override
  String get fixEmptyHint => 'Iandike hapa, au muombe Ari akusaidie kuiandika.';

  @override
  String get fixApplied => 'Imeongezwa';

  @override
  String get fixAskAssistant => 'Muulize Ari';

  @override
  String get fixFillBlanks => 'Jaza sehemu zilizo kwenye [mabano] kwanza.';

  @override
  String get fixBlanksHint =>
      'Badilisha sehemu zilizo kwenye [mabano] kwa taarifa zako.';

  @override
  String get fixAddedToCv =>
      'Imeongezwa kwenye CV ya kazi hii. Wasifu wako mkuu haujabadilika.';

  @override
  String get fixAddedToApplication => 'Imeongezwa kwenye ombi lako.';

  @override
  String get fixLocked =>
      'Fungua uchambuzi kamili ili utumie marekebisho haya.';

  @override
  String get fixTargetCv => 'CV yako';

  @override
  String get fixTargetCoverLetter => 'Barua ya maombi';

  @override
  String get fixTargetScreening => 'Jibu lako';

  @override
  String get gapsTitle => 'Mambo ambayo bado huna';

  @override
  String get gapAddToLetter => 'Ongeza kwenye barua yangu ya maombi';

  @override
  String get fixWithAi => 'Rekebisha kwa msaada wa AI';

  @override
  String get editMyself => 'Nitarekebisha mwenyewe';

  @override
  String get checkAgain => 'Kagua tena';

  @override
  String scoreWas(int previous) {
    return 'Awali: $previous';
  }

  @override
  String askAssistantAboutFix(String title, String text) {
    return 'Nisaidie kwenye jambo hili kutoka kwenye uchambuzi wa ombi langu la kazi hii: \"$title\". Maandishi yaliyopendekezwa ni: \"$text\". Niulize unachohitaji kujua kuhusu uzoefu wangu halisi, kisha unisaidie kuliandika.';
  }

  @override
  String assistantFixReady(String title) {
    return 'Tayari kwa: $title';
  }

  @override
  String get fixImprovedWithAi => 'Imeboreshwa kwa AI';

  @override
  String scoreExpected(int points) {
    return '+$points zinatarajiwa · Kagua tena kuthibitisha';
  }

  @override
  String get analysisPreviewBanner =>
      'Hakiki ya bure: rekebisho moja limefunguliwa. Fungua uchambuzi kamili ili utumie marekebisho yote ya kazi hii.';

  @override
  String get unlockAnalysis => 'Fungua uchambuzi kamili';

  @override
  String get keywordSheetWhy =>
      'Tangazo la kazi linahitaji hili, na CV yako bado haionyeshi. Liongeze ikiwa ni kweli.';

  @override
  String keywordAddSkill(String keyword) {
    return 'Ongeza \"$keyword\" kwenye ujuzi wangu';
  }

  @override
  String get keywordMentionInLetter =>
      'Litaje kwenye barua yangu ya maombi (kwa msaada wa Ari)';

  @override
  String get keywordDontHave => 'Sina hili';

  @override
  String get keywordAdded => 'Imeongezwa kwenye ujuzi wako.';

  @override
  String get keywordTapHint =>
      'Bonyeza neno ulilo nalo kweli ili uliongeze kwenye ombi lako.';

  @override
  String keywordFixTitle(String keyword) {
    return 'Onyesha \"$keyword\" kwenye barua yako ya maombi';
  }

  @override
  String keywordAskAssistant(String keyword) {
    return 'Nisaidie kuonyesha \"$keyword\" kwenye barua yangu ya maombi ya kazi hii. Niulize nimelitumia wapi kweli, kisha uandike sentensi moja ya barua yangu.';
  }

  @override
  String analysisStepJob(String job) {
    return 'Inasoma mahitaji ya $job';
  }

  @override
  String get analysisStepCv => 'Inayalinganisha na CV na wasifu wako';

  @override
  String get analysisStepLetter =>
      'Inakagua barua yako ya maombi na majibu yako';

  @override
  String get analysisStepNoLetter =>
      'Bado hakuna barua ya maombi: tutakupendekezea';

  @override
  String get analysisStepScore =>
      'Inapima unavyoendana na kuandika marekebisho yako';

  @override
  String analysisCheckedOn(String when) {
    return 'Ilikaguliwa $when. Bonyeza Kagua tena baada ya kubadilisha kitu.';
  }

  @override
  String get rechecksUsedUp =>
      'Umeshatumia nafasi zote za bure za kukagua kwa kazi hii. Nunua nafasi zingine ili uendelee kukagua.';

  @override
  String get buyAnalysisAgain => 'Nunua tena';

  @override
  String checkAgainLeft(int count) {
    return 'Kagua tena (zimebaki $count)';
  }

  @override
  String get assistantUnlockForJob => 'Fungua kwa kazi hii';

  @override
  String get assistantCoverLetterLockedBody =>
      'Mwandishi wa barua ya maombi ni huduma ya kulipia. Ifungue kwa kazi hii nami nitakuandikia barua yako mara moja.';

  @override
  String get assistantWriteCoverLetterNow =>
      'Niandikie barua ya maombi ya kazi hii';

  @override
  String sectionClosedDraftsCount(int count) {
    return 'Rasimu za kazi zilizofungwa ($count)';
  }

  @override
  String get filterByCategory => 'Chuja kwa kundi la kazi';

  @override
  String get noJobsMatchHint => 'Jaribu maneno mengine, au ondoa vichujio.';

  @override
  String get aaComesWithPlan =>
      'Kuomba kiotomatiki kunakuja na mpango unaokijumuisha. Ikiwashwa, inakuombea kazi zinazokufaa kila siku.';

  @override
  String get currentStatus => 'Hali ya sasa';

  @override
  String get sponsored => 'Imedhaminiwa';

  @override
  String get jobTypeFullTime => 'Muda wote';

  @override
  String get jobTypePartTime => 'Muda mfupi';

  @override
  String get jobTypeContract => 'Ya Mkataba';

  @override
  String get jobTypeInternship => 'Mafunzo kazini';

  @override
  String get jobTypeFreelance => 'Ya kujitegemea';

  @override
  String get jobTypeTemporary => 'Ya muda';

  @override
  String get cvTooIncompleteToApply =>
      'Bado haijakamilika kiasi cha kuombea kazi';

  @override
  String get thisWeek => 'Wiki hii';

  @override
  String get earlier => 'Awali';

  @override
  String get alertNameOptional => 'Jina la arifa (si lazima)';

  @override
  String get share => 'Shirikisha';

  @override
  String get preparingCoverLetterPdf => 'Inaandaa PDF ya barua yako ya maombi…';

  @override
  String get coverLetterSavedToPhone =>
      'Barua ya maombi imehifadhiwa kwenye simu yako';

  @override
  String get downloadPdf => 'Pakua PDF';

  @override
  String get prepareApplicationTitle => 'Andaa maombi yako';

  @override
  String get prepareApplicationBodyUrl =>
      'Kazi hii inaombwa kwenye tovuti ya mwajiri. Andikiwa barua ya maombi ya kazi hii, tayari kupakua kama PDF na kuipakia.';

  @override
  String get prepareApplicationBodyInstructions =>
      'Fuata maelekezo ya tangazo kuomba. Andikiwa barua ya maombi ya kazi hii, tayari kupakua kama PDF na kuiambatisha.';

  @override
  String get writeCoverLetterShort => 'Niandikie barua ya maombi';

  @override
  String get writeCoverLetterForThisJob =>
      'Niandikie barua ya maombi ya kazi hii';

  @override
  String aaNextRound(String time, int count) {
    return 'Mzunguko ujao saa $time · zimebaki $count leo';
  }

  @override
  String get aaLockedTitle => 'Acha Ajiriwa ikuombee kazi';

  @override
  String get aaBenefitMatch =>
      'Kila siku tunatafuta kazi zinazolingana na CV yako na unachopendelea.';

  @override
  String get aaBenefitApply =>
      'Tunakuombea kwa CV yako, na CV iliyoboreshwa kama mpango wako unayo.';

  @override
  String get aaBenefitTrack =>
      'Kula ombi unaliona hapa, siku kwa siku, pamoja na majibu ya waajiri.';

  @override
  String get aaSeePlan => 'Angalia mpango unaoijumuisha';

  @override
  String get aaUpNext => 'Zinazofuata';

  @override
  String aaMatchedCount(int count) {
    return '$count zimewianishwa';
  }

  @override
  String get aaUpNextEmpty =>
      'Hakuna kazi mpya zinazosubiri. Tunatafuta kazi mpya kila dakika 30.';

  @override
  String aaInNextRound(String time) {
    return 'Kwenye mzunguko ujao, saa $time';
  }

  @override
  String get aaAfterLimit => 'Baada ya kikomo cha leo';

  @override
  String get aaActivity => 'Shughuli';

  @override
  String get aaNoneThatDay => 'Hakuna ombi lililotumwa siku hiyo.';

  @override
  String get aaAddRoles => 'Ongeza nafasi za kazi';

  @override
  String get aaRoleTypeHint => 'Anza kuandika, mf. Mhasibu';

  @override
  String aaAddTyped(String title) {
    return 'Ongeza “$title”';
  }

  @override
  String get aaSuggestFromCv => 'Pendekeza nafasi kutoka kwenye CV yangu';

  @override
  String get aaSuggesting => 'Tunasoma CV yako…';

  @override
  String get aaSuggestedForYou =>
      'Zilizopendekezwa kutoka kwenye CV yako: gusa kuchagua';

  @override
  String get aaSuggestNone =>
      'Hakuna mapendekezo yaliyopatikana. Andika nafasi unazotaka badala yake.';

  @override
  String get aaSuggestFailed =>
      'Hatukuweza kusoma CV yako sasa hivi. Andika nafasi unazotaka badala yake.';

  @override
  String aaAddCount(int count) {
    return 'Ongeza $count';
  }

  @override
  String get aaSetupIntroTitle => 'Jinsi Auto-Apply inavyofanya kazi';

  @override
  String get aaHowMatch =>
      'Kila dakika 30 tunatafuta kazi mpya zinazolingana na CV yako na nafasi unazochagua.';

  @override
  String get aaHowSend =>
      'Kila saa tunaomba kazi zinazolingana zaidi, kwa jina lako na kwa CV yako, hadi kikomo chako cha siku. Haya ni maombi halisi ambayo waajiri wataona.';

  @override
  String get aaHowControl =>
      'Kila tunachotuma kinaonekana hapa. Badilisha unachotaka au izime wakati wowote.';

  @override
  String get aaRolesIntro =>
      'Tunaomba kazi zenye majina kama haya. Andika kuona majina halisi ya kazi, au tukupendekezee kutoka kwenye CV yako.';

  @override
  String get aaNoRolesWarning =>
      'Bila nafasi zozote, tunaweza kuomba kazi yoyote inayolingana na CV yako, hata ya fani nyingine.';

  @override
  String get aaPerDayHelp =>
      'Anza na idadi ndogo: unaweza kuiongeza ukipenda tunachotuma.';

  @override
  String get aaTurnOn => 'Washa Auto-Apply';

  @override
  String get aaSkipRoles => 'Ruka';

  @override
  String get aaShowAround => 'Nionyeshe mazingira';

  @override
  String aaTourStep(int n, int count) {
    return '$n kati ya $count';
  }

  @override
  String get aaEndTour => 'Maliza maelezo';

  @override
  String get aaAskAbout => 'Uliza kuhusu hili';

  @override
  String get aaTour1Title => 'Kuwasha, kuzima, na mzunguko ujao';

  @override
  String get aaTour1Text =>
      'Swichi hii inawasha au kuzima Auto-Apply. Chini yake: mzunguko ujao utakapofanyika na maombi mangapi kikomo cha leo bado kinaruhusu.';

  @override
  String get aaTour1Ask =>
      'Auto-Apply inafanya kazi mara ngapi, na kikomo cha siku kinahesabiwaje?';

  @override
  String get aaTour2Title => 'Zinazofuata';

  @override
  String get aaTour2Text =>
      'Kazi tulizooanisha lakini bado hatujaziomba, inayolingana zaidi kwanza. Za juu zinatumwa kwenye mzunguko ujao; zilizobaki zinasubiri kikomo cha siku. Gusa moja kuona kazi.';

  @override
  String get aaTour2Ask => 'Auto-Apply inaamuaje kazi za kuomba?';

  @override
  String get aaTour3Title => 'Shughuli';

  @override
  String get aaTour3Text =>
      'Kila tulichotuma, siku kwa siku. Gusa siku kuona maombi hayo na hali ya kila moja.';

  @override
  String get aaTour3Ask =>
      'Nawezaje kufuatilia maombi yaliyotumwa na Auto-Apply, na nitaona majibu ya waajiri?';

  @override
  String get aaTour4Title => 'Unachopendelea';

  @override
  String get aaTour4Text =>
      'Nafasi za kazi, kiwango cha ulinganifu na kikomo cha siku ndivyo vinaamua tunachoomba. Vingine ni hiari: maeneo, vichujio, CV iliyoboreshwa, maelekezo ya barua ya maombi na ufuatiliaji.';

  @override
  String get aaTour4Ask =>
      'Ni mapendeleo gani ya Auto-Apply yaliyo muhimu zaidi, na ya hiari yanafanya nini?';

  @override
  String get aaAskMatchStyle =>
      'Kuna tofauti gani kati ya Sahihi, Wastani na Pana kwenye Auto-Apply?';

  @override
  String get aaAskPreferences =>
      'Majina ya kazi, maeneo na sekta vinabadilishaje kazi ambazo Auto-Apply inaomba?';

  @override
  String get aaAskApplications =>
      'Kikomo cha siku, CV iliyoboreshwa, maelekezo ya barua ya maombi na ufuatiliaji vinafanya nini kwenye Auto-Apply?';

  @override
  String get aaRecommended => 'Inayopendekezwa';

  @override
  String applyNeedsPercent(int percent, int required) {
    return 'Wasifu wako umekamilika kwa $percent%. Kuomba kazi kunahitaji $required%.';
  }

  @override
  String get docNoneYet =>
      'Bado huna nyaraka. Ongeza nyaraka mf. cheti ili kutuma pamoja na ombi hili.';

  @override
  String get docAdd => 'Ongeza nyaraka';

  @override
  String get docAddAnother => 'Ongeza nyaraka nyingine';

  @override
  String get docAddTitle => 'Ongeza nyaraka';

  @override
  String get docAddIntro =>
      'Cheti, leseni au nyaraka nyingine yoyote. Inahifadhiwa kwenye wasifu wako, hivyo itakuwepo kwa maombi yako yajayo pia.';

  @override
  String get docChoose => 'Chagua faili';

  @override
  String get docTypes =>
      'PDF, Word au picha, hadi MB 10. Faili kubwa zinapunguzwa ukubwa kwa ajili yako.';

  @override
  String get docName => 'Jina';

  @override
  String get docNameHint => 'mf. Cheti cha shahada, Leseni ya udereva';

  @override
  String get docUpload => 'Pakia na uambatishe';

  @override
  String docUploading(int percent) {
    return 'Inapakia… $percent%';
  }

  @override
  String get docUploadFailed =>
      'Upakiaji haukufanikiwa. Angalia mtandao wako kisha ujaribu tena.';

  @override
  String get docTooBig => 'Faili hiyo ni zaidi ya MB 10. Chagua ndogo zaidi.';

  @override
  String docAdded(String name) {
    return '“$name” imeongezwa na kuambatishwa';
  }

  @override
  String get deleteAccount => 'Futa akaunti';

  @override
  String get deleteAccountTitle => 'Unataka kufuta akaunti yako ya Ajiriwa?';

  @override
  String get deleteAccountWhat =>
      'Akaunti yako na wasifu (CV) zako zote zinafutwa, pamoja na maombi, nyaraka na mipangilio iliyomo.';

  @override
  String get deleteAccountNoUndo =>
      'Hili haliwezi kurudishwa. Waajiri hawataona tena CV yako.';

  @override
  String get deleteAccountSubscription =>
      'Usajili ulionunuliwa kupitia Google Play haughairiwi kwa hili: ughairi kwanza kwenye Google Play.';

  @override
  String get deleteAccountPassword => 'Nenosiri';

  @override
  String get deleteAccountPasswordHelp =>
      'Iache wazi kama unaingia kwa Google, Apple au LinkedIn.';

  @override
  String get deleteAccountTypeDelete => 'Andika DELETE kuthibitisha';

  @override
  String get deleteAccountButton => 'Futa akaunti yangu';

  @override
  String get deleteAccountDone => 'Akaunti yako imefutwa.';

  @override
  String get fixDoneCv => 'Imeongezwa kwenye CV ya kazi hii';

  @override
  String get fixDoneCoverLetter => 'Imeongezwa kwenye barua yako ya maombi';

  @override
  String get fixDoneAnswer => 'Jibu limeongezwa';

  @override
  String get fixInCvNow => 'Maandishi haya yako kwenye CV ya kazi hii sasa';

  @override
  String get fixInCoverLetterNow =>
      'Maandishi haya yako kwenye barua yako sasa';

  @override
  String get fixInAnswerNow => 'Hili ndilo jibu lako sasa';

  @override
  String get fixEdit => 'Hariri';

  @override
  String get fixSave => 'Hifadhi';

  @override
  String get backToApplication => 'Rudi kwenye maombi';

  @override
  String get nextFix => 'Rekebisho linalofuata';

  @override
  String get noChecksLeft => 'Hakuna ukaguzi uliobaki kwa kazi hii';

  @override
  String get buyAnotherCheck => 'Nunua ukaguzi mwingine';

  @override
  String get nothingToFix => 'Hakuna cha kurekebisha kwa kazi hii';

  @override
  String allFixesAdded(int count) {
    return '✓ Marekebisho yote $count yameongezwa';
  }

  @override
  String fixesProgress(int added, int total, int left) {
    return '$added kati ya $total yameongezwa · Yamebaki $left';
  }

  @override
  String previewLockedLine(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'marekebisho $count yamefungwa',
      one: 'rekebisho 1 limefungwa',
    );
    return 'Toleo la bure · $_temp0';
  }

  @override
  String get unlockShort => 'Fungua';

  @override
  String lockedFixesCard(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marekebisho $count zaidi kwa kazi hii yamefungwa',
      one: 'Rekebisho 1 zaidi kwa kazi hii limefungwa',
    );
    return '$_temp0';
  }

  @override
  String get applicationImproved => 'Maombi yako yameboreshwa';

  @override
  String get improvedCoverLetter => 'Barua ya maombi';

  @override
  String get improvedCv => 'CV ya kazi hii';

  @override
  String get improvedWhat => 'imeboreshwa';

  @override
  String get improvedAnswersLabel => 'Maswali ya mwajiri';

  @override
  String improvedAnswersValue(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'majibu $count',
      one: 'jibu 1',
    );
    return '$_temp0';
  }

  @override
  String scoreBeforeChanges(int score) {
    return 'Alama $score/100 ilikuwa kabla ya mabadiliko haya.';
  }

  @override
  String get improvedTag => 'Imeboreshwa';

  @override
  String get openAnalysis => 'Fungua uchambuzi';

  @override
  String get updateAvailableTitle => 'Toleo jipya liko tayari';

  @override
  String get updateAvailableBody =>
      'Sasisha Ajiriwa upate maboresho na marekebisho mapya.';

  @override
  String get updateRequiredTitle => 'Tafadhali sasisha Ajiriwa';

  @override
  String get updateRequiredBody =>
      'Toleo hili la Ajiriwa halitumiki tena. Sasisha ili uendelee kutafuta na kuomba kazi.';

  @override
  String get updateNow => 'Sasisha';
}
