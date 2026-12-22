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
}
