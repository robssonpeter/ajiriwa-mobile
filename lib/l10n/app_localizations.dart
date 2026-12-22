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
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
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
  /// **'Switch Profile'**
  String get switchProfile;

  /// No description provided for @myResume.
  ///
  /// In en, this message translates to:
  /// **'My Resume'**
  String get myResume;

  /// No description provided for @jobSearch.
  ///
  /// In en, this message translates to:
  /// **'Job Search'**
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
  /// **'View Resume'**
  String get viewResume;

  /// No description provided for @editResume.
  ///
  /// In en, this message translates to:
  /// **'Edit Resume'**
  String get editResume;

  /// No description provided for @uploadDocuments.
  ///
  /// In en, this message translates to:
  /// **'Upload Documents'**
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
  /// **'Job Alerts'**
  String get jobAlerts;

  /// No description provided for @jobAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified about matching jobs'**
  String get jobAlertsSubtitle;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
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
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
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
  /// **'My Applications'**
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
  /// **'Browse Jobs'**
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
  /// **'Good Morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get greetingEvening;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for You'**
  String get recommendedForYou;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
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
  /// **'Job Details'**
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
  /// **'Apply Now'**
  String get applyNow;

  /// No description provided for @viewApplication.
  ///
  /// In en, this message translates to:
  /// **'View Application'**
  String get viewApplication;

  /// No description provided for @closedLabel.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedLabel;

  /// No description provided for @checkingEligibility.
  ///
  /// In en, this message translates to:
  /// **'Checking Eligibility'**
  String get checkingEligibility;

  /// No description provided for @completeProfileToApply.
  ///
  /// In en, this message translates to:
  /// **'Complete Profile to Apply'**
  String get completeProfileToApply;

  /// No description provided for @submittingApplication.
  ///
  /// In en, this message translates to:
  /// **'Submitting Application'**
  String get submittingApplication;

  /// No description provided for @loginRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Login Required'**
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
  /// **'Browse Jobs'**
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
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @viewSaved.
  ///
  /// In en, this message translates to:
  /// **'View Saved'**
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
  /// **'Filter by Location'**
  String get filterByLocation;

  /// No description provided for @enterLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter location'**
  String get enterLocation;

  /// No description provided for @filterByJobType.
  ///
  /// In en, this message translates to:
  /// **'Filter by Job Type'**
  String get filterByJobType;

  /// No description provided for @filterBySalary.
  ///
  /// In en, this message translates to:
  /// **'Filter by Salary'**
  String get filterBySalary;

  /// No description provided for @minimumSalary.
  ///
  /// In en, this message translates to:
  /// **'Minimum Salary'**
  String get minimumSalary;

  /// No description provided for @maximumSalary.
  ///
  /// In en, this message translates to:
  /// **'Maximum Salary'**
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
  /// **'Apply for Job'**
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
  /// **'Screening Questions'**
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
  /// **'Submitting Application...'**
  String get submittingEllipsis;

  /// No description provided for @applicationSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Application Sent Successfully!'**
  String get applicationSentTitle;

  /// No description provided for @browseMoreJobs.
  ///
  /// In en, this message translates to:
  /// **'Browse More Jobs'**
  String get browseMoreJobs;

  /// No description provided for @navigatingToStatus.
  ///
  /// In en, this message translates to:
  /// **'Navigating to Application Status...'**
  String get navigatingToStatus;

  /// No description provided for @viewApplicationStatus.
  ///
  /// In en, this message translates to:
  /// **'View Application Status'**
  String get viewApplicationStatus;

  /// No description provided for @alreadyAppliedTitle.
  ///
  /// In en, this message translates to:
  /// **'You Have Already Applied'**
  String get alreadyAppliedTitle;

  /// No description provided for @jobNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Job Not Available'**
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
  /// **'Pick a Date'**
  String get pickDate;

  /// No description provided for @fileUploadSoon.
  ///
  /// In en, this message translates to:
  /// **'File upload will be implemented in the future'**
  String get fileUploadSoon;

  /// No description provided for @uploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload File'**
  String get uploadFile;

  /// No description provided for @analyzeMyApplication.
  ///
  /// In en, this message translates to:
  /// **'Analyze My Application'**
  String get analyzeMyApplication;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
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
  /// **'Application Analysis'**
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
  /// **'Back to Job'**
  String get backToJob;

  /// No description provided for @analysisNotOn.
  ///
  /// In en, this message translates to:
  /// **'Subscription Required'**
  String get analysisNotOn;

  /// No description provided for @analysisFailed.
  ///
  /// In en, this message translates to:
  /// **'Analysis Failed'**
  String get analysisFailed;

  /// No description provided for @analysisNotSwitchedOn.
  ///
  /// In en, this message translates to:
  /// **'Pre-application analysis isn\'t switched on for your account.'**
  String get analysisNotSwitchedOn;

  /// No description provided for @viewPlans.
  ///
  /// In en, this message translates to:
  /// **'View Plans'**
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
  /// **'Matched Keywords'**
  String get matchedKeywords;

  /// No description provided for @missingKeywords.
  ///
  /// In en, this message translates to:
  /// **'Missing Keywords'**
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
