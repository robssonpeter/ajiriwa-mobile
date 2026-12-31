import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sw.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('sw')
  ];

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get navJobs;

  /// No description provided for @navApplications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get navApplications;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSwahili.
  ///
  /// In en, this message translates to:
  /// **'Kiswahili'**
  String get languageSwahili;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logOutConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @switchProfile.
  ///
  /// In en, this message translates to:
  /// **'Switch profile'**
  String get switchProfile;

  /// No description provided for @myResume.
  ///
  /// In en, this message translates to:
  /// **'My resume'**
  String get myResume;

  /// No description provided for @jobSearch.
  ///
  /// In en, this message translates to:
  /// **'Job search'**
  String get jobSearch;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @viewResume.
  ///
  /// In en, this message translates to:
  /// **'View resume'**
  String get viewResume;

  /// No description provided for @editResume.
  ///
  /// In en, this message translates to:
  /// **'Edit resume'**
  String get editResume;

  /// No description provided for @uploadDocuments.
  ///
  /// In en, this message translates to:
  /// **'Upload documents'**
  String get uploadDocuments;

  /// No description provided for @autoApply.
  ///
  /// In en, this message translates to:
  /// **'Auto-Apply'**
  String get autoApply;

  /// No description provided for @autoApplySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Apply to matching jobs automatically'**
  String get autoApplySubtitle;

  /// No description provided for @jobAlerts.
  ///
  /// In en, this message translates to:
  /// **'Job alerts'**
  String get jobAlerts;

  /// No description provided for @jobAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified about matching jobs'**
  String get jobAlertsSubtitle;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInformation;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'Match my phone'**
  String get appearanceSystem;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get helpCenter;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// No description provided for @aboutAjiriwa.
  ///
  /// In en, this message translates to:
  /// **'About Ajiriwa'**
  String get aboutAjiriwa;

  /// No description provided for @visitUs.
  ///
  /// In en, this message translates to:
  /// **'Visit us at ajiriwa.net'**
  String get visitUs;

  /// No description provided for @myApplications.
  ///
  /// In en, this message translates to:
  /// **'My applications'**
  String get myApplications;

  /// No description provided for @tabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tabAll;

  /// No description provided for @tabSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get tabSubmitted;

  /// No description provided for @tabDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get tabDrafts;

  /// No description provided for @sectionUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Unfinished ({count})'**
  String sectionUnfinished(int count);

  /// No description provided for @sectionSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get sectionSubmitted;

  /// No description provided for @sectionClosedDrafts.
  ///
  /// In en, this message translates to:
  /// **'Closed drafts'**
  String get sectionClosedDrafts;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @continueApplication.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueApplication;

  /// No description provided for @autoTag.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get autoTag;

  /// No description provided for @browseJobs.
  ///
  /// In en, this message translates to:
  /// **'Browse jobs'**
  String get browseJobs;

  /// No description provided for @emptySubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'No submitted applications'**
  String get emptySubmittedTitle;

  /// No description provided for @emptySubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Applications you submit will show up here.'**
  String get emptySubmittedMessage;

  /// No description provided for @emptyDraftsTitle.
  ///
  /// In en, this message translates to:
  /// **'No drafts'**
  String get emptyDraftsTitle;

  /// No description provided for @emptyDraftsMessage.
  ///
  /// In en, this message translates to:
  /// **'Applications you start but do not finish are saved here.'**
  String get emptyDraftsMessage;

  /// No description provided for @emptyApplicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t applied to any jobs yet'**
  String get emptyApplicationsTitle;

  /// No description provided for @emptyApplicationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Find a job you like and apply in a few taps.'**
  String get emptyApplicationsMessage;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get statusApplied;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusShortlisted.
  ///
  /// In en, this message translates to:
  /// **'Shortlisted'**
  String get statusShortlisted;

  /// No description provided for @statusToBeInterviewed.
  ///
  /// In en, this message translates to:
  /// **'To be interviewed'**
  String get statusToBeInterviewed;

  /// No description provided for @statusInterviewed.
  ///
  /// In en, this message translates to:
  /// **'Interviewed'**
  String get statusInterviewed;

  /// No description provided for @statusSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get statusSelected;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @closedDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Closed · draft saved {when}'**
  String closedDraftSaved(String when);

  /// No description provided for @closesDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Closes {day} · saved {when}'**
  String closesDraftSaved(String day, String when);

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved {when}'**
  String draftSaved(String when);

  /// No description provided for @appliedWhen.
  ///
  /// In en, this message translates to:
  /// **'Applied {when} · {date}'**
  String appliedWhen(String when, String date);

  /// No description provided for @timeAgoJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeAgoJustNow;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeAgoMinutes(int count);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeAgoHours(int count);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeAgoDays(int count);

  /// No description provided for @timeAgoWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week ago} other{{count} weeks ago}}'**
  String timeAgoWeeks(int count);

  /// No description provided for @timeAgoMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month ago} other{{count} months ago}}'**
  String timeAgoMonths(int count);

  /// No description provided for @timeAgoYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year ago} other{{count} years ago}}'**
  String timeAgoYears(int count);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get recommendedForYou;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @defaultCv.
  ///
  /// In en, this message translates to:
  /// **'Default CV'**
  String get defaultCv;

  /// No description provided for @noRecommendationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No recommendations yet'**
  String get noRecommendationsTitle;

  /// No description provided for @noRecommendationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile to get matches'**
  String get noRecommendationsMessage;

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get badgeNew;

  /// No description provided for @badgeLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get badgeLastDay;

  /// No description provided for @noApplicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No applications yet'**
  String get noApplicationsTitle;

  /// No description provided for @noApplicationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Start applying to jobs above to track your progress here.'**
  String get noApplicationsMessage;

  /// No description provided for @jobNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'Job no longer available'**
  String get jobNoLongerAvailable;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @autoApplyOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-Apply is on'**
  String get autoApplyOnTitle;

  /// No description provided for @autoApplyOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Let Auto-Apply send applications for you'**
  String get autoApplyOffTitle;

  /// No description provided for @autoApplyWaiting.
  ///
  /// In en, this message translates to:
  /// **'We\'ll apply to matching jobs for you'**
  String get autoApplyWaiting;

  /// No description provided for @autoApplySetupHint.
  ///
  /// In en, this message translates to:
  /// **'Set it up once and it applies to matching jobs.'**
  String get autoApplySetupHint;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @setUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get setUp;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @stepProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get stepProfile;

  /// No description provided for @stepAlert.
  ///
  /// In en, this message translates to:
  /// **'Set a job alert'**
  String get stepAlert;

  /// No description provided for @stepApply.
  ///
  /// In en, this message translates to:
  /// **'Apply for your first job'**
  String get stepApply;

  /// No description provided for @slowConnection.
  ///
  /// In en, this message translates to:
  /// **'Slow connection. Still trying.'**
  String get slowConnection;

  /// No description provided for @offlineJobs.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing the jobs from your last visit.'**
  String get offlineJobs;

  /// No description provided for @jobDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Job details'**
  String get jobDetailsTitle;

  /// No description provided for @aboutThisJob.
  ///
  /// In en, this message translates to:
  /// **'About this job'**
  String get aboutThisJob;

  /// No description provided for @shareJob.
  ///
  /// In en, this message translates to:
  /// **'Share job'**
  String get shareJob;

  /// No description provided for @saveJob.
  ///
  /// In en, this message translates to:
  /// **'Save job'**
  String get saveJob;

  /// No description provided for @removeFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeFromSaved;

  /// No description provided for @optimizeCvForJob.
  ///
  /// In en, this message translates to:
  /// **'Optimize CV for this Job'**
  String get optimizeCvForJob;

  /// No description provided for @applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply now'**
  String get applyNow;

  /// No description provided for @viewApplication.
  ///
  /// In en, this message translates to:
  /// **'View application'**
  String get viewApplication;

  /// No description provided for @closedLabel.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedLabel;

  /// No description provided for @checkingEligibility.
  ///
  /// In en, this message translates to:
  /// **'Checking eligibility'**
  String get checkingEligibility;

  /// No description provided for @completeProfileToApply.
  ///
  /// In en, this message translates to:
  /// **'Complete profile to apply'**
  String get completeProfileToApply;

  /// No description provided for @submittingApplication.
  ///
  /// In en, this message translates to:
  /// **'Submitting application'**
  String get submittingApplication;

  /// No description provided for @loginRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Login required'**
  String get loginRequiredTitle;

  /// No description provided for @loginRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'You need to be logged in to apply for this job.'**
  String get loginRequiredMessage;

  /// No description provided for @loginLabel.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginLabel;

  /// No description provided for @browseJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse jobs'**
  String get browseJobsTitle;

  /// No description provided for @jobAlertsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Job alerts'**
  String get jobAlertsTooltip;

  /// No description provided for @searchJobsHint.
  ///
  /// In en, this message translates to:
  /// **'Search jobs...'**
  String get searchJobsHint;

  /// No description provided for @alertMeToJobs.
  ///
  /// In en, this message translates to:
  /// **'Alert me to jobs like these'**
  String get alertMeToJobs;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @viewSaved.
  ///
  /// In en, this message translates to:
  /// **'View saved'**
  String get viewSaved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @couldntLoadJobs.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load jobs'**
  String get couldntLoadJobs;

  /// No description provided for @checkConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get checkConnection;

  /// No description provided for @noJobsFound.
  ///
  /// In en, this message translates to:
  /// **'No jobs found'**
  String get noJobsFound;

  /// No description provided for @jobDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Job details not available'**
  String get jobDetailsUnavailable;

  /// No description provided for @filterByLocation.
  ///
  /// In en, this message translates to:
  /// **'Filter by location'**
  String get filterByLocation;

  /// No description provided for @enterLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter location'**
  String get enterLocation;

  /// No description provided for @filterByJobType.
  ///
  /// In en, this message translates to:
  /// **'Filter by job type'**
  String get filterByJobType;

  /// No description provided for @filterBySalary.
  ///
  /// In en, this message translates to:
  /// **'Filter by salary'**
  String get filterBySalary;

  /// No description provided for @minimumSalary.
  ///
  /// In en, this message translates to:
  /// **'Minimum salary'**
  String get minimumSalary;

  /// No description provided for @maximumSalary.
  ///
  /// In en, this message translates to:
  /// **'Maximum salary'**
  String get maximumSalary;

  /// No description provided for @enterMinimumSalary.
  ///
  /// In en, this message translates to:
  /// **'Enter minimum salary'**
  String get enterMinimumSalary;

  /// No description provided for @enterMaximumSalary.
  ///
  /// In en, this message translates to:
  /// **'Enter maximum salary'**
  String get enterMaximumSalary;

  /// No description provided for @closesToday.
  ///
  /// In en, this message translates to:
  /// **'Closes today'**
  String get closesToday;

  /// No description provided for @closesTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Closes tomorrow'**
  String get closesTomorrow;

  /// No description provided for @profileCompleteNudge.
  ///
  /// In en, this message translates to:
  /// **'Profile {percent}% complete — tap to finish'**
  String profileCompleteNudge(int percent);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @autoApplySent.
  ///
  /// In en, this message translates to:
  /// **'Sent {count} for you so far'**
  String autoApplySent(int count);

  /// No description provided for @unfinishedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 application you have not finished.} other{You have {count} applications you have not finished.}}'**
  String unfinishedCount(int count);

  /// No description provided for @stepsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String stepsDone(int done, int total);

  /// No description provided for @closesInDays.
  ///
  /// In en, this message translates to:
  /// **'Closes in {count} days'**
  String closesInDays(int count);

  /// No description provided for @closesOnDay.
  ///
  /// In en, this message translates to:
  /// **'Closes {day}'**
  String closesOnDay(String day);

  /// No description provided for @jobAddedToSaved.
  ///
  /// In en, this message translates to:
  /// **'{title} added to saved jobs'**
  String jobAddedToSaved(String title);

  /// No description provided for @jobRemovedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'{title} removed from saved jobs'**
  String jobRemovedFromSaved(String title);

  /// No description provided for @filterSearch.
  ///
  /// In en, this message translates to:
  /// **'Search: {value}'**
  String filterSearch(String value);

  /// No description provided for @filterLocation.
  ///
  /// In en, this message translates to:
  /// **'Location: {value}'**
  String filterLocation(String value);

  /// No description provided for @filterType.
  ///
  /// In en, this message translates to:
  /// **'Type: {value}'**
  String filterType(String value);

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {value}'**
  String filterCategory(String value);

  /// No description provided for @filterIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry: {value}'**
  String filterIndustry(String value);

  /// No description provided for @filterSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary: {value}'**
  String filterSalary(String value);

  /// No description provided for @errorSavingJob.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this job: {message}'**
  String errorSavingJob(String message);

  /// No description provided for @errorUnsavingJob.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove this job from saved: {message}'**
  String errorUnsavingJob(String message);

  /// No description provided for @salaryMin.
  ///
  /// In en, this message translates to:
  /// **'Min: {value}'**
  String salaryMin(String value);

  /// No description provided for @salaryMax.
  ///
  /// In en, this message translates to:
  /// **'Max: {value}'**
  String salaryMax(String value);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @applyForJob.
  ///
  /// In en, this message translates to:
  /// **'Apply for job'**
  String get applyForJob;

  /// No description provided for @jobPastDeadline.
  ///
  /// In en, this message translates to:
  /// **'This job is past its deadline and no longer accepting applications.'**
  String get jobPastDeadline;

  /// No description provided for @jobNotActive.
  ///
  /// In en, this message translates to:
  /// **'This job is no longer active and not accepting applications.'**
  String get jobNotActive;

  /// No description provided for @screeningQuestions.
  ///
  /// In en, this message translates to:
  /// **'Screening questions'**
  String get screeningQuestions;

  /// No description provided for @coverLetterRequired.
  ///
  /// In en, this message translates to:
  /// **'Cover Letter (required)'**
  String get coverLetterRequired;

  /// No description provided for @refineWithAi.
  ///
  /// In en, this message translates to:
  /// **'Refine with AI'**
  String get refineWithAi;

  /// No description provided for @writeItForMe.
  ///
  /// In en, this message translates to:
  /// **'Write it for me'**
  String get writeItForMe;

  /// No description provided for @certificatesOptional.
  ///
  /// In en, this message translates to:
  /// **'Certificates (optional)'**
  String get certificatesOptional;

  /// No description provided for @certificatesHint.
  ///
  /// In en, this message translates to:
  /// **'Tick any you want to attach to your application:'**
  String get certificatesHint;

  /// No description provided for @submittingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Submitting application...'**
  String get submittingEllipsis;

  /// No description provided for @applicationSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Application sent successfully!'**
  String get applicationSentTitle;

  /// No description provided for @browseMoreJobs.
  ///
  /// In en, this message translates to:
  /// **'Browse more jobs'**
  String get browseMoreJobs;

  /// No description provided for @navigatingToStatus.
  ///
  /// In en, this message translates to:
  /// **'Navigating to application status...'**
  String get navigatingToStatus;

  /// No description provided for @viewApplicationStatus.
  ///
  /// In en, this message translates to:
  /// **'View application status'**
  String get viewApplicationStatus;

  /// No description provided for @alreadyAppliedTitle.
  ///
  /// In en, this message translates to:
  /// **'You have already applied'**
  String get alreadyAppliedTitle;

  /// No description provided for @jobNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Job not available'**
  String get jobNotAvailable;

  /// No description provided for @enterNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get enterNumber;

  /// No description provided for @enterAnswer.
  ///
  /// In en, this message translates to:
  /// **'Enter your answer here...'**
  String get enterAnswer;

  /// No description provided for @noOptions.
  ///
  /// In en, this message translates to:
  /// **'No options available'**
  String get noOptions;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @fileUploadSoon.
  ///
  /// In en, this message translates to:
  /// **'File upload will be implemented in the future'**
  String get fileUploadSoon;

  /// No description provided for @uploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get uploadFile;

  /// No description provided for @analyzeMyApplication.
  ///
  /// In en, this message translates to:
  /// **'Analyze my application'**
  String get analyzeMyApplication;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit application'**
  String get submitApplication;

  /// No description provided for @pleaseWriteCoverLetter.
  ///
  /// In en, this message translates to:
  /// **'Please write a cover letter, or tap \"Write it for me\".'**
  String get pleaseWriteCoverLetter;

  /// No description provided for @yourCv.
  ///
  /// In en, this message translates to:
  /// **'Your CV'**
  String get yourCv;

  /// No description provided for @applyWithWhichCv.
  ///
  /// In en, this message translates to:
  /// **'Apply with which CV?'**
  String get applyWithWhichCv;

  /// No description provided for @profileSwitched.
  ///
  /// In en, this message translates to:
  /// **'Profile switched. Tap Apply Now to continue with it.'**
  String get profileSwitched;

  /// No description provided for @refineInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tell AI how you want to refine your cover letter:'**
  String get refineInstruction;

  /// No description provided for @refineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Make it more formal, emphasize my leadership skills, etc.'**
  String get refineHint;

  /// No description provided for @refine.
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get refine;

  /// No description provided for @coverLetterGenerated.
  ///
  /// In en, this message translates to:
  /// **'Cover letter generated successfully!'**
  String get coverLetterGenerated;

  /// No description provided for @coverLetterPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write your cover letter here...'**
  String get coverLetterPlaceholder;

  /// No description provided for @cvYouWillSend.
  ///
  /// In en, this message translates to:
  /// **'CV you will send'**
  String get cvYouWillSend;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @applicationAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Application analysis'**
  String get applicationAnalysis;

  /// No description provided for @noAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'No analysis yet for this job'**
  String get noAnalysisTitle;

  /// No description provided for @noAnalysisMessage.
  ///
  /// In en, this message translates to:
  /// **'Go to the apply form, fill in your cover letter and screening answers, then tap \"Analyze My Application\" to get AI-powered feedback.'**
  String get noAnalysisMessage;

  /// No description provided for @backToJob.
  ///
  /// In en, this message translates to:
  /// **'Back to job'**
  String get backToJob;

  /// No description provided for @analysisNotOn.
  ///
  /// In en, this message translates to:
  /// **'Subscription required'**
  String get analysisNotOn;

  /// No description provided for @analysisFailed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed'**
  String get analysisFailed;

  /// No description provided for @analysisNotSwitchedOn.
  ///
  /// In en, this message translates to:
  /// **'Pre-application analysis isn\'t switched on for your account.'**
  String get analysisNotSwitchedOn;

  /// No description provided for @viewPlans.
  ///
  /// In en, this message translates to:
  /// **'View plans'**
  String get viewPlans;

  /// No description provided for @strengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get strengths;

  /// No description provided for @toImprove.
  ///
  /// In en, this message translates to:
  /// **'To improve'**
  String get toImprove;

  /// No description provided for @matchedKeywords.
  ///
  /// In en, this message translates to:
  /// **'Matched keywords'**
  String get matchedKeywords;

  /// No description provided for @missingKeywords.
  ///
  /// In en, this message translates to:
  /// **'Missing keywords'**
  String get missingKeywords;

  /// No description provided for @onlyAddSkills.
  ///
  /// In en, this message translates to:
  /// **'Only add skills you really have.'**
  String get onlyAddSkills;

  /// No description provided for @addSkillsIHave.
  ///
  /// In en, this message translates to:
  /// **'Add skills I have'**
  String get addSkillsIHave;

  /// No description provided for @improveMyApplication.
  ///
  /// In en, this message translates to:
  /// **'Improve my application'**
  String get improveMyApplication;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your application...'**
  String get analyzing;

  /// No description provided for @analyzingDetail.
  ///
  /// In en, this message translates to:
  /// **'Our AI is reviewing your profile and application against the job requirements.'**
  String get analyzingDetail;

  /// No description provided for @likelihoodHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get likelihoodHigh;

  /// No description provided for @likelihoodMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get likelihoodMedium;

  /// No description provided for @likelihoodLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get likelihoodLow;

  /// No description provided for @applicationSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Your application for {job} has been submitted.'**
  String applicationSentMessage(String job);

  /// No description provided for @alreadyAppliedMessage.
  ///
  /// In en, this message translates to:
  /// **'You have already submitted an application for {job}.'**
  String alreadyAppliedMessage(String job);

  /// No description provided for @applicationIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Application ID: {id}'**
  String applicationIdLabel(String id);

  /// No description provided for @appliedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Applied on: {date}'**
  String appliedOnLabel(String date);

  /// No description provided for @selectedDate.
  ///
  /// In en, this message translates to:
  /// **'Selected date: {date}'**
  String selectedDate(String date);

  /// No description provided for @selectedFile.
  ///
  /// In en, this message translates to:
  /// **'Selected file: {name}'**
  String selectedFile(String name);

  /// No description provided for @pleaseSelectOption.
  ///
  /// In en, this message translates to:
  /// **'Please select an answer for question {n}'**
  String pleaseSelectOption(int n);

  /// No description provided for @pleaseAnswerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Please answer question {n}'**
  String pleaseAnswerQuestion(int n);

  /// No description provided for @answerMinimum.
  ///
  /// In en, this message translates to:
  /// **'The answer for question {n} must be at least {min}'**
  String answerMinimum(int n, String min);

  /// No description provided for @pleaseEnterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number for question {n}'**
  String pleaseEnterValidNumber(int n);

  /// No description provided for @coverLetterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate cover letter: {message}'**
  String coverLetterFailed(String message);

  /// No description provided for @errorWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @shortlistChance.
  ///
  /// In en, this message translates to:
  /// **'Shortlist chance: {value}'**
  String shortlistChance(String value);

  /// No description provided for @theJob.
  ///
  /// In en, this message translates to:
  /// **'the job'**
  String get theJob;

  /// No description provided for @thisJob.
  ///
  /// In en, this message translates to:
  /// **'this job'**
  String get thisJob;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @aaPreferencesLocked.
  ///
  /// In en, this message translates to:
  /// **'You can set these once Auto-Apply is on for your account.'**
  String get aaPreferencesLocked;

  /// No description provided for @recentlyApplied.
  ///
  /// In en, this message translates to:
  /// **'Recently applied'**
  String get recentlyApplied;

  /// No description provided for @aaNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. We\'ll list every job we apply to for you here.'**
  String get aaNothingYet;

  /// No description provided for @aaTurnOnHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on Auto-Apply and the jobs we apply to will appear here.'**
  String get aaTurnOnHint;

  /// No description provided for @notSwitchedOn.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t switched on for your account.'**
  String get notSwitchedOn;

  /// No description provided for @aaOffDescription.
  ///
  /// In en, this message translates to:
  /// **'Off. Turn it on and we apply to matching jobs for you.'**
  String get aaOffDescription;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @matchStyle.
  ///
  /// In en, this message translates to:
  /// **'Match style'**
  String get matchStyle;

  /// No description provided for @matchStyleQuestion.
  ///
  /// In en, this message translates to:
  /// **'How closely should a job match your profile before we apply?'**
  String get matchStyleQuestion;

  /// No description provided for @jobPreferences.
  ///
  /// In en, this message translates to:
  /// **'Job preferences'**
  String get jobPreferences;

  /// No description provided for @jobTitles.
  ///
  /// In en, this message translates to:
  /// **'Job titles'**
  String get jobTitles;

  /// No description provided for @leaveEmptyAll.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to apply to all.'**
  String get leaveEmptyAll;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @locationExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Dar es Salaam'**
  String get locationExample;

  /// No description provided for @leaveEmptyLocations.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to apply to all locations.'**
  String get leaveEmptyLocations;

  /// No description provided for @industries.
  ///
  /// In en, this message translates to:
  /// **'Industries'**
  String get industries;

  /// No description provided for @leaveEmptyIndustries.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to apply to all industries.'**
  String get leaveEmptyIndustries;

  /// No description provided for @remoteJobsOnly.
  ///
  /// In en, this message translates to:
  /// **'Remote jobs only'**
  String get remoteJobsOnly;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @filtersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Companies and keywords to include or skip'**
  String get filtersSubtitle;

  /// No description provided for @excludedCompanies.
  ///
  /// In en, this message translates to:
  /// **'Excluded companies'**
  String get excludedCompanies;

  /// No description provided for @companyExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Acme Corp'**
  String get companyExample;

  /// No description provided for @weSkipCompanies.
  ///
  /// In en, this message translates to:
  /// **'We skip jobs from these companies.'**
  String get weSkipCompanies;

  /// No description provided for @keywordsInclude.
  ///
  /// In en, this message translates to:
  /// **'Keywords to include'**
  String get keywordsInclude;

  /// No description provided for @onlyApplyContaining.
  ///
  /// In en, this message translates to:
  /// **'Only apply to jobs whose description contains these words.'**
  String get onlyApplyContaining;

  /// No description provided for @keywordsExclude.
  ///
  /// In en, this message translates to:
  /// **'Keywords to exclude'**
  String get keywordsExclude;

  /// No description provided for @skipContaining.
  ///
  /// In en, this message translates to:
  /// **'Skip jobs whose description contains these words.'**
  String get skipContaining;

  /// No description provided for @maxPerDay.
  ///
  /// In en, this message translates to:
  /// **'Maximum per day'**
  String get maxPerDay;

  /// No description provided for @tailorCv.
  ///
  /// In en, this message translates to:
  /// **'Tailor my CV for each job'**
  String get tailorCv;

  /// No description provided for @tailorCvHint.
  ///
  /// In en, this message translates to:
  /// **'AI adjusts your CV\'s wording to each job before applying.'**
  String get tailorCvHint;

  /// No description provided for @coverLetterInstructions.
  ///
  /// In en, this message translates to:
  /// **'Cover letter instructions'**
  String get coverLetterInstructions;

  /// No description provided for @coverLetterInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Tone, style, or points to emphasise'**
  String get coverLetterInstructionsHint;

  /// No description provided for @sendFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Send a follow-up'**
  String get sendFollowUp;

  /// No description provided for @followUpAfter.
  ///
  /// In en, this message translates to:
  /// **'Follow up after'**
  String get followUpAfter;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @activateAutoApply.
  ///
  /// In en, this message translates to:
  /// **'Activate Auto-Apply'**
  String get activateAutoApply;

  /// No description provided for @activateIntro.
  ///
  /// In en, this message translates to:
  /// **'Two quick questions and you are done. You can change these any time.'**
  String get activateIntro;

  /// No description provided for @whatRoles.
  ///
  /// In en, this message translates to:
  /// **'What kind of roles are you looking for?'**
  String get whatRoles;

  /// No description provided for @weWillPrioritise.
  ///
  /// In en, this message translates to:
  /// **'We\'ll prioritise jobs with titles like these. Leave empty to apply to all.'**
  String get weWillPrioritise;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @matchBefore.
  ///
  /// In en, this message translates to:
  /// **'How closely should jobs match before we apply?'**
  String get matchBefore;

  /// No description provided for @aaSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get aaSent;

  /// No description provided for @aaUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get aaUnderReview;

  /// No description provided for @aaInterview.
  ///
  /// In en, this message translates to:
  /// **'Interview'**
  String get aaInterview;

  /// No description provided for @matchPrecise.
  ///
  /// In en, this message translates to:
  /// **'Precise'**
  String get matchPrecise;

  /// No description provided for @matchPreciseDescription.
  ///
  /// In en, this message translates to:
  /// **'Only near-perfect fits. Fewer, highly targeted applications.'**
  String get matchPreciseDescription;

  /// No description provided for @matchBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get matchBalanced;

  /// No description provided for @matchBalancedDescription.
  ///
  /// In en, this message translates to:
  /// **'Strong matches in your field — a good mix of quality and volume.'**
  String get matchBalancedDescription;

  /// No description provided for @matchBroad.
  ///
  /// In en, this message translates to:
  /// **'Broad'**
  String get matchBroad;

  /// No description provided for @matchBroadDescription.
  ///
  /// In en, this message translates to:
  /// **'Also include closely related roles. The most applications.'**
  String get matchBroadDescription;

  /// No description provided for @newAlertTooltip.
  ///
  /// In en, this message translates to:
  /// **'New alert'**
  String get newAlertTooltip;

  /// No description provided for @newAlert.
  ///
  /// In en, this message translates to:
  /// **'New alert'**
  String get newAlert;

  /// No description provided for @noAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'No job alerts yet'**
  String get noAlertsTitle;

  /// No description provided for @noAlertsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create an alert and we\'ll notify you when matching jobs are posted.'**
  String get noAlertsMessage;

  /// No description provided for @createAlert.
  ///
  /// In en, this message translates to:
  /// **'Create alert'**
  String get createAlert;

  /// No description provided for @remote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remote;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAlert.
  ///
  /// In en, this message translates to:
  /// **'Delete alert'**
  String get deleteAlert;

  /// No description provided for @editJobAlert.
  ///
  /// In en, this message translates to:
  /// **'Edit job alert'**
  String get editJobAlert;

  /// No description provided for @createJobAlert.
  ///
  /// In en, this message translates to:
  /// **'Create job alert'**
  String get createJobAlert;

  /// No description provided for @alertName.
  ///
  /// In en, this message translates to:
  /// **'Alert name *'**
  String get alertName;

  /// No description provided for @alertNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Software Jobs in Dar'**
  String get alertNameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @keywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get keywords;

  /// No description provided for @keywordsHint.
  ///
  /// In en, this message translates to:
  /// **'Separate multiple keywords with commas'**
  String get keywordsHint;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @remoteOnly.
  ///
  /// In en, this message translates to:
  /// **'Remote only'**
  String get remoteOnly;

  /// No description provided for @updateAlert.
  ///
  /// In en, this message translates to:
  /// **'Update alert'**
  String get updateAlert;

  /// No description provided for @couldntLoadSettings.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your settings.'**
  String get couldntLoadSettings;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @couldntSaveThat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that. Please try again.'**
  String get couldntSaveThat;

  /// No description provided for @nsIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose which updates are sent to your phone. Everything still appears in your notifications list.'**
  String get nsIntro;

  /// No description provided for @nsJobAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'New jobs that match your profile'**
  String get nsJobAlertsSub;

  /// No description provided for @applicationUpdates.
  ///
  /// In en, this message translates to:
  /// **'Application updates'**
  String get applicationUpdates;

  /// No description provided for @nsApplicationUpdatesSub.
  ///
  /// In en, this message translates to:
  /// **'Changes to your job applications'**
  String get nsApplicationUpdatesSub;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @nsMessagesSub.
  ///
  /// In en, this message translates to:
  /// **'New messages from employers'**
  String get nsMessagesSub;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully'**
  String get passwordUpdated;

  /// No description provided for @updateYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Update your password'**
  String get updateYourPassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password'**
  String get enterCurrentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get enterNewPassword;

  /// No description provided for @passwordMin8.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMin8;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @confirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your new password'**
  String get confirmYourPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDontMatch;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// No description provided for @noFurtherDetails.
  ///
  /// In en, this message translates to:
  /// **'No further details.'**
  String get noFurtherDetails;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @couldntLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications'**
  String get couldntLoadNotifications;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get allCaughtUp;

  /// No description provided for @allCaughtUpMessage.
  ///
  /// In en, this message translates to:
  /// **'Updates about your applications, interviews and job alerts will show up here.'**
  String get allCaughtUpMessage;

  /// No description provided for @savedJobs.
  ///
  /// In en, this message translates to:
  /// **'Saved jobs'**
  String get savedJobs;

  /// No description provided for @salaryNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Salary not specified'**
  String get salaryNotSpecified;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @noSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved jobs yet'**
  String get noSavedTitle;

  /// No description provided for @noSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on any job to keep it here for later.'**
  String get noSavedMessage;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have changes that haven\'t been saved. If you leave now, they will be lost.'**
  String get discardChangesMessage;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @aaOnDescription.
  ///
  /// In en, this message translates to:
  /// **'On. We apply to jobs that match your preferences, up to {count} a day.'**
  String aaOnDescription(int count);

  /// No description provided for @deleteAlertConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteAlertConfirm(String name);

  /// No description provided for @sectionPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal info'**
  String get sectionPersonalInfo;

  /// No description provided for @sectionCareerObjective.
  ///
  /// In en, this message translates to:
  /// **'Career objective'**
  String get sectionCareerObjective;

  /// No description provided for @sectionExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get sectionExperience;

  /// No description provided for @sectionEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get sectionEducation;

  /// No description provided for @sectionSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get sectionSkills;

  /// No description provided for @sectionLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get sectionLanguages;

  /// No description provided for @sectionCertifications.
  ///
  /// In en, this message translates to:
  /// **'Certifications'**
  String get sectionCertifications;

  /// No description provided for @sectionReferees.
  ///
  /// In en, this message translates to:
  /// **'Referees'**
  String get sectionReferees;

  /// No description provided for @sections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get sections;

  /// No description provided for @profileBuilder.
  ///
  /// In en, this message translates to:
  /// **'Profile builder'**
  String get profileBuilder;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @personalSaved.
  ///
  /// In en, this message translates to:
  /// **'Personal information saved!'**
  String get personalSaved;

  /// No description provided for @personalSub.
  ///
  /// In en, this message translates to:
  /// **'Your basic contact and identity details'**
  String get personalSub;

  /// No description provided for @firstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name *'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name *'**
  String get lastNameLabel;

  /// No description provided for @headline.
  ///
  /// In en, this message translates to:
  /// **'Professional title / headline'**
  String get headline;

  /// No description provided for @headlineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Senior Software Engineer'**
  String get headlineHint;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @whereBased.
  ///
  /// In en, this message translates to:
  /// **'Where are you based?'**
  String get whereBased;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @optionalDemographic.
  ///
  /// In en, this message translates to:
  /// **'Optional demographic information'**
  String get optionalDemographic;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @professionalSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Professional suggestions'**
  String get professionalSuggestions;

  /// No description provided for @tapOptionYouLike.
  ///
  /// In en, this message translates to:
  /// **'Tap the option you like. You can edit it afterwards.'**
  String get tapOptionYouLike;

  /// No description provided for @personaliseThis.
  ///
  /// In en, this message translates to:
  /// **'Personalise this'**
  String get personaliseThis;

  /// No description provided for @useThis.
  ///
  /// In en, this message translates to:
  /// **'Use this'**
  String get useThis;

  /// No description provided for @refineSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Refine suggestion'**
  String get refineSuggestion;

  /// No description provided for @provideDetails.
  ///
  /// In en, this message translates to:
  /// **'Provide a few more details to personalize this objective:'**
  String get provideDetails;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @careerSaved.
  ///
  /// In en, this message translates to:
  /// **'Career objective saved!'**
  String get careerSaved;

  /// No description provided for @careerObjectiveSub.
  ///
  /// In en, this message translates to:
  /// **'A brief summary of your professional goals'**
  String get careerObjectiveSub;

  /// No description provided for @careerHint.
  ///
  /// In en, this message translates to:
  /// **'Write a compelling summary that highlights your skills, experience, and career goals.'**
  String get careerHint;

  /// No description provided for @getSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Get suggestions'**
  String get getSuggestions;

  /// No description provided for @careerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write your career objective or personal summary here...'**
  String get careerPlaceholder;

  /// No description provided for @aiExperienceSuggestions.
  ///
  /// In en, this message translates to:
  /// **'AI experience suggestions'**
  String get aiExperienceSuggestions;

  /// No description provided for @chooseRefinedRole.
  ///
  /// In en, this message translates to:
  /// **'Choose a refined description for your role.'**
  String get chooseRefinedRole;

  /// No description provided for @addWorkExperience.
  ///
  /// In en, this message translates to:
  /// **'Add work experience'**
  String get addWorkExperience;

  /// No description provided for @editWorkExperience.
  ///
  /// In en, this message translates to:
  /// **'Edit work experience'**
  String get editWorkExperience;

  /// No description provided for @jobTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Job title *'**
  String get jobTitleLabel;

  /// No description provided for @companyLabel.
  ///
  /// In en, this message translates to:
  /// **'Company *'**
  String get companyLabel;

  /// No description provided for @startDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date *'**
  String get startDateLabel;

  /// No description provided for @endDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End date *'**
  String get endDateLabel;

  /// No description provided for @currentlyWorkHere.
  ///
  /// In en, this message translates to:
  /// **'I currently work here'**
  String get currentlyWorkHere;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @saveExperience.
  ///
  /// In en, this message translates to:
  /// **'Save experience'**
  String get saveExperience;

  /// No description provided for @deleteExperience.
  ///
  /// In en, this message translates to:
  /// **'Delete experience'**
  String get deleteExperience;

  /// No description provided for @experienceAdded.
  ///
  /// In en, this message translates to:
  /// **'Experience added!'**
  String get experienceAdded;

  /// No description provided for @experienceUpdated.
  ///
  /// In en, this message translates to:
  /// **'Experience updated!'**
  String get experienceUpdated;

  /// No description provided for @experienceRemoved.
  ///
  /// In en, this message translates to:
  /// **'Experience removed!'**
  String get experienceRemoved;

  /// No description provided for @workExperience.
  ///
  /// In en, this message translates to:
  /// **'Work experience'**
  String get workExperience;

  /// No description provided for @workExperienceSub.
  ///
  /// In en, this message translates to:
  /// **'Add your professional work history'**
  String get workExperienceSub;

  /// No description provided for @noExperienceTitle.
  ///
  /// In en, this message translates to:
  /// **'No work experience added yet'**
  String get noExperienceTitle;

  /// No description provided for @noExperienceHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to add your first experience'**
  String get noExperienceHint;

  /// No description provided for @addExperience.
  ///
  /// In en, this message translates to:
  /// **'Add experience'**
  String get addExperience;

  /// No description provided for @aiEducationSuggestions.
  ///
  /// In en, this message translates to:
  /// **'AI education suggestions'**
  String get aiEducationSuggestions;

  /// No description provided for @chooseRefinedEducation.
  ///
  /// In en, this message translates to:
  /// **'Choose a refined description for your education.'**
  String get chooseRefinedEducation;

  /// No description provided for @addEducation.
  ///
  /// In en, this message translates to:
  /// **'Add education'**
  String get addEducation;

  /// No description provided for @editEducation.
  ///
  /// In en, this message translates to:
  /// **'Edit education'**
  String get editEducation;

  /// No description provided for @institutionLabel.
  ///
  /// In en, this message translates to:
  /// **'Institution / school *'**
  String get institutionLabel;

  /// No description provided for @degreeLabel.
  ///
  /// In en, this message translates to:
  /// **'Degree / qualification *'**
  String get degreeLabel;

  /// No description provided for @fieldOfStudy.
  ///
  /// In en, this message translates to:
  /// **'Field of study'**
  String get fieldOfStudy;

  /// No description provided for @educationLevel.
  ///
  /// In en, this message translates to:
  /// **'Education level'**
  String get educationLevel;

  /// No description provided for @startYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Start year *'**
  String get startYearLabel;

  /// No description provided for @endYearLabel.
  ///
  /// In en, this message translates to:
  /// **'End year *'**
  String get endYearLabel;

  /// No description provided for @enterValidYear.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid year'**
  String get enterValidYear;

  /// No description provided for @currentlyStudying.
  ///
  /// In en, this message translates to:
  /// **'Currently studying here'**
  String get currentlyStudying;

  /// No description provided for @mustBeAfterStart.
  ///
  /// In en, this message translates to:
  /// **'Must be after start year'**
  String get mustBeAfterStart;

  /// No description provided for @saveEducation.
  ///
  /// In en, this message translates to:
  /// **'Save education'**
  String get saveEducation;

  /// No description provided for @deleteEducation.
  ///
  /// In en, this message translates to:
  /// **'Delete education'**
  String get deleteEducation;

  /// No description provided for @educationAdded.
  ///
  /// In en, this message translates to:
  /// **'Education added!'**
  String get educationAdded;

  /// No description provided for @educationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Education updated!'**
  String get educationUpdated;

  /// No description provided for @educationRemoved.
  ///
  /// In en, this message translates to:
  /// **'Education removed!'**
  String get educationRemoved;

  /// No description provided for @educationSub.
  ///
  /// In en, this message translates to:
  /// **'Your academic qualifications and training'**
  String get educationSub;

  /// No description provided for @noEducationTitle.
  ///
  /// In en, this message translates to:
  /// **'No education added yet'**
  String get noEducationTitle;

  /// No description provided for @noEducationHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to add your qualifications'**
  String get noEducationHint;

  /// No description provided for @addSkill.
  ///
  /// In en, this message translates to:
  /// **'Add skill'**
  String get addSkill;

  /// No description provided for @editSkill.
  ///
  /// In en, this message translates to:
  /// **'Edit skill'**
  String get editSkill;

  /// No description provided for @skillNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Skill name *'**
  String get skillNameLabel;

  /// No description provided for @skillNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Flutter, Python, Project Management'**
  String get skillNameHint;

  /// No description provided for @proficiencyLevel.
  ///
  /// In en, this message translates to:
  /// **'Proficiency level'**
  String get proficiencyLevel;

  /// No description provided for @saveSkill.
  ///
  /// In en, this message translates to:
  /// **'Save skill'**
  String get saveSkill;

  /// No description provided for @removeSkill.
  ///
  /// In en, this message translates to:
  /// **'Remove skill'**
  String get removeSkill;

  /// No description provided for @deleteSkill.
  ///
  /// In en, this message translates to:
  /// **'Delete skill'**
  String get deleteSkill;

  /// No description provided for @skillAdded.
  ///
  /// In en, this message translates to:
  /// **'Skill added!'**
  String get skillAdded;

  /// No description provided for @skillUpdated.
  ///
  /// In en, this message translates to:
  /// **'Skill updated!'**
  String get skillUpdated;

  /// No description provided for @skillRemoved.
  ///
  /// In en, this message translates to:
  /// **'Skill removed!'**
  String get skillRemoved;

  /// No description provided for @skillsSub.
  ///
  /// In en, this message translates to:
  /// **'Highlight your key professional skills'**
  String get skillsSub;

  /// No description provided for @noSkillsTitle.
  ///
  /// In en, this message translates to:
  /// **'No skills added yet'**
  String get noSkillsTitle;

  /// No description provided for @skillsTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a skill to change it or remove it'**
  String get skillsTapHint;

  /// No description provided for @addLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add language'**
  String get addLanguage;

  /// No description provided for @editLanguage.
  ///
  /// In en, this message translates to:
  /// **'Edit language'**
  String get editLanguage;

  /// No description provided for @languageNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Language *'**
  String get languageNameLabel;

  /// No description provided for @overallLevel.
  ///
  /// In en, this message translates to:
  /// **'Overall level'**
  String get overallLevel;

  /// No description provided for @proficiencyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Proficiency breakdown'**
  String get proficiencyBreakdown;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get listening;

  /// No description provided for @speaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get speaking;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @writing.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get writing;

  /// No description provided for @saveLanguage.
  ///
  /// In en, this message translates to:
  /// **'Save language'**
  String get saveLanguage;

  /// No description provided for @deleteLanguage.
  ///
  /// In en, this message translates to:
  /// **'Delete language'**
  String get deleteLanguage;

  /// No description provided for @languageAdded.
  ///
  /// In en, this message translates to:
  /// **'Language added!'**
  String get languageAdded;

  /// No description provided for @languageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated!'**
  String get languageUpdated;

  /// No description provided for @languageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Language removed!'**
  String get languageRemoved;

  /// No description provided for @languagesSub.
  ///
  /// In en, this message translates to:
  /// **'Languages you speak and your proficiency'**
  String get languagesSub;

  /// No description provided for @noLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'No languages added yet'**
  String get noLanguagesTitle;

  /// No description provided for @addCertificationAward.
  ///
  /// In en, this message translates to:
  /// **'Add certification / award'**
  String get addCertificationAward;

  /// No description provided for @editCertificationAward.
  ///
  /// In en, this message translates to:
  /// **'Edit certification / award'**
  String get editCertificationAward;

  /// No description provided for @awardNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Award / certification name *'**
  String get awardNameLabel;

  /// No description provided for @issuerLabel.
  ///
  /// In en, this message translates to:
  /// **'Issuing organisation *'**
  String get issuerLabel;

  /// No description provided for @dateIssued.
  ///
  /// In en, this message translates to:
  /// **'Date issued'**
  String get dateIssued;

  /// No description provided for @industry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get industry;

  /// No description provided for @currentAttachment.
  ///
  /// In en, this message translates to:
  /// **'Current attachment'**
  String get currentAttachment;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @changeFile.
  ///
  /// In en, this message translates to:
  /// **'Change file'**
  String get changeFile;

  /// No description provided for @deleteAward.
  ///
  /// In en, this message translates to:
  /// **'Delete award'**
  String get deleteAward;

  /// No description provided for @certificationAdded.
  ///
  /// In en, this message translates to:
  /// **'Certification added!'**
  String get certificationAdded;

  /// No description provided for @certificationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Certification updated!'**
  String get certificationUpdated;

  /// No description provided for @certificationRemoved.
  ///
  /// In en, this message translates to:
  /// **'Certification removed!'**
  String get certificationRemoved;

  /// No description provided for @certificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Professional certifications, awards and achievements'**
  String get certificationsSub;

  /// No description provided for @noCertificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No certifications added yet'**
  String get noCertificationsTitle;

  /// No description provided for @noCertificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Add your professional certifications and awards'**
  String get noCertificationsHint;

  /// No description provided for @addCertification.
  ///
  /// In en, this message translates to:
  /// **'Add certification'**
  String get addCertification;

  /// No description provided for @addReferee.
  ///
  /// In en, this message translates to:
  /// **'Add referee'**
  String get addReferee;

  /// No description provided for @editReferee.
  ///
  /// In en, this message translates to:
  /// **'Edit referee'**
  String get editReferee;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name *'**
  String get fullNameLabel;

  /// No description provided for @positionLabel.
  ///
  /// In en, this message translates to:
  /// **'Position / title *'**
  String get positionLabel;

  /// No description provided for @refCompanyLabel.
  ///
  /// In en, this message translates to:
  /// **'Company / organisation *'**
  String get refCompanyLabel;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationship;

  /// No description provided for @relationshipHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Former Manager, Colleague'**
  String get relationshipHint;

  /// No description provided for @saveReferee.
  ///
  /// In en, this message translates to:
  /// **'Save referee'**
  String get saveReferee;

  /// No description provided for @deleteReferee.
  ///
  /// In en, this message translates to:
  /// **'Delete referee'**
  String get deleteReferee;

  /// No description provided for @refereeAdded.
  ///
  /// In en, this message translates to:
  /// **'Referee added!'**
  String get refereeAdded;

  /// No description provided for @refereeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Referee updated!'**
  String get refereeUpdated;

  /// No description provided for @refereeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Referee removed!'**
  String get refereeRemoved;

  /// No description provided for @refereesSub.
  ///
  /// In en, this message translates to:
  /// **'Professional references who can vouch for you'**
  String get refereesSub;

  /// No description provided for @noRefereesTitle.
  ///
  /// In en, this message translates to:
  /// **'No referees added yet'**
  String get noRefereesTitle;

  /// No description provided for @noRefereesHint.
  ///
  /// In en, this message translates to:
  /// **'Add professional references who can vouch for your work'**
  String get noRefereesHint;

  /// No description provided for @doneViewProfile.
  ///
  /// In en, this message translates to:
  /// **'Done – view profile'**
  String get doneViewProfile;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @errorLoadingResume.
  ///
  /// In en, this message translates to:
  /// **'Error loading resume'**
  String get errorLoadingResume;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @changeTheme.
  ///
  /// In en, this message translates to:
  /// **'Change theme'**
  String get changeTheme;

  /// No description provided for @chooseCvTheme.
  ///
  /// In en, this message translates to:
  /// **'Choose CV theme'**
  String get chooseCvTheme;

  /// No description provided for @noInternetCheck.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network settings and try again.'**
  String get noInternetCheck;

  /// No description provided for @authTokenMissing.
  ///
  /// In en, this message translates to:
  /// **'Authentication token not found. Please log in again.'**
  String get authTokenMissing;

  /// No description provided for @resumeNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error: Unable to connect to server. Please check your internet connection.'**
  String get resumeNetworkError;

  /// No description provided for @resumeTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out. The server is taking too long to respond.'**
  String get resumeTimeout;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Authentication error: Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied: You do not have permission to view this resume.'**
  String get accessDenied;

  /// No description provided for @resumeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Resume not found: The requested resume does not exist.'**
  String get resumeNotFound;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server error: Something went wrong on our servers. Please try again later.'**
  String get serverError;

  /// No description provided for @checkingResumeStatus.
  ///
  /// In en, this message translates to:
  /// **'Checking resume status...'**
  String get checkingResumeStatus;

  /// No description provided for @couldNotCheckStatus.
  ///
  /// In en, this message translates to:
  /// **'Could not check resume status. Please try again.'**
  String get couldNotCheckStatus;

  /// No description provided for @preparingPdf.
  ///
  /// In en, this message translates to:
  /// **'Preparing your resume PDF...'**
  String get preparingPdf;

  /// No description provided for @pdfTakingLong.
  ///
  /// In en, this message translates to:
  /// **'Resume preparation is taking longer than expected. Please try again in a moment.'**
  String get pdfTakingLong;

  /// No description provided for @downloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Resume download started'**
  String get downloadStarted;

  /// No description provided for @couldNotStartDownload.
  ///
  /// In en, this message translates to:
  /// **'Could not start download. Please try again later.'**
  String get couldNotStartDownload;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(int current, int total);

  /// No description provided for @fetchSuggestionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch suggestions: {error}'**
  String fetchSuggestionsFailed(String error);

  /// No description provided for @completeTemplateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to complete template: {error}'**
  String completeTemplateFailed(String error);

  /// No description provided for @aiFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch AI suggestions: {error}'**
  String aiFetchFailed(String error);

  /// No description provided for @ratingOutOf.
  ///
  /// In en, this message translates to:
  /// **'Rating: {rating} / 5'**
  String ratingOutOf(int rating);

  /// No description provided for @themesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} themes'**
  String themesCount(int count);

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @attachmentOptional.
  ///
  /// In en, this message translates to:
  /// **'Attachment (optional)'**
  String get attachmentOptional;

  /// No description provided for @certificationsAndAwards.
  ///
  /// In en, this message translates to:
  /// **'Certifications & awards'**
  String get certificationsAndAwards;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & continue'**
  String get saveAndContinue;

  /// No description provided for @aiSuggestions.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions'**
  String get aiSuggestions;

  /// No description provided for @achievementsDescription.
  ///
  /// In en, this message translates to:
  /// **'Achievements / description'**
  String get achievementsDescription;

  /// No description provided for @languageNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. English, French, Swahili'**
  String get languageNameHint;

  /// No description provided for @removeNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\"?'**
  String removeNamed(String name);

  /// No description provided for @optionNumber.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String optionNumber(int n);

  /// No description provided for @removeEducationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{degree}\" from {institution}?'**
  String removeEducationConfirm(String degree, String institution);

  /// No description provided for @removeExperienceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" at {company}?'**
  String removeExperienceConfirm(String title, String company);

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerButton;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPasswordQ.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordQ;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to find and apply for jobs'**
  String get signInSubtitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @forgotInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive password reset instructions'**
  String get forgotInstructions;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @rememberPasswordQ.
  ///
  /// In en, this message translates to:
  /// **'Remember your password?'**
  String get rememberPasswordQ;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get couldNotOpenLink;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @registerSub.
  ///
  /// In en, this message translates to:
  /// **'Find and apply for jobs faster. It takes about a minute.'**
  String get registerSub;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @pleaseEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterName;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @tooWeak.
  ///
  /// In en, this message translates to:
  /// **'Too weak'**
  String get tooWeak;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @strong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strong;

  /// No description provided for @almostThere.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get almostThere;

  /// No description provided for @addPhoneChoosePassword.
  ///
  /// In en, this message translates to:
  /// **'Add your phone number and choose a password.'**
  String get addPhoneChoosePassword;

  /// No description provided for @employersUseThis.
  ///
  /// In en, this message translates to:
  /// **'Employers use this to reach you.'**
  String get employersUseThis;

  /// No description provided for @pleaseEnterPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get pleaseEnterPhone;

  /// No description provided for @numberTooShort.
  ///
  /// In en, this message translates to:
  /// **'That number looks too short'**
  String get numberTooShort;

  /// No description provided for @pleaseChoosePassword.
  ///
  /// In en, this message translates to:
  /// **'Please choose a password'**
  String get pleaseChoosePassword;

  /// No description provided for @useAtLeast8.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get useAtLeast8;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @termsPrefix.
  ///
  /// In en, this message translates to:
  /// **'By creating an account you agree to our '**
  String get termsPrefix;

  /// No description provided for @termsWord.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsWord;

  /// No description provided for @termsAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get termsAnd;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @welcomeToAjiriwa.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Ajiriwa'**
  String get welcomeToAjiriwa;

  /// No description provided for @cvChoiceIntro.
  ///
  /// In en, this message translates to:
  /// **'Employers find you through your CV. Choose how you would like to add yours.'**
  String get cvChoiceIntro;

  /// No description provided for @uploadMyCv.
  ///
  /// In en, this message translates to:
  /// **'Upload my CV'**
  String get uploadMyCv;

  /// No description provided for @uploadDescription.
  ///
  /// In en, this message translates to:
  /// **'We read it and fill in your profile for you. You can review everything afterwards.'**
  String get uploadDescription;

  /// No description provided for @fastestBadge.
  ///
  /// In en, this message translates to:
  /// **'Fastest · about 1 minute'**
  String get fastestBadge;

  /// No description provided for @fillMyself.
  ///
  /// In en, this message translates to:
  /// **'I\'ll fill it in myself'**
  String get fillMyself;

  /// No description provided for @fillDescription.
  ///
  /// In en, this message translates to:
  /// **'Answer a few simple questions, one section at a time.'**
  String get fillDescription;

  /// No description provided for @about5Minutes.
  ///
  /// In en, this message translates to:
  /// **'About 5 minutes'**
  String get about5Minutes;

  /// No description provided for @cvPrivate.
  ///
  /// In en, this message translates to:
  /// **'Your CV is private until you apply. You can change anything later.'**
  String get cvPrivate;

  /// No description provided for @allSet.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get allSet;

  /// No description provided for @cvReadSuccess.
  ///
  /// In en, this message translates to:
  /// **'We read your CV and filled in your profile. Take a quick look, then start finding jobs.'**
  String get cvReadSuccess;

  /// No description provided for @addMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'Add more details in your profile to increase your chances of being found by employers.'**
  String get addMoreDetails;

  /// No description provided for @reviewEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Review & edit profile'**
  String get reviewEditProfile;

  /// No description provided for @uploadYourCv.
  ///
  /// In en, this message translates to:
  /// **'Upload your CV'**
  String get uploadYourCv;

  /// No description provided for @readItFills.
  ///
  /// In en, this message translates to:
  /// **'We\'ll read it and fill in your profile. It only takes a moment.'**
  String get readItFills;

  /// No description provided for @supportedFormats.
  ///
  /// In en, this message translates to:
  /// **'Supported formats: PDF, DOC, DOCX (max 10 MB)'**
  String get supportedFormats;

  /// No description provided for @readingCv.
  ///
  /// In en, this message translates to:
  /// **'Reading your CV…'**
  String get readingCv;

  /// No description provided for @tapToChooseCv.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose your CV'**
  String get tapToChooseCv;

  /// No description provided for @leavePayment.
  ///
  /// In en, this message translates to:
  /// **'Leave payment?'**
  String get leavePayment;

  /// No description provided for @alreadyPaidNote.
  ///
  /// In en, this message translates to:
  /// **'If you\'ve already paid, it will still be applied to your account.'**
  String get alreadyPaidNote;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @securePayment.
  ///
  /// In en, this message translates to:
  /// **'Secure payment'**
  String get securePayment;

  /// No description provided for @paymentStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting your payment…'**
  String get paymentStarting;

  /// No description provided for @paymentFailedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'The payment could not be completed. Please try again.'**
  String get paymentFailedTryAgain;

  /// No description provided for @payingFromBalance.
  ///
  /// In en, this message translates to:
  /// **'Paying from your balance…'**
  String get payingFromBalance;

  /// No description provided for @balanceNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your balance payment was not confirmed.'**
  String get balanceNotConfirmed;

  /// No description provided for @openingSecurePage.
  ///
  /// In en, this message translates to:
  /// **'Opening the secure payment page…'**
  String get openingSecurePage;

  /// No description provided for @paymentPageCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'The payment page could not be opened.'**
  String get paymentPageCouldNotOpen;

  /// No description provided for @enterMpesaNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your M-Pesa phone number, for example 0712 345 678.'**
  String get enterMpesaNumber;

  /// No description provided for @checkPhonePin.
  ///
  /// In en, this message translates to:
  /// **'Check your phone and enter your M-Pesa PIN…'**
  String get checkPhonePin;

  /// No description provided for @paymentNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The payment was not confirmed.'**
  String get paymentNotConfirmed;

  /// No description provided for @checkingPayment.
  ///
  /// In en, this message translates to:
  /// **'Checking your payment…'**
  String get checkingPayment;

  /// No description provided for @getPaymentPrompt.
  ///
  /// In en, this message translates to:
  /// **'Get a payment prompt on your phone'**
  String get getPaymentPrompt;

  /// No description provided for @cardOrMobileMoney.
  ///
  /// In en, this message translates to:
  /// **'Card or other mobile money'**
  String get cardOrMobileMoney;

  /// No description provided for @cardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visa, Mastercard and other mobile money services'**
  String get cardSubtitle;

  /// No description provided for @ajiriwaBalance.
  ///
  /// In en, this message translates to:
  /// **'Ajiriwa balance'**
  String get ajiriwaBalance;

  /// No description provided for @sendRequestToNumber.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a payment request to this number.'**
  String get sendRequestToNumber;

  /// No description provided for @chooseAnotherWay.
  ///
  /// In en, this message translates to:
  /// **'Choose another way to pay'**
  String get chooseAnotherWay;

  /// No description provided for @notHeardBack.
  ///
  /// In en, this message translates to:
  /// **'We haven\'t heard back yet. If you entered your PIN, your payment will be applied in a moment.'**
  String get notHeardBack;

  /// No description provided for @paymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get paymentReceived;

  /// No description provided for @payOnceForJob.
  ///
  /// In en, this message translates to:
  /// **'Pay once for this job. No subscription needed.'**
  String get payOnceForJob;

  /// No description provided for @payOnce.
  ///
  /// In en, this message translates to:
  /// **'Pay once. No subscription needed.'**
  String get payOnce;

  /// No description provided for @upgradeOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Upgrade on the website'**
  String get upgradeOnWebsite;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @notIncluded.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t included in your current plan.'**
  String get notIncluded;

  /// No description provided for @notIncludedPayOnce.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t included in your current plan. You can pay for just this one use, or get a plan.'**
  String get notIncludedPayOnce;

  /// No description provided for @seeSubscriptionPlans.
  ///
  /// In en, this message translates to:
  /// **'See subscription plans'**
  String get seeSubscriptionPlans;

  /// No description provided for @couldntOpenWebsite.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the website.'**
  String get couldntOpenWebsite;

  /// No description provided for @featureCvOptimization.
  ///
  /// In en, this message translates to:
  /// **'CV optimization'**
  String get featureCvOptimization;

  /// No description provided for @featureAiCoverLetters.
  ///
  /// In en, this message translates to:
  /// **'AI cover letters'**
  String get featureAiCoverLetters;

  /// No description provided for @featureAnalysis.
  ///
  /// In en, this message translates to:
  /// **'application analysis'**
  String get featureAnalysis;

  /// No description provided for @subscriptionPlans.
  ///
  /// In en, this message translates to:
  /// **'Subscription plans'**
  String get subscriptionPlans;

  /// No description provided for @billedMonthly.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly'**
  String get billedMonthly;

  /// No description provided for @unlockPremium.
  ///
  /// In en, this message translates to:
  /// **'Unlock premium features'**
  String get unlockPremium;

  /// No description provided for @premiumHint.
  ///
  /// In en, this message translates to:
  /// **'Get unlimited CV optimizations, AI cover letters, and more with a premium plan.'**
  String get premiumHint;

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment successful!'**
  String get paymentSuccessful;

  /// No description provided for @subscriptionActivated.
  ///
  /// In en, this message translates to:
  /// **'Your subscription has been activated.'**
  String get subscriptionActivated;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending'**
  String get paymentPending;

  /// No description provided for @loadingSecurePayment.
  ///
  /// In en, this message translates to:
  /// **'Loading secure payment...'**
  String get loadingSecurePayment;

  /// No description provided for @exitPayment.
  ///
  /// In en, this message translates to:
  /// **'Exit payment?'**
  String get exitPayment;

  /// No description provided for @exitPaymentMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit? Your payment may not be completed.'**
  String get exitPaymentMessage;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @optimizationStarted.
  ///
  /// In en, this message translates to:
  /// **'Optimization started! This may take ~30 seconds.'**
  String get optimizationStarted;

  /// No description provided for @tailorHero.
  ///
  /// In en, this message translates to:
  /// **'Tailor your CV to match job requirements'**
  String get tailorHero;

  /// No description provided for @refinementHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: Add refinement instructions...'**
  String get refinementHint;

  /// No description provided for @optimizeMyCv.
  ///
  /// In en, this message translates to:
  /// **'Optimize My CV for this Job'**
  String get optimizeMyCv;

  /// No description provided for @generatePdf.
  ///
  /// In en, this message translates to:
  /// **'Generate PDF'**
  String get generatePdf;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get statusProcessing;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @deleteOptimization.
  ///
  /// In en, this message translates to:
  /// **'Delete optimization'**
  String get deleteOptimization;

  /// No description provided for @deleteOptimizationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this CV optimization?'**
  String get deleteOptimizationConfirm;

  /// No description provided for @cvEmptyForJob.
  ///
  /// In en, this message translates to:
  /// **'Your tailored CVs for this job will appear here.'**
  String get cvEmptyForJob;

  /// No description provided for @cvEmptyGeneral.
  ///
  /// In en, this message translates to:
  /// **'Open a job and tap \"Optimize CV for this Job\" to tailor your CV to it.'**
  String get cvEmptyGeneral;

  /// No description provided for @optimizedReady.
  ///
  /// In en, this message translates to:
  /// **'Your optimized CV is ready!'**
  String get optimizedReady;

  /// No description provided for @tapToOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Tap below to open the PDF'**
  String get tapToOpenPdf;

  /// No description provided for @openPdf.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get openPdf;

  /// No description provided for @aiOptimizing.
  ///
  /// In en, this message translates to:
  /// **'AI is optimizing your CV...'**
  String get aiOptimizing;

  /// No description provided for @applicationWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Application withdrawn successfully'**
  String get applicationWithdrawn;

  /// No description provided for @applicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Application details'**
  String get applicationDetails;

  /// No description provided for @couldntLoadApplication.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this application'**
  String get couldntLoadApplication;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @applicationStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Application status'**
  String get applicationStatusTitle;

  /// No description provided for @draftSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get draftSavedLabel;

  /// No description provided for @appliedOnShort.
  ///
  /// In en, this message translates to:
  /// **'Applied on'**
  String get appliedOnShort;

  /// No description provided for @coverLetter.
  ///
  /// In en, this message translates to:
  /// **'Cover letter'**
  String get coverLetter;

  /// No description provided for @attachedDocuments.
  ///
  /// In en, this message translates to:
  /// **'Attached documents'**
  String get attachedDocuments;

  /// No description provided for @statusHistory.
  ///
  /// In en, this message translates to:
  /// **'Status history'**
  String get statusHistory;

  /// No description provided for @processingDots.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processingDots;

  /// No description provided for @withdrawApplication.
  ///
  /// In en, this message translates to:
  /// **'Withdraw application'**
  String get withdrawApplication;

  /// No description provided for @interviewFaceToFace.
  ///
  /// In en, this message translates to:
  /// **'Face to face'**
  String get interviewFaceToFace;

  /// No description provided for @interviewTelephone.
  ///
  /// In en, this message translates to:
  /// **'Telephone'**
  String get interviewTelephone;

  /// No description provided for @interviewVirtual.
  ///
  /// In en, this message translates to:
  /// **'Virtual'**
  String get interviewVirtual;

  /// No description provided for @interview.
  ///
  /// In en, this message translates to:
  /// **'Interview'**
  String get interview;

  /// No description provided for @interviewScheduled.
  ///
  /// In en, this message translates to:
  /// **'Interview scheduled'**
  String get interviewScheduled;

  /// No description provided for @virtualMeetingLink.
  ///
  /// In en, this message translates to:
  /// **'Virtual meeting link available'**
  String get virtualMeetingLink;

  /// No description provided for @preparationTips.
  ///
  /// In en, this message translates to:
  /// **'Preparation tips'**
  String get preparationTips;

  /// No description provided for @likelyQuestions.
  ///
  /// In en, this message translates to:
  /// **'Likely questions'**
  String get likelyQuestions;

  /// No description provided for @questionsToAsk.
  ///
  /// In en, this message translates to:
  /// **'Questions to ask'**
  String get questionsToAsk;

  /// No description provided for @refreshTips.
  ///
  /// In en, this message translates to:
  /// **'Refresh tips'**
  String get refreshTips;

  /// No description provided for @generatingTips.
  ///
  /// In en, this message translates to:
  /// **'Generating personalised tips...'**
  String get generatingTips;

  /// No description provided for @tipsIntro.
  ///
  /// In en, this message translates to:
  /// **'Get AI-powered tips, likely interview questions, and smart questions to ask the interviewer.'**
  String get tipsIntro;

  /// No description provided for @generatePrepTips.
  ///
  /// In en, this message translates to:
  /// **'Generate prep tips'**
  String get generatePrepTips;

  /// No description provided for @withdrawConfirm.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this application? It will be removed from your applications and cannot be undone. If the employer already got it by email, we cannot take that email back.'**
  String get withdrawConfirm;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @finishBeforeCloses.
  ///
  /// In en, this message translates to:
  /// **'Finish and submit before the job closes.'**
  String get finishBeforeCloses;

  /// No description provided for @jobClosedDraft.
  ///
  /// In en, this message translates to:
  /// **'This job has closed, so this draft can no longer be submitted.'**
  String get jobClosedDraft;

  /// No description provided for @continueApplicationLong.
  ///
  /// In en, this message translates to:
  /// **'Continue application'**
  String get continueApplicationLong;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @jobDetailsNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Error: Job details not loaded'**
  String get jobDetailsNotLoaded;

  /// No description provided for @jobDetailsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Error: Job details not available'**
  String get jobDetailsNotAvailable;

  /// No description provided for @applicationUrlMissing.
  ///
  /// In en, this message translates to:
  /// **'Error: Application URL not available'**
  String get applicationUrlMissing;

  /// No description provided for @jobApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Job application'**
  String get jobApplicationTitle;

  /// No description provided for @applicationInstructions.
  ///
  /// In en, this message translates to:
  /// **'Application instructions'**
  String get applicationInstructions;

  /// No description provided for @followedInstructions.
  ///
  /// In en, this message translates to:
  /// **'I followed the instructions'**
  String get followedInstructions;

  /// No description provided for @appliedViaInstructions.
  ///
  /// In en, this message translates to:
  /// **'Applied via instructions'**
  String get appliedViaInstructions;

  /// No description provided for @invalidJobId.
  ///
  /// In en, this message translates to:
  /// **'Error: invalid job ID'**
  String get invalidJobId;

  /// No description provided for @applicationEmailMissing.
  ///
  /// In en, this message translates to:
  /// **'Error: Application email not available'**
  String get applicationEmailMissing;

  /// No description provided for @applicationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application submitted'**
  String get applicationSubmitted;

  /// No description provided for @applicationSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your application has been submitted successfully.'**
  String get applicationSubmittedSuccess;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @failedToLoadPage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load webpage'**
  String get failedToLoadPage;

  /// No description provided for @didYouApply.
  ///
  /// In en, this message translates to:
  /// **'Did you apply?'**
  String get didYouApply;

  /// No description provided for @didYouCompleteExternal.
  ///
  /// In en, this message translates to:
  /// **'Did you complete the application on the external website?'**
  String get didYouCompleteExternal;

  /// No description provided for @noIDidnt.
  ///
  /// In en, this message translates to:
  /// **'No, I didn\'t'**
  String get noIDidnt;

  /// No description provided for @yesIApplied.
  ///
  /// In en, this message translates to:
  /// **'Yes, I applied'**
  String get yesIApplied;

  /// No description provided for @niceToMeetYou.
  ///
  /// In en, this message translates to:
  /// **'Nice to meet you, {name}'**
  String niceToMeetYou(String name);

  /// No description provided for @welcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeName(String name);

  /// No description provided for @balanceAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available: {amount}'**
  String balanceAvailable(String amount);

  /// No description provided for @balanceNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough: you have {amount}'**
  String balanceNotEnough(String amount);

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payAmount(String amount);

  /// No description provided for @payAmountOnce.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} once'**
  String payAmountOnce(String amount);

  /// No description provided for @unlockFeature.
  ///
  /// In en, this message translates to:
  /// **'Unlock {feature}'**
  String unlockFeature(String feature);

  /// No description provided for @featureNotSwitchedOn.
  ///
  /// In en, this message translates to:
  /// **'{feature} isn\'t switched on for your account.'**
  String featureNotSwitchedOn(String feature);

  /// No description provided for @subscribeTo.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to {plan}'**
  String subscribeTo(String plan);

  /// No description provided for @paymentStatusLater.
  ///
  /// In en, this message translates to:
  /// **'Your payment status: {status}. Please check back later.'**
  String paymentStatusLater(String status);

  /// No description provided for @optimizedCvVersion.
  ///
  /// In en, this message translates to:
  /// **'Optimized CV v{version}'**
  String optimizedCvVersion(int version);

  /// No description provided for @cannotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Cannot open {name}'**
  String cannotOpenFile(String name);

  /// No description provided for @openUntil.
  ///
  /// In en, this message translates to:
  /// **'Open until {date}'**
  String openUntil(String date);

  /// No description provided for @fromAmount.
  ///
  /// In en, this message translates to:
  /// **'From {amount}'**
  String fromAmount(String amount);

  /// No description provided for @upToAmount.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String upToAmount(String amount);

  /// No description provided for @couldNotLaunch.
  ///
  /// In en, this message translates to:
  /// **'Could not launch {url}'**
  String couldNotLaunch(String url);

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get uploading;

  /// No description provided for @processingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get processingEllipsis;

  /// No description provided for @aboutAjiriwaText.
  ///
  /// In en, this message translates to:
  /// **'Ajiriwa is a job board platform connecting job seekers with employers across Africa.'**
  String get aboutAjiriwaText;

  /// No description provided for @profilePercentComplete.
  ///
  /// In en, this message translates to:
  /// **'Your profile is {percent}% complete'**
  String profilePercentComplete(int percent);

  /// No description provided for @couldNotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String couldNotOpenUrl(String url);

  /// No description provided for @statusLine.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusLine(String status);

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get errServer;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error'**
  String get errNetwork;

  /// No description provided for @errCache.
  ///
  /// In en, this message translates to:
  /// **'Cache error'**
  String get errCache;

  /// No description provided for @errAuth.
  ///
  /// In en, this message translates to:
  /// **'Authentication error'**
  String get errAuth;

  /// No description provided for @errNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errNoInternet;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timeout'**
  String get errTimeout;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get errNotFound;

  /// No description provided for @errBadRequest.
  ///
  /// In en, this message translates to:
  /// **'Bad request'**
  String get errBadRequest;

  /// No description provided for @errValidation.
  ///
  /// In en, this message translates to:
  /// **'Validation failed'**
  String get errValidation;

  /// No description provided for @errPaymentRequired.
  ///
  /// In en, this message translates to:
  /// **'Payment required'**
  String get errPaymentRequired;

  /// No description provided for @errUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get errUnexpected;

  /// No description provided for @myInterviews.
  ///
  /// In en, this message translates to:
  /// **'My interviews'**
  String get myInterviews;

  /// No description provided for @interviewsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get interviewsUpcoming;

  /// No description provided for @interviewsAwaitingDetails.
  ///
  /// In en, this message translates to:
  /// **'Waiting for details'**
  String get interviewsAwaitingDetails;

  /// No description provided for @interviewsPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get interviewsPast;

  /// No description provided for @noInterviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'No interviews yet'**
  String get noInterviewsTitle;

  /// No description provided for @noInterviewsMessage.
  ///
  /// In en, this message translates to:
  /// **'When an employer invites you to an interview, it will show up here.'**
  String get noInterviewsMessage;

  /// No description provided for @interviewToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get interviewToday;

  /// No description provided for @interviewTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get interviewTomorrow;

  /// No description provided for @interviewConfirmAttend.
  ///
  /// In en, this message translates to:
  /// **'Confirm I\'ll attend'**
  String get interviewConfirmAttend;

  /// No description provided for @interviewConfirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming…'**
  String get interviewConfirming;

  /// No description provided for @interviewConfirmed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve confirmed you\'ll attend'**
  String get interviewConfirmed;

  /// No description provided for @interviewPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get interviewPrepare;

  /// No description provided for @interviewPrepTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare for your interview'**
  String get interviewPrepTitle;

  /// No description provided for @interviewPrepMaking.
  ///
  /// In en, this message translates to:
  /// **'Making your preparation tips…'**
  String get interviewPrepMaking;

  /// No description provided for @interviewPrepTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get interviewPrepTips;

  /// No description provided for @interviewPrepLikely.
  ///
  /// In en, this message translates to:
  /// **'Questions they may ask'**
  String get interviewPrepLikely;

  /// No description provided for @interviewPrepAsk.
  ///
  /// In en, this message translates to:
  /// **'Questions you can ask'**
  String get interviewPrepAsk;

  /// No description provided for @interviewPrepRefresh.
  ///
  /// In en, this message translates to:
  /// **'Make new tips'**
  String get interviewPrepRefresh;

  /// No description provided for @interviewJoin.
  ///
  /// In en, this message translates to:
  /// **'Join meeting'**
  String get interviewJoin;

  /// No description provided for @interviewTypeFaceToFace.
  ///
  /// In en, this message translates to:
  /// **'Face to face'**
  String get interviewTypeFaceToFace;

  /// No description provided for @interviewTypePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get interviewTypePhone;

  /// No description provided for @interviewTypeVirtual.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get interviewTypeVirtual;

  /// No description provided for @interviewDateFromEmail.
  ///
  /// In en, this message translates to:
  /// **'Date read from the employer\'s email. Place or link not confirmed on Ajiriwa.'**
  String get interviewDateFromEmail;

  /// No description provided for @interviewDetailsPending.
  ///
  /// In en, this message translates to:
  /// **'Invited. The employer hasn\'t sent a date yet.'**
  String get interviewDetailsPending;

  /// No description provided for @interviewSelfReported.
  ///
  /// In en, this message translates to:
  /// **'You told us you were invited. We have no date from the employer.'**
  String get interviewSelfReported;

  /// No description provided for @interviewViewApplication.
  ///
  /// In en, this message translates to:
  /// **'View application'**
  String get interviewViewApplication;

  /// No description provided for @interviewInDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String interviewInDays(int days);

  /// No description provided for @sortedForYou.
  ///
  /// In en, this message translates to:
  /// **'Most relevant to you first'**
  String get sortedForYou;

  /// No description provided for @signInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInToContinue;

  /// No description provided for @signInToContinueMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a free account or sign in to apply for jobs, save them and set alerts.'**
  String get signInToContinueMessage;

  /// No description provided for @browseWithoutSignIn.
  ///
  /// In en, this message translates to:
  /// **'Browse jobs without signing in'**
  String get browseWithoutSignIn;

  /// No description provided for @signInToApply.
  ///
  /// In en, this message translates to:
  /// **'Sign in to apply'**
  String get signInToApply;

  /// No description provided for @makeCvForMe.
  ///
  /// In en, this message translates to:
  /// **'Make my CV for me'**
  String get makeCvForMe;

  /// No description provided for @makeCvDescription.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about yourself and we\'ll write a professional CV for you.'**
  String get makeCvDescription;

  /// No description provided for @cvaStepAbout.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get cvaStepAbout;

  /// No description provided for @cvaStepWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get cvaStepWork;

  /// No description provided for @cvaStepStudy.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get cvaStepStudy;

  /// No description provided for @cvaStepSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get cvaStepSkills;

  /// No description provided for @cvaFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get cvaFirstName;

  /// No description provided for @cvaLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get cvaLastName;

  /// No description provided for @cvaPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get cvaPhone;

  /// No description provided for @cvaEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get cvaEmail;

  /// No description provided for @cvaLocation.
  ///
  /// In en, this message translates to:
  /// **'Where you live'**
  String get cvaLocation;

  /// No description provided for @cvaJobTitle.
  ///
  /// In en, this message translates to:
  /// **'The job you do or want'**
  String get cvaJobTitle;

  /// No description provided for @cvaJobTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Accountant'**
  String get cvaJobTitleHint;

  /// No description provided for @cvaObjective.
  ///
  /// In en, this message translates to:
  /// **'What kind of job are you looking for?'**
  String get cvaObjective;

  /// No description provided for @cvaObjectiveHint.
  ///
  /// In en, this message translates to:
  /// **'One or two sentences are enough'**
  String get cvaObjectiveHint;

  /// No description provided for @cvaWorkIntro.
  ///
  /// In en, this message translates to:
  /// **'Add the jobs you have done, newest first. No experience yet? Skip this step.'**
  String get cvaWorkIntro;

  /// No description provided for @cvaCompany.
  ///
  /// In en, this message translates to:
  /// **'Employer'**
  String get cvaCompany;

  /// No description provided for @cvaRole.
  ///
  /// In en, this message translates to:
  /// **'Your job title'**
  String get cvaRole;

  /// No description provided for @cvaStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get cvaStarted;

  /// No description provided for @cvaStartedHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. March 2021'**
  String get cvaStartedHint;

  /// No description provided for @cvaEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get cvaEnded;

  /// No description provided for @cvaStillWorking.
  ///
  /// In en, this message translates to:
  /// **'I still work here'**
  String get cvaStillWorking;

  /// No description provided for @cvaDidWhat.
  ///
  /// In en, this message translates to:
  /// **'What did you do there?'**
  String get cvaDidWhat;

  /// No description provided for @cvaDidWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Write it simply. We\'ll make it sound professional.'**
  String get cvaDidWhatHint;

  /// No description provided for @cvaAddJob.
  ///
  /// In en, this message translates to:
  /// **'Add a job'**
  String get cvaAddJob;

  /// No description provided for @cvaStudyIntro.
  ///
  /// In en, this message translates to:
  /// **'Add your schools and training, latest first.'**
  String get cvaStudyIntro;

  /// No description provided for @cvaSchool.
  ///
  /// In en, this message translates to:
  /// **'School or college'**
  String get cvaSchool;

  /// No description provided for @cvaQualification.
  ///
  /// In en, this message translates to:
  /// **'What you studied'**
  String get cvaQualification;

  /// No description provided for @cvaQualificationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Diploma in Accounting'**
  String get cvaQualificationHint;

  /// No description provided for @cvaYearDone.
  ///
  /// In en, this message translates to:
  /// **'Year finished'**
  String get cvaYearDone;

  /// No description provided for @cvaStillStudying.
  ///
  /// In en, this message translates to:
  /// **'I\'m still studying'**
  String get cvaStillStudying;

  /// No description provided for @cvaAddSchool.
  ///
  /// In en, this message translates to:
  /// **'Add education'**
  String get cvaAddSchool;

  /// No description provided for @cvaSkillsIntro.
  ///
  /// In en, this message translates to:
  /// **'Type a skill or language and tap Add.'**
  String get cvaSkillsIntro;

  /// No description provided for @cvaSkillsLabel.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get cvaSkillsLabel;

  /// No description provided for @cvaLanguagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages you speak'**
  String get cvaLanguagesLabel;

  /// No description provided for @cvaAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get cvaAdd;

  /// No description provided for @cvaRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cvaRemove;

  /// No description provided for @cvaNeedName.
  ///
  /// In en, this message translates to:
  /// **'Please add your first and last name.'**
  String get cvaNeedName;

  /// No description provided for @cvaNeedSomething.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself, or add a job, school or skill, so we have something to write about.'**
  String get cvaNeedSomething;

  /// No description provided for @cvaNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get cvaNext;

  /// No description provided for @cvaBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get cvaBack;

  /// No description provided for @cvaWriteMyCv.
  ///
  /// In en, this message translates to:
  /// **'Write my CV'**
  String get cvaWriteMyCv;

  /// No description provided for @cvaWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing your CV…'**
  String get cvaWriting;

  /// No description provided for @cvaWritingWait.
  ///
  /// In en, this message translates to:
  /// **'This can take up to a minute.'**
  String get cvaWritingWait;

  /// No description provided for @cvaQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'A few quick questions'**
  String get cvaQuestionsTitle;

  /// No description provided for @cvaQuestionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Your answers will make your CV stronger.'**
  String get cvaQuestionsIntro;

  /// No description provided for @cvaYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get cvaYourAnswer;

  /// No description provided for @cvaSendAnswers.
  ///
  /// In en, this message translates to:
  /// **'Update my CV'**
  String get cvaSendAnswers;

  /// No description provided for @cvaSkipQuestions.
  ///
  /// In en, this message translates to:
  /// **'Skip the questions'**
  String get cvaSkipQuestions;

  /// No description provided for @cvaReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your CV is ready'**
  String get cvaReadyTitle;

  /// No description provided for @cvaReadyIntro.
  ///
  /// In en, this message translates to:
  /// **'Read it through. You can change anything later in your profile.'**
  String get cvaReadyIntro;

  /// No description provided for @cvaSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get cvaSummary;

  /// No description provided for @cvaWorkHeading.
  ///
  /// In en, this message translates to:
  /// **'Work experience'**
  String get cvaWorkHeading;

  /// No description provided for @cvaEducationHeading.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get cvaEducationHeading;

  /// No description provided for @cvaSaveToProfile.
  ///
  /// In en, this message translates to:
  /// **'Save to my profile'**
  String get cvaSaveToProfile;

  /// No description provided for @cvaStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get cvaStartOver;

  /// No description provided for @cvaSaved.
  ///
  /// In en, this message translates to:
  /// **'Your CV is saved to your profile.'**
  String get cvaSaved;

  /// No description provided for @cvaSavedDraft.
  ///
  /// In en, this message translates to:
  /// **'Your CV is saved as a draft. Choose a plan to unlock it and apply with it.'**
  String get cvaSavedDraft;

  /// No description provided for @cvaChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get cvaChoosePlan;

  /// No description provided for @cvaGoToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Go to my dashboard'**
  String get cvaGoToDashboard;

  /// No description provided for @cvaSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your CV. Please try again.'**
  String get cvaSaveFailed;

  /// No description provided for @cvaBuildFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t write your CV just now. Please try again.'**
  String get cvaBuildFailed;

  /// No description provided for @makeCvBadge.
  ///
  /// In en, this message translates to:
  /// **'We write it for you'**
  String get makeCvBadge;

  /// No description provided for @myAssessments.
  ///
  /// In en, this message translates to:
  /// **'My assessments'**
  String get myAssessments;

  /// No description provided for @assessmentsToDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get assessmentsToDo;

  /// No description provided for @assessmentsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get assessmentsDone;

  /// No description provided for @assessmentsMissed.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get assessmentsMissed;

  /// No description provided for @noAssessmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'No assessments yet'**
  String get noAssessmentsTitle;

  /// No description provided for @noAssessmentsMessage.
  ///
  /// In en, this message translates to:
  /// **'When an employer sends you a timed assessment, it will show up here.'**
  String get noAssessmentsMessage;

  /// No description provided for @assessmentContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get assessmentContinue;

  /// No description provided for @assessmentStart.
  ///
  /// In en, this message translates to:
  /// **'Start assessment'**
  String get assessmentStart;

  /// No description provided for @assessmentQuestionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String assessmentQuestionsCount(int count);

  /// No description provided for @assessmentMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String assessmentMinutes(int minutes);

  /// No description provided for @assessmentPassMark.
  ///
  /// In en, this message translates to:
  /// **'Pass mark: {percent}%'**
  String assessmentPassMark(int percent);

  /// No description provided for @assessmentDueBy.
  ///
  /// In en, this message translates to:
  /// **'Complete it by {date}'**
  String assessmentDueBy(String date);

  /// No description provided for @assessmentInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get assessmentInstructionsTitle;

  /// No description provided for @assessmentRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get assessmentRulesTitle;

  /// No description provided for @assessmentRuleTimer.
  ///
  /// In en, this message translates to:
  /// **'The clock starts when you tap Start and cannot be paused, even if you close the app.'**
  String get assessmentRuleTimer;

  /// No description provided for @assessmentRuleLeave.
  ///
  /// In en, this message translates to:
  /// **'Leaving the app during the test is recorded and shown to the employer. Too many times ends the test.'**
  String get assessmentRuleLeave;

  /// No description provided for @assessmentRuleSaved.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved as you go.'**
  String get assessmentRuleSaved;

  /// No description provided for @assessmentStartFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t start the assessment. Check your connection and try again.'**
  String get assessmentStartFailed;

  /// No description provided for @assessmentQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String assessmentQuestionOf(int current, int total);

  /// No description provided for @assessmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get assessmentRequired;

  /// No description provided for @assessmentPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String assessmentPoints(int points);

  /// No description provided for @assessmentTypeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Type your answer'**
  String get assessmentTypeAnswer;

  /// No description provided for @assessmentFileNotSupported.
  ///
  /// In en, this message translates to:
  /// **'File answers can\'t be given in the app. You can skip this question.'**
  String get assessmentFileNotSupported;

  /// No description provided for @assessmentPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get assessmentPrevious;

  /// No description provided for @assessmentNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get assessmentNext;

  /// No description provided for @assessmentSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get assessmentSubmit;

  /// No description provided for @assessmentSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit your answers?'**
  String get assessmentSubmitTitle;

  /// No description provided for @assessmentSubmitAnswered.
  ///
  /// In en, this message translates to:
  /// **'You answered {answered} of {total} questions. You can\'t change them after submitting.'**
  String assessmentSubmitAnswered(int answered, int total);

  /// No description provided for @assessmentSubmitMissing.
  ///
  /// In en, this message translates to:
  /// **'{missing} required questions have no answer yet.'**
  String assessmentSubmitMissing(int missing);

  /// No description provided for @assessmentKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get assessmentKeepGoing;

  /// No description provided for @assessmentSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting your answers…'**
  String get assessmentSubmitting;

  /// No description provided for @assessmentSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t submit. Check your connection and try again. Your time is still running.'**
  String get assessmentSubmitFailed;

  /// No description provided for @assessmentLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the test?'**
  String get assessmentLeaveTitle;

  /// No description provided for @assessmentLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'The clock keeps running and leaving is recorded. You can come back to it from My Assessments.'**
  String get assessmentLeaveMessage;

  /// No description provided for @assessmentLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get assessmentLeave;

  /// No description provided for @assessmentSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Assessment submitted'**
  String get assessmentSubmittedTitle;

  /// No description provided for @assessmentSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'The employer will see your answers.'**
  String get assessmentSubmittedMessage;

  /// No description provided for @assessmentTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up. Your answers were submitted.'**
  String get assessmentTimeUp;

  /// No description provided for @assessmentEndedLeaving.
  ///
  /// In en, this message translates to:
  /// **'The test was ended because you left the app too many times. Your answers were submitted.'**
  String get assessmentEndedLeaving;

  /// No description provided for @assessmentScore.
  ///
  /// In en, this message translates to:
  /// **'Your score: {percent}%'**
  String assessmentScore(int percent);

  /// No description provided for @assessmentPassed.
  ///
  /// In en, this message translates to:
  /// **'You passed'**
  String get assessmentPassed;

  /// No description provided for @assessmentNotPassed.
  ///
  /// In en, this message translates to:
  /// **'You did not reach the pass mark'**
  String get assessmentNotPassed;

  /// No description provided for @assessmentBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to my assessments'**
  String get assessmentBackToList;

  /// No description provided for @assessmentStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get assessmentStatusPending;

  /// No description provided for @assessmentStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get assessmentStatusInProgress;

  /// No description provided for @assessmentStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get assessmentStatusExpired;

  /// No description provided for @assessmentStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get assessmentStatusCompleted;

  /// No description provided for @unlockCvToApply.
  ///
  /// In en, this message translates to:
  /// **'Unlock your CV to apply'**
  String get unlockCvToApply;

  /// No description provided for @cvLockedExplanation.
  ///
  /// In en, this message translates to:
  /// **'A CV made with the CV assistant is unlocked when you choose a plan.'**
  String get cvLockedExplanation;

  /// No description provided for @cvLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your CV is locked'**
  String get cvLockedTitle;

  /// No description provided for @cvLockedDownloadMessage.
  ///
  /// In en, this message translates to:
  /// **'A CV made with the CV assistant is unlocked when you choose a plan. Then you can download it and apply with it.'**
  String get cvLockedDownloadMessage;

  /// No description provided for @cvaStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get cvaStepDetails;

  /// No description provided for @cvaStepReferees.
  ///
  /// In en, this message translates to:
  /// **'Referees'**
  String get cvaStepReferees;

  /// No description provided for @cvaStepLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get cvaStepLanguage;

  /// No description provided for @cvaMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Middle name (optional)'**
  String get cvaMiddleName;

  /// No description provided for @cvaStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get cvaStoryTitle;

  /// No description provided for @cvaStoryIntro.
  ///
  /// In en, this message translates to:
  /// **'Write freely, in Swahili or English. The more you tell us, the better your CV will be.'**
  String get cvaStoryIntro;

  /// No description provided for @cvaStoryIdeasHeading.
  ///
  /// In en, this message translates to:
  /// **'You could talk about:'**
  String get cvaStoryIdeasHeading;

  /// No description provided for @cvaStoryIdea1.
  ///
  /// In en, this message translates to:
  /// **'Who you are and the work you do or want to do'**
  String get cvaStoryIdea1;

  /// No description provided for @cvaStoryIdea2.
  ///
  /// In en, this message translates to:
  /// **'What you are good at'**
  String get cvaStoryIdea2;

  /// No description provided for @cvaStoryIdea3.
  ///
  /// In en, this message translates to:
  /// **'What you have achieved and are proud of'**
  String get cvaStoryIdea3;

  /// No description provided for @cvaStoryIdea4.
  ///
  /// In en, this message translates to:
  /// **'Where you want to be in a few years'**
  String get cvaStoryIdea4;

  /// No description provided for @cvaStoryIdea5.
  ///
  /// In en, this message translates to:
  /// **'The kind of job and workplace you are looking for'**
  String get cvaStoryIdea5;

  /// No description provided for @cvaStoryLabel.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get cvaStoryLabel;

  /// No description provided for @cvaStoryHint.
  ///
  /// In en, this message translates to:
  /// **'Start writing here…'**
  String get cvaStoryHint;

  /// No description provided for @cvaRefIntro.
  ///
  /// In en, this message translates to:
  /// **'Add people who can speak well of your work. You can skip this.'**
  String get cvaRefIntro;

  /// No description provided for @cvaRefName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cvaRefName;

  /// No description provided for @cvaRefPosition.
  ///
  /// In en, this message translates to:
  /// **'Their job title'**
  String get cvaRefPosition;

  /// No description provided for @cvaRefCompany.
  ///
  /// In en, this message translates to:
  /// **'Where they work'**
  String get cvaRefCompany;

  /// No description provided for @cvaRefPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get cvaRefPhone;

  /// No description provided for @cvaAddReferee.
  ///
  /// In en, this message translates to:
  /// **'Add a referee'**
  String get cvaAddReferee;

  /// No description provided for @cvaLangTitle.
  ///
  /// In en, this message translates to:
  /// **'Which language should your CV be in?'**
  String get cvaLangTitle;

  /// No description provided for @cvaLangIntro.
  ///
  /// In en, this message translates to:
  /// **'You can tell us about yourself in Swahili and still get an English CV, or the other way round.'**
  String get cvaLangIntro;

  /// No description provided for @cvaLangSwahili.
  ///
  /// In en, this message translates to:
  /// **'Kiswahili'**
  String get cvaLangSwahili;

  /// No description provided for @cvaLangSwahiliDesc.
  ///
  /// In en, this message translates to:
  /// **'Your CV is written in Swahili'**
  String get cvaLangSwahiliDesc;

  /// No description provided for @cvaLangEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get cvaLangEnglish;

  /// No description provided for @cvaLangEnglishDesc.
  ///
  /// In en, this message translates to:
  /// **'Your CV is written in English'**
  String get cvaLangEnglishDesc;

  /// No description provided for @cvaNeedLanguage.
  ///
  /// In en, this message translates to:
  /// **'Please choose the language of your CV.'**
  String get cvaNeedLanguage;

  /// No description provided for @stepAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get stepAccount;

  /// No description provided for @stepYourCv.
  ///
  /// In en, this message translates to:
  /// **'Your CV'**
  String get stepYourCv;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDone;

  /// No description provided for @orUseEmail.
  ///
  /// In en, this message translates to:
  /// **'or use your email'**
  String get orUseEmail;

  /// No description provided for @doThisLater.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do this later'**
  String get doThisLater;

  /// No description provided for @makeCvEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answer a few questions and we write it'**
  String get makeCvEntrySubtitle;

  /// No description provided for @cvaReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace what is in your profile?'**
  String get cvaReplaceTitle;

  /// No description provided for @cvaReplaceMessage.
  ///
  /// In en, this message translates to:
  /// **'The CV we write will replace the work, education, skills and languages now in this profile.'**
  String get cvaReplaceMessage;

  /// No description provided for @cvaYearStarted.
  ///
  /// In en, this message translates to:
  /// **'Year started'**
  String get cvaYearStarted;

  /// No description provided for @cvaDesignTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a design'**
  String get cvaDesignTitle;

  /// No description provided for @cvaDesignHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a design and a colour for your CV. You can change them later.'**
  String get cvaDesignHint;

  /// No description provided for @cvaDesignTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a design to see your CV in it.'**
  String get cvaDesignTapHint;

  /// No description provided for @cvaPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview of your CV'**
  String get cvaPreviewTitle;

  /// No description provided for @cvaPreviewLine.
  ///
  /// In en, this message translates to:
  /// **'Unlock it to download the PDF.'**
  String get cvaPreviewLine;

  /// No description provided for @cvaUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get cvaUnlock;

  /// No description provided for @cvaPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is a Premium design'**
  String cvaPremiumTitle(String name);

  /// No description provided for @cvaPremiumLine.
  ///
  /// In en, this message translates to:
  /// **'You can preview it only. Unlock it to use it.'**
  String get cvaPremiumLine;

  /// No description provided for @cvaUseThisDesign.
  ///
  /// In en, this message translates to:
  /// **'Use this design'**
  String get cvaUseThisDesign;

  /// No description provided for @cvaUnlockThisDesign.
  ///
  /// In en, this message translates to:
  /// **'Unlock this design'**
  String get cvaUnlockThisDesign;

  /// No description provided for @cvaDesignDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get cvaDesignDone;

  /// No description provided for @cvColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get cvColour;

  /// No description provided for @cvThemeSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your choice. Please try again.'**
  String get cvThemeSaveFailed;

  /// No description provided for @cvaSaveAndDesign.
  ///
  /// In en, this message translates to:
  /// **'Save and choose a design'**
  String get cvaSaveAndDesign;

  /// No description provided for @keepBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Keep browsing'**
  String get keepBrowsing;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @goBackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get goBackTooltip;

  /// No description provided for @goForwardTooltip.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get goForwardTooltip;

  /// No description provided for @reloadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reloadTooltip;

  /// No description provided for @closeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeTooltip;

  /// No description provided for @employerMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages from the employer'**
  String get employerMessages;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @actionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get actionNeeded;

  /// No description provided for @showFullMessage.
  ///
  /// In en, this message translates to:
  /// **'Show full message'**
  String get showFullMessage;

  /// No description provided for @hideFullMessage.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideFullMessage;

  /// No description provided for @replyInterview.
  ///
  /// In en, this message translates to:
  /// **'Interview invitation'**
  String get replyInterview;

  /// No description provided for @replyRejected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get replyRejected;

  /// No description provided for @replyOffer.
  ///
  /// In en, this message translates to:
  /// **'Job offer'**
  String get replyOffer;

  /// No description provided for @replyShortlisted.
  ///
  /// In en, this message translates to:
  /// **'Shortlisted'**
  String get replyShortlisted;

  /// No description provided for @replyAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Application received'**
  String get replyAcknowledged;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String fromLabel(String name);

  /// No description provided for @errSocialSignIn.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t sign you in with that account. Please try again.'**
  String get errSocialSignIn;

  /// No description provided for @errSocialCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get errSocialCancelled;

  /// No description provided for @continueWithLinkedIn.
  ///
  /// In en, this message translates to:
  /// **'Continue with LinkedIn'**
  String get continueWithLinkedIn;

  /// No description provided for @assessmentMcqResult.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice: {correct} of {total} correct'**
  String assessmentMcqResult(int correct, int total);

  /// No description provided for @assessmentAwaitingMarking.
  ///
  /// In en, this message translates to:
  /// **'Your written answers will be marked by the employer. Your final score will show here once they have.'**
  String get assessmentAwaitingMarking;

  /// No description provided for @assessmentBeingMarked.
  ///
  /// In en, this message translates to:
  /// **'Being marked'**
  String get assessmentBeingMarked;

  /// No description provided for @openInAnotherApp.
  ///
  /// In en, this message translates to:
  /// **'Open in another app'**
  String get openInAnotherApp;

  /// No description provided for @attachmentLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this file. Check your connection and try again.'**
  String get attachmentLoadFailed;

  /// No description provided for @attachmentCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed {date}'**
  String attachmentCompleted(String date);

  /// No description provided for @viewFile.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewFile;

  /// No description provided for @interviewsChooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get interviewsChooseTime;

  /// No description provided for @interviewChooseTimeButton.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get interviewChooseTimeButton;

  /// No description provided for @interviewChooseTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a time for your interview'**
  String get interviewChooseTimeTitle;

  /// No description provided for @interviewChooseTimeIntro.
  ///
  /// In en, this message translates to:
  /// **'{company} offered these times. Pick the one that suits you.'**
  String interviewChooseTimeIntro(String company);

  /// No description provided for @interviewBookThis.
  ///
  /// In en, this message translates to:
  /// **'Book this time'**
  String get interviewBookThis;

  /// No description provided for @interviewBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get interviewBooking;

  /// No description provided for @interviewBooked.
  ///
  /// In en, this message translates to:
  /// **'Your interview is booked.'**
  String get interviewBooked;

  /// No description provided for @interviewChooseBefore.
  ///
  /// In en, this message translates to:
  /// **'Choose before {date}'**
  String interviewChooseBefore(String date);

  /// No description provided for @interviewTimeToBeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Time to be confirmed'**
  String get interviewTimeToBeConfirmed;

  /// No description provided for @errInviteUsed.
  ///
  /// In en, this message translates to:
  /// **'This invitation has already been answered.'**
  String get errInviteUsed;

  /// No description provided for @errInviteExpired.
  ///
  /// In en, this message translates to:
  /// **'This invitation has expired.'**
  String get errInviteExpired;

  /// No description provided for @errInviteBadSlot.
  ///
  /// In en, this message translates to:
  /// **'That time is not available any more. Please choose another.'**
  String get errInviteBadSlot;

  /// No description provided for @interviewCantAttend.
  ///
  /// In en, this message translates to:
  /// **'I can\'t attend'**
  String get interviewCantAttend;

  /// No description provided for @interviewDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t make this interview?'**
  String get interviewDeclineTitle;

  /// No description provided for @interviewDeclineMessage.
  ///
  /// In en, this message translates to:
  /// **'We will tell {company} that you cannot attend. You can add a reason if you like.'**
  String interviewDeclineMessage(String company);

  /// No description provided for @interviewTheEmployer.
  ///
  /// In en, this message translates to:
  /// **'the employer'**
  String get interviewTheEmployer;

  /// No description provided for @interviewDeclineReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get interviewDeclineReasonLabel;

  /// No description provided for @interviewDeclineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Tell the employer'**
  String get interviewDeclineConfirm;

  /// No description provided for @interviewDeclineSent.
  ///
  /// In en, this message translates to:
  /// **'The employer has been told you can\'t attend.'**
  String get interviewDeclineSent;

  /// No description provided for @interviewDeclinedNote.
  ///
  /// In en, this message translates to:
  /// **'You told the employer you can\'t attend'**
  String get interviewDeclinedNote;

  /// No description provided for @coverLetterWriteOwnHint.
  ///
  /// In en, this message translates to:
  /// **'You can still write your own cover letter in the box below.'**
  String get coverLetterWriteOwnHint;

  /// No description provided for @coverLetterWriteOwn.
  ///
  /// In en, this message translates to:
  /// **'Write my own'**
  String get coverLetterWriteOwn;

  /// No description provided for @featureNeedsUpgrade.
  ///
  /// In en, this message translates to:
  /// **'{feature} needs an upgrade'**
  String featureNeedsUpgrade(String feature);

  /// No description provided for @coverLetterEmpty.
  ///
  /// In en, this message translates to:
  /// **'The letter didn\'t come through. Please try again.'**
  String get coverLetterEmpty;

  /// No description provided for @generateAnyway.
  ///
  /// In en, this message translates to:
  /// **'Write it anyway'**
  String get generateAnyway;

  /// No description provided for @coverLetterWriteAgainInstructions.
  ///
  /// In en, this message translates to:
  /// **'Write the complete cover letter again from the start.'**
  String get coverLetterWriteAgainInstructions;

  /// No description provided for @coverLetterAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'You have already used the cover letter you bought for this job.'**
  String get coverLetterAlreadyUsed;

  /// No description provided for @coverLetterCheckClaims.
  ///
  /// In en, this message translates to:
  /// **'Check before sending. We could not confirm these from your profile: {claims}. Edit or remove them if they are not true.'**
  String coverLetterCheckClaims(String claims);

  /// No description provided for @coverLetterStageStarting.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get coverLetterStageStarting;

  /// No description provided for @coverLetterStageReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the job advert and your profile'**
  String get coverLetterStageReading;

  /// No description provided for @coverLetterStageDrafting.
  ///
  /// In en, this message translates to:
  /// **'Writing your first draft'**
  String get coverLetterStageDrafting;

  /// No description provided for @coverLetterStagePolishing.
  ///
  /// In en, this message translates to:
  /// **'Polishing the wording so it sounds like you'**
  String get coverLetterStagePolishing;

  /// No description provided for @coverLetterStageChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking every claim against your profile'**
  String get coverLetterStageChecking;

  /// No description provided for @coverLetterStageFixing.
  ///
  /// In en, this message translates to:
  /// **'Correcting details we could not confirm'**
  String get coverLetterStageFixing;

  /// No description provided for @useAnotherCv.
  ///
  /// In en, this message translates to:
  /// **'Use another CV'**
  String get useAnotherCv;

  /// No description provided for @cvPercentComplete.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String cvPercentComplete(int percent);

  /// No description provided for @customizeCv.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get customizeCv;

  /// No description provided for @cvPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String cvPageLabel(int number);

  /// No description provided for @cvSavedToPhone.
  ///
  /// In en, this message translates to:
  /// **'CV saved'**
  String get cvSavedToPhone;

  /// No description provided for @storeCycleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get storeCycleWeekly;

  /// No description provided for @storeCycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get storeCycleMonthly;

  /// No description provided for @storeCycleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get storeCycleYearly;

  /// No description provided for @chooseBillingPeriod.
  ///
  /// In en, this message translates to:
  /// **'How often do you want to pay?'**
  String get chooseBillingPeriod;

  /// No description provided for @manageStoreSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage your subscription in Google Play'**
  String get manageStoreSubscription;

  /// No description provided for @planActive.
  ///
  /// In en, this message translates to:
  /// **'{plan} is now active on your account.'**
  String planActive(String plan);

  /// No description provided for @assistantTitle.
  ///
  /// In en, this message translates to:
  /// **'Ari'**
  String get assistantTitle;

  /// No description provided for @assistantOpenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Ask Ari'**
  String get assistantOpenTooltip;

  /// No description provided for @assistantAskAboutJob.
  ///
  /// In en, this message translates to:
  /// **'Ask Ari about this job'**
  String get assistantAskAboutJob;

  /// No description provided for @assistantGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, I\'m Ari. How can I help?'**
  String assistantGreeting(String name);

  /// No description provided for @assistantGreetingNoName.
  ///
  /// In en, this message translates to:
  /// **'How can I help?'**
  String get assistantGreetingNoName;

  /// No description provided for @assistantIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask me about jobs, your CV or your applications. I can also make changes for you.'**
  String get assistantIntro;

  /// No description provided for @assistantIntroJob.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything about {job}.'**
  String assistantIntroJob(String job);

  /// No description provided for @assistantStartFindJobs.
  ///
  /// In en, this message translates to:
  /// **'Find jobs that fit my CV'**
  String get assistantStartFindJobs;

  /// No description provided for @assistantStartImproveCv.
  ///
  /// In en, this message translates to:
  /// **'How can I improve my CV?'**
  String get assistantStartImproveCv;

  /// No description provided for @assistantStartApplications.
  ///
  /// In en, this message translates to:
  /// **'How are my applications doing?'**
  String get assistantStartApplications;

  /// No description provided for @assistantStartHowTo.
  ///
  /// In en, this message translates to:
  /// **'How do I use the app?'**
  String get assistantStartHowTo;

  /// No description provided for @assistantStartFit.
  ///
  /// In en, this message translates to:
  /// **'Am I a good fit for this job?'**
  String get assistantStartFit;

  /// No description provided for @assistantStartJobSummary.
  ///
  /// In en, this message translates to:
  /// **'What does this job require?'**
  String get assistantStartJobSummary;

  /// No description provided for @assistantStartCoverLetter.
  ///
  /// In en, this message translates to:
  /// **'Write a cover letter for this job'**
  String get assistantStartCoverLetter;

  /// No description provided for @assistantInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask anything…'**
  String get assistantInputHint;

  /// No description provided for @assistantSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get assistantSend;

  /// No description provided for @assistantStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get assistantStop;

  /// No description provided for @assistantNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get assistantNewChat;

  /// No description provided for @assistantThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get assistantThinking;

  /// No description provided for @assistantToolJobs.
  ///
  /// In en, this message translates to:
  /// **'Looking for jobs…'**
  String get assistantToolJobs;

  /// No description provided for @assistantToolJob.
  ///
  /// In en, this message translates to:
  /// **'Reading the job…'**
  String get assistantToolJob;

  /// No description provided for @assistantToolSaved.
  ///
  /// In en, this message translates to:
  /// **'Checking your saved jobs…'**
  String get assistantToolSaved;

  /// No description provided for @assistantToolApplications.
  ///
  /// In en, this message translates to:
  /// **'Checking your applications…'**
  String get assistantToolApplications;

  /// No description provided for @assistantToolCoverLetter.
  ///
  /// In en, this message translates to:
  /// **'Writing your cover letter… this can take a minute'**
  String get assistantToolCoverLetter;

  /// No description provided for @assistantToolApply.
  ///
  /// In en, this message translates to:
  /// **'Sending your application…'**
  String get assistantToolApply;

  /// No description provided for @assistantToolAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Comparing your CV with the job…'**
  String get assistantToolAnalysis;

  /// No description provided for @assistantToolCvRead.
  ///
  /// In en, this message translates to:
  /// **'Reading your CV…'**
  String get assistantToolCvRead;

  /// No description provided for @assistantToolCvWrite.
  ///
  /// In en, this message translates to:
  /// **'Updating your CV…'**
  String get assistantToolCvWrite;

  /// No description provided for @assistantToolGeneric.
  ///
  /// In en, this message translates to:
  /// **'Working on it…'**
  String get assistantToolGeneric;

  /// No description provided for @assistantErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent many messages in a short time. Wait a minute and try again.'**
  String get assistantErrorBusy;

  /// No description provided for @assistantErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Ari couldn\'t answer. Please try again.'**
  String get assistantErrorFailed;

  /// No description provided for @assistantOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get assistantOpen;

  /// No description provided for @assistantOpenScreen.
  ///
  /// In en, this message translates to:
  /// **'Open {screen}'**
  String assistantOpenScreen(String screen);

  /// No description provided for @assistantHelpful.
  ///
  /// In en, this message translates to:
  /// **'Helpful'**
  String get assistantHelpful;

  /// No description provided for @assistantNotHelpful.
  ///
  /// In en, this message translates to:
  /// **'Not helpful'**
  String get assistantNotHelpful;

  /// No description provided for @assistantSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the job. Please try again.'**
  String get assistantSaveFailed;

  /// No description provided for @assistantDraft.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get assistantDraft;

  /// No description provided for @assistantCurrentTemplate.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get assistantCurrentTemplate;

  /// No description provided for @assistantUseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Use the {name} template for my CV'**
  String assistantUseTemplate(String name);

  /// No description provided for @assistantCoverLetter.
  ///
  /// In en, this message translates to:
  /// **'Cover letter'**
  String get assistantCoverLetter;

  /// No description provided for @assistantCoverLetterFor.
  ///
  /// In en, this message translates to:
  /// **'Cover letter for {job}'**
  String assistantCoverLetterFor(String job);

  /// No description provided for @assistantShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get assistantShowAll;

  /// No description provided for @assistantShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get assistantShowLess;

  /// No description provided for @assistantCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get assistantCopy;

  /// No description provided for @assistantCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get assistantCopied;

  /// No description provided for @assistantApplied.
  ///
  /// In en, this message translates to:
  /// **'Application sent for {job}'**
  String assistantApplied(String job);

  /// No description provided for @assistantAppliedNoJob.
  ///
  /// In en, this message translates to:
  /// **'Application sent'**
  String get assistantAppliedNoJob;

  /// No description provided for @assistantUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'This needs a plan'**
  String get assistantUpgradeTitle;

  /// No description provided for @assistantUpgradeBody.
  ///
  /// In en, this message translates to:
  /// **'Editing your CV, writing cover letters and optimizing your CV through Ari come with a plan that includes the CV assistant.'**
  String get assistantUpgradeBody;

  /// No description provided for @assistantToolPlan.
  ///
  /// In en, this message translates to:
  /// **'Checking your plan…'**
  String get assistantToolPlan;

  /// No description provided for @assistantOutcomePending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting response'**
  String get assistantOutcomePending;

  /// No description provided for @assistantOutcomeNoResponse.
  ///
  /// In en, this message translates to:
  /// **'No response'**
  String get assistantOutcomeNoResponse;

  /// No description provided for @assistantOutcomeAssessment.
  ///
  /// In en, this message translates to:
  /// **'Test requested'**
  String get assistantOutcomeAssessment;

  /// No description provided for @assistantOutcomeHired.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get assistantOutcomeHired;

  /// No description provided for @assistantOutcomeWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get assistantOutcomeWithdrawn;

  /// No description provided for @cvoTitle.
  ///
  /// In en, this message translates to:
  /// **'Optimize your CV'**
  String get cvoTitle;

  /// No description provided for @cvoIntro.
  ///
  /// In en, this message translates to:
  /// **'We rewrite your CV for this job: the keywords the employer looks for and your most relevant experience first. Your original CV stays as it is.'**
  String get cvoIntro;

  /// No description provided for @cvoRefineLabel.
  ///
  /// In en, this message translates to:
  /// **'Anything to focus on? (optional)'**
  String get cvoRefineLabel;

  /// No description provided for @cvoOptimizeAgain.
  ///
  /// In en, this message translates to:
  /// **'Optimize again'**
  String get cvoOptimizeAgain;

  /// No description provided for @cvoVersions.
  ///
  /// In en, this message translates to:
  /// **'Your optimized CVs'**
  String get cvoVersions;

  /// No description provided for @cvoVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String cvoVersion(int version);

  /// No description provided for @cvoNewest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get cvoNewest;

  /// No description provided for @cvoViewCv.
  ///
  /// In en, this message translates to:
  /// **'View CV'**
  String get cvoViewCv;

  /// No description provided for @cvoApplyWithThis.
  ///
  /// In en, this message translates to:
  /// **'Apply with this CV'**
  String get cvoApplyWithThis;

  /// No description provided for @cvoWorking.
  ///
  /// In en, this message translates to:
  /// **'Optimizing your CV… this usually takes under a minute.'**
  String get cvoWorking;

  /// No description provided for @cvoFailed.
  ///
  /// In en, this message translates to:
  /// **'This optimization didn\'t work. Try again.'**
  String get cvoFailed;

  /// No description provided for @applyUseNormalCv.
  ///
  /// In en, this message translates to:
  /// **'Use my usual CV'**
  String get applyUseNormalCv;

  /// No description provided for @applyUseOptimizedAgain.
  ///
  /// In en, this message translates to:
  /// **'Use the optimized CV'**
  String get applyUseOptimizedAgain;

  /// No description provided for @pushActionStartNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get pushActionStartNow;

  /// No description provided for @pushActionViewInterview.
  ///
  /// In en, this message translates to:
  /// **'View interview'**
  String get pushActionViewInterview;

  /// No description provided for @pushActionContinueApplying.
  ///
  /// In en, this message translates to:
  /// **'Continue applying'**
  String get pushActionContinueApplying;

  /// No description provided for @pushActionViewJob.
  ///
  /// In en, this message translates to:
  /// **'View job'**
  String get pushActionViewJob;

  /// No description provided for @pushActionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pushActionOpen;

  /// No description provided for @pushActionRemind1h.
  ///
  /// In en, this message translates to:
  /// **'Remind me in 1 hour'**
  String get pushActionRemind1h;

  /// No description provided for @pushActionRemindLater.
  ///
  /// In en, this message translates to:
  /// **'Remind me later'**
  String get pushActionRemindLater;

  /// No description provided for @pushReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {title}'**
  String pushReminderTitle(String title);

  /// No description provided for @cvoMatchScore.
  ///
  /// In en, this message translates to:
  /// **'Matches this job: {score}%'**
  String cvoMatchScore(int score);

  /// No description provided for @cvYouWillSendOptimized.
  ///
  /// In en, this message translates to:
  /// **'CV you will send · optimized for this job'**
  String get cvYouWillSendOptimized;

  /// No description provided for @coverLetterFromOtherCv.
  ///
  /// In en, this message translates to:
  /// **'Your cover letter was written from the other CV. You can rewrite it.'**
  String get coverLetterFromOtherCv;

  /// No description provided for @fixesTitle.
  ///
  /// In en, this message translates to:
  /// **'How to fix it'**
  String get fixesTitle;

  /// No description provided for @fixesIntro.
  ///
  /// In en, this message translates to:
  /// **'Each fix is written from your CV. Edit it if you like, then tap Use this.'**
  String get fixesIntro;

  /// No description provided for @fixUseThis.
  ///
  /// In en, this message translates to:
  /// **'Use this'**
  String get fixUseThis;

  /// No description provided for @fixEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Write it here, or ask Ari to write it with you.'**
  String get fixEmptyHint;

  /// No description provided for @fixApplied.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get fixApplied;

  /// No description provided for @fixAskAssistant.
  ///
  /// In en, this message translates to:
  /// **'Ask Ari'**
  String get fixAskAssistant;

  /// No description provided for @fixFillBlanks.
  ///
  /// In en, this message translates to:
  /// **'Fill in the parts in [brackets] first.'**
  String get fixFillBlanks;

  /// No description provided for @fixBlanksHint.
  ///
  /// In en, this message translates to:
  /// **'Replace the parts in [brackets] with your own details.'**
  String get fixBlanksHint;

  /// No description provided for @fixAddedToCv.
  ///
  /// In en, this message translates to:
  /// **'Added to the CV for this job. Your main profile is unchanged.'**
  String get fixAddedToCv;

  /// No description provided for @fixAddedToApplication.
  ///
  /// In en, this message translates to:
  /// **'Added to your application.'**
  String get fixAddedToApplication;

  /// No description provided for @fixLocked.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full analysis to use this fix.'**
  String get fixLocked;

  /// No description provided for @fixTargetCv.
  ///
  /// In en, this message translates to:
  /// **'Your CV'**
  String get fixTargetCv;

  /// No description provided for @fixTargetCoverLetter.
  ///
  /// In en, this message translates to:
  /// **'Cover letter'**
  String get fixTargetCoverLetter;

  /// No description provided for @fixTargetScreening.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get fixTargetScreening;

  /// No description provided for @gapsTitle.
  ///
  /// In en, this message translates to:
  /// **'What you don\'t meet yet'**
  String get gapsTitle;

  /// No description provided for @gapAddToLetter.
  ///
  /// In en, this message translates to:
  /// **'Add to my cover letter'**
  String get gapAddToLetter;

  /// No description provided for @fixWithAi.
  ///
  /// In en, this message translates to:
  /// **'Fix with AI'**
  String get fixWithAi;

  /// No description provided for @editMyself.
  ///
  /// In en, this message translates to:
  /// **'Edit it myself'**
  String get editMyself;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @scoreWas.
  ///
  /// In en, this message translates to:
  /// **'Before: {previous}'**
  String scoreWas(int previous);

  /// No description provided for @askAssistantAboutFix.
  ///
  /// In en, this message translates to:
  /// **'Help me with this point from the analysis of my application for this job: \"{title}\". The suggested text is: \"{text}\". Ask me what you need to know about my real experience, then help me write it.'**
  String askAssistantAboutFix(String title, String text);

  /// No description provided for @assistantFixReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for: {title}'**
  String assistantFixReady(String title);

  /// No description provided for @fixImprovedWithAi.
  ///
  /// In en, this message translates to:
  /// **'Improved with AI'**
  String get fixImprovedWithAi;

  /// No description provided for @scoreExpected.
  ///
  /// In en, this message translates to:
  /// **'+{points} expected · Check again to confirm'**
  String scoreExpected(int points);

  /// No description provided for @analysisPreviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Free preview: one fix is open. Unlock the full analysis to use all the fixes for this job.'**
  String get analysisPreviewBanner;

  /// No description provided for @unlockAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Unlock full analysis'**
  String get unlockAnalysis;

  /// No description provided for @keywordSheetWhy.
  ///
  /// In en, this message translates to:
  /// **'The job advert asks for this, and your CV doesn\'t show it yet. Only add it if it\'s true.'**
  String get keywordSheetWhy;

  /// No description provided for @keywordAddSkill.
  ///
  /// In en, this message translates to:
  /// **'Add \"{keyword}\" to my skills'**
  String keywordAddSkill(String keyword);

  /// No description provided for @keywordMentionInLetter.
  ///
  /// In en, this message translates to:
  /// **'Mention it in my cover letter (with Ari)'**
  String get keywordMentionInLetter;

  /// No description provided for @keywordDontHave.
  ///
  /// In en, this message translates to:
  /// **'I don\'t have this'**
  String get keywordDontHave;

  /// No description provided for @keywordAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to your skills.'**
  String get keywordAdded;

  /// No description provided for @keywordTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a keyword you really have to add it to your application.'**
  String get keywordTapHint;

  /// No description provided for @keywordFixTitle.
  ///
  /// In en, this message translates to:
  /// **'Show \"{keyword}\" in your cover letter'**
  String keywordFixTitle(String keyword);

  /// No description provided for @keywordAskAssistant.
  ///
  /// In en, this message translates to:
  /// **'Help me show \"{keyword}\" in my cover letter for this job. Ask me where I have really used it, then write one sentence for my cover letter.'**
  String keywordAskAssistant(String keyword);

  /// No description provided for @analysisStepJob.
  ///
  /// In en, this message translates to:
  /// **'Reading the requirements for {job}'**
  String analysisStepJob(String job);

  /// No description provided for @analysisStepCv.
  ///
  /// In en, this message translates to:
  /// **'Comparing them with your CV and profile'**
  String get analysisStepCv;

  /// No description provided for @analysisStepLetter.
  ///
  /// In en, this message translates to:
  /// **'Reviewing your cover letter and answers'**
  String get analysisStepLetter;

  /// No description provided for @analysisStepNoLetter.
  ///
  /// In en, this message translates to:
  /// **'No cover letter yet: we\'ll suggest one'**
  String get analysisStepNoLetter;

  /// No description provided for @analysisStepScore.
  ///
  /// In en, this message translates to:
  /// **'Scoring your match and writing your fixes'**
  String get analysisStepScore;

  /// No description provided for @analysisCheckedOn.
  ///
  /// In en, this message translates to:
  /// **'Checked {when}. Tap Check again after you change something.'**
  String analysisCheckedOn(String when);

  /// No description provided for @rechecksUsedUp.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used the free re-checks for this job. Buy the analysis again to check it again, with new re-checks.'**
  String get rechecksUsedUp;

  /// No description provided for @buyAnalysisAgain.
  ///
  /// In en, this message translates to:
  /// **'Buy again'**
  String get buyAnalysisAgain;

  /// No description provided for @checkAgainLeft.
  ///
  /// In en, this message translates to:
  /// **'Check again ({count} left)'**
  String checkAgainLeft(int count);

  /// No description provided for @assistantUnlockForJob.
  ///
  /// In en, this message translates to:
  /// **'Unlock for this job'**
  String get assistantUnlockForJob;

  /// No description provided for @assistantCoverLetterLockedBody.
  ///
  /// In en, this message translates to:
  /// **'The cover letter writer is a paid feature. Unlock it for this job and I will write your letter right away.'**
  String get assistantCoverLetterLockedBody;

  /// No description provided for @assistantWriteCoverLetterNow.
  ///
  /// In en, this message translates to:
  /// **'Write my cover letter for this job'**
  String get assistantWriteCoverLetterNow;

  /// No description provided for @sectionClosedDraftsCount.
  ///
  /// In en, this message translates to:
  /// **'Closed drafts ({count})'**
  String sectionClosedDraftsCount(int count);

  /// No description provided for @filterByCategory.
  ///
  /// In en, this message translates to:
  /// **'Filter by category'**
  String get filterByCategory;

  /// No description provided for @noJobsMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Try other words, or clear the filters.'**
  String get noJobsMatchHint;

  /// No description provided for @aaComesWithPlan.
  ///
  /// In en, this message translates to:
  /// **'Auto-Apply comes with a plan that includes it. Once it is on, it applies to matching jobs for you every day.'**
  String get aaComesWithPlan;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get currentStatus;

  /// No description provided for @sponsored.
  ///
  /// In en, this message translates to:
  /// **'Sponsored'**
  String get sponsored;

  /// No description provided for @jobTypeFullTime.
  ///
  /// In en, this message translates to:
  /// **'Full-time'**
  String get jobTypeFullTime;

  /// No description provided for @jobTypePartTime.
  ///
  /// In en, this message translates to:
  /// **'Part-time'**
  String get jobTypePartTime;

  /// No description provided for @jobTypeContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get jobTypeContract;

  /// No description provided for @jobTypeInternship.
  ///
  /// In en, this message translates to:
  /// **'Internship'**
  String get jobTypeInternship;

  /// No description provided for @jobTypeFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get jobTypeFreelance;

  /// No description provided for @jobTypeTemporary.
  ///
  /// In en, this message translates to:
  /// **'Temporary'**
  String get jobTypeTemporary;

  /// No description provided for @cvTooIncompleteToApply.
  ///
  /// In en, this message translates to:
  /// **'Not complete enough to apply with yet'**
  String get cvTooIncompleteToApply;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @alertNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Alert name (optional)'**
  String get alertNameOptional;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @preparingCoverLetterPdf.
  ///
  /// In en, this message translates to:
  /// **'Preparing your cover letter PDF…'**
  String get preparingCoverLetterPdf;

  /// No description provided for @coverLetterSavedToPhone.
  ///
  /// In en, this message translates to:
  /// **'Cover letter saved to your phone'**
  String get coverLetterSavedToPhone;

  /// No description provided for @downloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get downloadPdf;

  /// No description provided for @prepareApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare your application'**
  String get prepareApplicationTitle;

  /// No description provided for @prepareApplicationBodyUrl.
  ///
  /// In en, this message translates to:
  /// **'You apply for this job on the employer\'s website. Get a cover letter written for it, ready to download as a PDF and upload.'**
  String get prepareApplicationBodyUrl;

  /// No description provided for @prepareApplicationBodyInstructions.
  ///
  /// In en, this message translates to:
  /// **'Follow the advert\'s instructions to apply. Get a cover letter written for it, ready to download as a PDF and attach.'**
  String get prepareApplicationBodyInstructions;

  /// No description provided for @writeCoverLetterShort.
  ///
  /// In en, this message translates to:
  /// **'Write my cover letter'**
  String get writeCoverLetterShort;

  /// No description provided for @writeCoverLetterForThisJob.
  ///
  /// In en, this message translates to:
  /// **'Write a cover letter for this job'**
  String get writeCoverLetterForThisJob;

  /// No description provided for @aaNextRound.
  ///
  /// In en, this message translates to:
  /// **'Next round at {time} · {count} left today'**
  String aaNextRound(String time, int count);

  /// No description provided for @aaLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Let Ajiriwa apply for you'**
  String get aaLockedTitle;

  /// No description provided for @aaBenefitMatch.
  ///
  /// In en, this message translates to:
  /// **'Every day we find jobs that match your CV and preferences.'**
  String get aaBenefitMatch;

  /// No description provided for @aaBenefitApply.
  ///
  /// In en, this message translates to:
  /// **'We apply for you with your CV, and a tailored CV when your plan has it.'**
  String get aaBenefitApply;

  /// No description provided for @aaBenefitTrack.
  ///
  /// In en, this message translates to:
  /// **'You see every application here, day by day, with the employers’ replies.'**
  String get aaBenefitTrack;

  /// No description provided for @aaSeePlan.
  ///
  /// In en, this message translates to:
  /// **'See the plan that includes it'**
  String get aaSeePlan;

  /// No description provided for @aaUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get aaUpNext;

  /// No description provided for @aaMatchedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} matched'**
  String aaMatchedCount(int count);

  /// No description provided for @aaUpNextEmpty.
  ///
  /// In en, this message translates to:
  /// **'No new matches waiting. We look for new jobs every 30 minutes.'**
  String get aaUpNextEmpty;

  /// No description provided for @aaInNextRound.
  ///
  /// In en, this message translates to:
  /// **'In the next round, {time}'**
  String aaInNextRound(String time);

  /// No description provided for @aaAfterLimit.
  ///
  /// In en, this message translates to:
  /// **'After today’s limit'**
  String get aaAfterLimit;

  /// No description provided for @aaActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get aaActivity;

  /// No description provided for @aaNoneThatDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing was sent that day.'**
  String get aaNoneThatDay;

  /// No description provided for @aaAddRoles.
  ///
  /// In en, this message translates to:
  /// **'Add roles'**
  String get aaAddRoles;

  /// No description provided for @aaRoleTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Start typing, e.g. Accountant'**
  String get aaRoleTypeHint;

  /// No description provided for @aaAddTyped.
  ///
  /// In en, this message translates to:
  /// **'Add “{title}”'**
  String aaAddTyped(String title);

  /// No description provided for @aaSuggestFromCv.
  ///
  /// In en, this message translates to:
  /// **'Suggest roles from my CV'**
  String get aaSuggestFromCv;

  /// No description provided for @aaSuggesting.
  ///
  /// In en, this message translates to:
  /// **'Reading your CV…'**
  String get aaSuggesting;

  /// No description provided for @aaSuggestedForYou.
  ///
  /// In en, this message translates to:
  /// **'Suggested from your CV: tap to pick'**
  String get aaSuggestedForYou;

  /// No description provided for @aaSuggestNone.
  ///
  /// In en, this message translates to:
  /// **'No suggestions came back. Type the roles you want instead.'**
  String get aaSuggestNone;

  /// No description provided for @aaSuggestFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not read your CV right now. Type the roles you want instead.'**
  String get aaSuggestFailed;

  /// No description provided for @aaAddCount.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String aaAddCount(int count);

  /// No description provided for @aaSetupIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'How Auto-Apply works'**
  String get aaSetupIntroTitle;

  /// No description provided for @aaHowMatch.
  ///
  /// In en, this message translates to:
  /// **'Every 30 minutes we look for new jobs that match your CV and the roles you choose.'**
  String get aaHowMatch;

  /// No description provided for @aaHowSend.
  ///
  /// In en, this message translates to:
  /// **'Once an hour we apply to the best matches, in your name and with your CV, up to your daily limit. These are real applications that employers will see.'**
  String get aaHowSend;

  /// No description provided for @aaHowControl.
  ///
  /// In en, this message translates to:
  /// **'Everything we send shows up here. Change your choices or switch it off any time.'**
  String get aaHowControl;

  /// No description provided for @aaRolesIntro.
  ///
  /// In en, this message translates to:
  /// **'We apply to jobs with titles like these. Type to see real job titles, or let us suggest some from your CV.'**
  String get aaRolesIntro;

  /// No description provided for @aaNoRolesWarning.
  ///
  /// In en, this message translates to:
  /// **'With no roles, we may apply to any job that matches your CV, even in other fields.'**
  String get aaNoRolesWarning;

  /// No description provided for @aaPerDayHelp.
  ///
  /// In en, this message translates to:
  /// **'Start low: you can raise it once you like what we send.'**
  String get aaPerDayHelp;

  /// No description provided for @aaTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on Auto-Apply'**
  String get aaTurnOn;

  /// No description provided for @aaSkipRoles.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get aaSkipRoles;

  /// No description provided for @aaShowAround.
  ///
  /// In en, this message translates to:
  /// **'Show me around'**
  String get aaShowAround;

  /// No description provided for @aaTourStep.
  ///
  /// In en, this message translates to:
  /// **'{n} of {count}'**
  String aaTourStep(int n, int count);

  /// No description provided for @aaEndTour.
  ///
  /// In en, this message translates to:
  /// **'End the tour'**
  String get aaEndTour;

  /// No description provided for @aaAskAbout.
  ///
  /// In en, this message translates to:
  /// **'Ask about this'**
  String get aaAskAbout;

  /// No description provided for @aaTour1Title.
  ///
  /// In en, this message translates to:
  /// **'On, off, and the next round'**
  String get aaTour1Title;

  /// No description provided for @aaTour1Text.
  ///
  /// In en, this message translates to:
  /// **'This switch turns Auto-Apply on or off. Below it: when the next round runs and how many applications today’s limit still allows.'**
  String get aaTour1Text;

  /// No description provided for @aaTour1Ask.
  ///
  /// In en, this message translates to:
  /// **'How often does Auto-Apply run, and how is the daily limit counted?'**
  String get aaTour1Ask;

  /// No description provided for @aaTour2Title.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get aaTour2Title;

  /// No description provided for @aaTour2Text.
  ///
  /// In en, this message translates to:
  /// **'Jobs we matched but have not applied to yet, best match first. The top ones go out in the next round; the rest wait for the daily limit. Tap one to see the job.'**
  String get aaTour2Text;

  /// No description provided for @aaTour2Ask.
  ///
  /// In en, this message translates to:
  /// **'How does Auto-Apply decide which jobs to apply to?'**
  String get aaTour2Ask;

  /// No description provided for @aaTour3Title.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get aaTour3Title;

  /// No description provided for @aaTour3Text.
  ///
  /// In en, this message translates to:
  /// **'Everything we sent, day by day. Tap a day to see those applications and how each one is going.'**
  String get aaTour3Text;

  /// No description provided for @aaTour3Ask.
  ///
  /// In en, this message translates to:
  /// **'How do I follow the applications Auto-Apply sent, and will I see employers’ replies?'**
  String get aaTour3Ask;

  /// No description provided for @aaTour4Title.
  ///
  /// In en, this message translates to:
  /// **'Your preferences'**
  String get aaTour4Title;

  /// No description provided for @aaTour4Text.
  ///
  /// In en, this message translates to:
  /// **'The roles, match style and daily limit decide what we apply to. The rest is optional: locations, filters, a tailored CV, a cover letter note and follow-ups.'**
  String get aaTour4Text;

  /// No description provided for @aaTour4Ask.
  ///
  /// In en, this message translates to:
  /// **'Which Auto-Apply preferences matter most, and what do the optional ones do?'**
  String get aaTour4Ask;

  /// No description provided for @aaAskMatchStyle.
  ///
  /// In en, this message translates to:
  /// **'What is the difference between Precise, Balanced and Broad in Auto-Apply?'**
  String get aaAskMatchStyle;

  /// No description provided for @aaAskPreferences.
  ///
  /// In en, this message translates to:
  /// **'How do job titles, locations and industries change what Auto-Apply applies to?'**
  String get aaAskPreferences;

  /// No description provided for @aaAskApplications.
  ///
  /// In en, this message translates to:
  /// **'What do the daily limit, tailored CV, cover letter note and follow-up do in Auto-Apply?'**
  String get aaAskApplications;

  /// No description provided for @aaRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get aaRecommended;

  /// No description provided for @applyNeedsPercent.
  ///
  /// In en, this message translates to:
  /// **'Your profile is {percent}% complete. Applying needs {required}%.'**
  String applyNeedsPercent(int percent, int required);

  /// No description provided for @docNoneYet.
  ///
  /// In en, this message translates to:
  /// **'You have no documents yet. Add a certificate or another document to send with this application.'**
  String get docNoneYet;

  /// No description provided for @docAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a certificate or document'**
  String get docAdd;

  /// No description provided for @docAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another document'**
  String get docAddAnother;

  /// No description provided for @docAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a document'**
  String get docAddTitle;

  /// No description provided for @docAddIntro.
  ///
  /// In en, this message translates to:
  /// **'A certificate, a licence or any other document. It is saved to your profile, so it is there for your next applications too.'**
  String get docAddIntro;

  /// No description provided for @docChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get docChoose;

  /// No description provided for @docTypes.
  ///
  /// In en, this message translates to:
  /// **'PDF, Word or a photo, up to 10 MB. Big files are made smaller for you.'**
  String get docTypes;

  /// No description provided for @docName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get docName;

  /// No description provided for @docNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Degree certificate, Driving licence'**
  String get docNameHint;

  /// No description provided for @docUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload and attach'**
  String get docUpload;

  /// No description provided for @docUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading… {percent}%'**
  String docUploading(int percent);

  /// No description provided for @docUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The upload did not go through. Check your connection and try again.'**
  String get docUploadFailed;

  /// No description provided for @docTooBig.
  ///
  /// In en, this message translates to:
  /// **'That file is over 10 MB. Choose a smaller one.'**
  String get docTooBig;

  /// No description provided for @docAdded.
  ///
  /// In en, this message translates to:
  /// **'“{name}” added and attached'**
  String docAdded(String name);

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your Ajiriwa account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWhat.
  ///
  /// In en, this message translates to:
  /// **'Your account and all your CV profiles are deleted, with the applications, documents and settings in them.'**
  String get deleteAccountWhat;

  /// No description provided for @deleteAccountNoUndo.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Employers will no longer see your CV.'**
  String get deleteAccountNoUndo;

  /// No description provided for @deleteAccountSubscription.
  ///
  /// In en, this message translates to:
  /// **'A subscription bought through Google Play is not cancelled by this: cancel it in Google Play first.'**
  String get deleteAccountSubscription;

  /// No description provided for @deleteAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get deleteAccountPassword;

  /// No description provided for @deleteAccountPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty if you sign in with Google, Apple or LinkedIn.'**
  String get deleteAccountPasswordHelp;

  /// No description provided for @deleteAccountTypeDelete.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get deleteAccountTypeDelete;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountDone;

  /// No description provided for @fixDoneCv.
  ///
  /// In en, this message translates to:
  /// **'Added to your CV for this job'**
  String get fixDoneCv;

  /// No description provided for @fixDoneCoverLetter.
  ///
  /// In en, this message translates to:
  /// **'Added to your cover letter'**
  String get fixDoneCoverLetter;

  /// No description provided for @fixDoneAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer added'**
  String get fixDoneAnswer;

  /// No description provided for @fixInCvNow.
  ///
  /// In en, this message translates to:
  /// **'This text is in your CV for this job now'**
  String get fixInCvNow;

  /// No description provided for @fixInCoverLetterNow.
  ///
  /// In en, this message translates to:
  /// **'This text is in your cover letter now'**
  String get fixInCoverLetterNow;

  /// No description provided for @fixInAnswerNow.
  ///
  /// In en, this message translates to:
  /// **'This is your answer now'**
  String get fixInAnswerNow;

  /// No description provided for @fixEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get fixEdit;

  /// No description provided for @fixSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get fixSave;

  /// No description provided for @backToApplication.
  ///
  /// In en, this message translates to:
  /// **'Back to application'**
  String get backToApplication;

  /// No description provided for @nextFix.
  ///
  /// In en, this message translates to:
  /// **'Next fix'**
  String get nextFix;

  /// No description provided for @noChecksLeft.
  ///
  /// In en, this message translates to:
  /// **'No checks left for this job'**
  String get noChecksLeft;

  /// No description provided for @buyAnotherCheck.
  ///
  /// In en, this message translates to:
  /// **'Buy another check'**
  String get buyAnotherCheck;

  /// No description provided for @nothingToFix.
  ///
  /// In en, this message translates to:
  /// **'Nothing to fix for this job'**
  String get nothingToFix;

  /// No description provided for @allFixesAdded.
  ///
  /// In en, this message translates to:
  /// **'✓ All {count} fixes added'**
  String allFixesAdded(int count);

  /// No description provided for @fixesProgress.
  ///
  /// In en, this message translates to:
  /// **'{added} of {total} added · {left} left'**
  String fixesProgress(int added, int total, int left);

  /// No description provided for @previewLockedLine.
  ///
  /// In en, this message translates to:
  /// **'Free preview · {count, plural, =1{1 more fix is locked} other{{count} more fixes are locked}}'**
  String previewLockedLine(num count);

  /// No description provided for @unlockShort.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockShort;

  /// No description provided for @lockedFixesCard.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more fix for this job is locked} other{{count} more fixes for this job are locked}}'**
  String lockedFixesCard(num count);

  /// No description provided for @applicationImproved.
  ///
  /// In en, this message translates to:
  /// **'Your application is improved'**
  String get applicationImproved;

  /// No description provided for @improvedCoverLetter.
  ///
  /// In en, this message translates to:
  /// **'Cover letter'**
  String get improvedCoverLetter;

  /// No description provided for @improvedCv.
  ///
  /// In en, this message translates to:
  /// **'CV for this job'**
  String get improvedCv;

  /// No description provided for @improvedWhat.
  ///
  /// In en, this message translates to:
  /// **'improved'**
  String get improvedWhat;

  /// No description provided for @improvedAnswersLabel.
  ///
  /// In en, this message translates to:
  /// **'Employer\'s questions'**
  String get improvedAnswersLabel;

  /// No description provided for @improvedAnswersValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 answer} other{{count} answers}}'**
  String improvedAnswersValue(num count);

  /// No description provided for @scoreBeforeChanges.
  ///
  /// In en, this message translates to:
  /// **'{score}/100 was your score before these changes.'**
  String scoreBeforeChanges(int score);

  /// No description provided for @improvedTag.
  ///
  /// In en, this message translates to:
  /// **'Improved'**
  String get improvedTag;

  /// No description provided for @openAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Open analysis'**
  String get openAnalysis;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'A new version is ready'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Update Ajiriwa to get the latest improvements and fixes.'**
  String get updateAvailableBody;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Please update Ajiriwa'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This version of Ajiriwa is no longer supported. Update to keep finding and applying for jobs.'**
  String get updateRequiredBody;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'sw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sw':
      return AppLocalizationsSw();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
