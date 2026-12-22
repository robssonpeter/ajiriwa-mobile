// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navJobs => 'Jobs';

  @override
  String get navApplications => 'Applications';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Profile';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSwahili => 'Kiswahili';

  @override
  String get continueLabel => 'Continue';

  @override
  String get myProfile => 'My Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutConfirm => 'Are you sure you want to log out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get switchProfile => 'Switch Profile';

  @override
  String get myResume => 'My Resume';

  @override
  String get jobSearch => 'Job Search';

  @override
  String get account => 'Account';

  @override
  String get support => 'Support';

  @override
  String get viewResume => 'View Resume';

  @override
  String get editResume => 'Edit Resume';

  @override
  String get uploadDocuments => 'Upload Documents';

  @override
  String get autoApply => 'Auto-Apply';

  @override
  String get autoApplySubtitle => 'Apply to matching jobs automatically';

  @override
  String get jobAlerts => 'Job Alerts';

  @override
  String get jobAlertsSubtitle => 'Get notified about matching jobs';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get changePassword => 'Change Password';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get appearanceSystem => 'Match my phone';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get contactSupport => 'Contact Support';

  @override
  String get aboutAjiriwa => 'About Ajiriwa';

  @override
  String get visitUs => 'Visit us at ajiriwa.net';

  @override
  String get myApplications => 'My Applications';

  @override
  String get tabAll => 'All';

  @override
  String get tabSubmitted => 'Submitted';

  @override
  String get tabDrafts => 'Drafts';

  @override
  String sectionUnfinished(int count) {
    return 'Unfinished ($count)';
  }

  @override
  String get sectionSubmitted => 'Submitted';

  @override
  String get sectionClosedDrafts => 'Closed drafts';

  @override
  String get retry => 'Retry';

  @override
  String get continueApplication => 'Continue';

  @override
  String get autoTag => 'Auto';

  @override
  String get browseJobs => 'Browse Jobs';

  @override
  String get emptySubmittedTitle => 'No submitted applications';

  @override
  String get emptySubmittedMessage =>
      'Applications you submit will show up here.';

  @override
  String get emptyDraftsTitle => 'No drafts';

  @override
  String get emptyDraftsMessage =>
      'Applications you start but do not finish are saved here.';

  @override
  String get emptyApplicationsTitle => 'You haven\'t applied to any jobs yet';

  @override
  String get emptyApplicationsMessage =>
      'Find a job you like and apply in a few taps.';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusApplied => 'Applied';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusShortlisted => 'Shortlisted';

  @override
  String get statusToBeInterviewed => 'To be interviewed';

  @override
  String get statusInterviewed => 'Interviewed';

  @override
  String get statusSelected => 'Selected';

  @override
  String get statusPending => 'Pending';

  @override
  String closedDraftSaved(String when) {
    return 'Closed · draft saved $when';
  }

  @override
  String closesDraftSaved(String day, String when) {
    return 'Closes $day · saved $when';
  }

  @override
  String draftSaved(String when) {
    return 'Draft saved $when';
  }

  @override
  String appliedWhen(String when, String date) {
    return 'Applied $when · $date';
  }

  @override
  String get timeAgoJustNow => 'just now';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }
}
