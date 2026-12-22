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

  @override
  String get greetingMorning => 'Good Morning';

  @override
  String get greetingAfternoon => 'Good Afternoon';

  @override
  String get greetingEvening => 'Good Evening';

  @override
  String get recommendedForYou => 'Recommended for You';

  @override
  String get seeAll => 'See All';

  @override
  String get viewAll => 'View All';

  @override
  String get notifications => 'Notifications';

  @override
  String get defaultCv => 'Default CV';

  @override
  String get noRecommendationsTitle => 'No recommendations yet';

  @override
  String get noRecommendationsMessage => 'Complete your profile to get matches';

  @override
  String get badgeNew => 'New';

  @override
  String get badgeLastDay => 'Last day';

  @override
  String get noApplicationsTitle => 'No applications yet';

  @override
  String get noApplicationsMessage =>
      'Start applying to jobs above to track your progress here.';

  @override
  String get jobNoLongerAvailable => 'Job no longer available';

  @override
  String get tryAgain => 'Try again';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get autoApplyOnTitle => 'Auto-Apply is on';

  @override
  String get autoApplyOffTitle => 'Let Auto-Apply send applications for you';

  @override
  String get autoApplyWaiting => 'We\'ll apply to matching jobs for you';

  @override
  String get autoApplySetupHint =>
      'Set it up once and it applies to matching jobs.';

  @override
  String get manage => 'Manage';

  @override
  String get setUp => 'Set up';

  @override
  String get getStarted => 'Get started';

  @override
  String get stepProfile => 'Complete your profile';

  @override
  String get stepAlert => 'Set a job alert';

  @override
  String get stepApply => 'Apply for your first job';

  @override
  String get slowConnection => 'Slow connection. Still trying.';

  @override
  String get offlineJobs =>
      'You\'re offline. Showing the jobs from your last visit.';

  @override
  String get jobDetailsTitle => 'Job Details';

  @override
  String get aboutThisJob => 'About this job';

  @override
  String get shareJob => 'Share job';

  @override
  String get saveJob => 'Save job';

  @override
  String get removeFromSaved => 'Remove from saved';

  @override
  String get optimizeCvForJob => 'Optimize CV for this Job';

  @override
  String get applyNow => 'Apply Now';

  @override
  String get viewApplication => 'View Application';

  @override
  String get closedLabel => 'Closed';

  @override
  String get checkingEligibility => 'Checking Eligibility';

  @override
  String get completeProfileToApply => 'Complete Profile to Apply';

  @override
  String get submittingApplication => 'Submitting Application';

  @override
  String get loginRequiredTitle => 'Login Required';

  @override
  String get loginRequiredMessage =>
      'You need to be logged in to apply for this job.';

  @override
  String get loginLabel => 'Login';

  @override
  String get browseJobsTitle => 'Browse Jobs';

  @override
  String get jobAlertsTooltip => 'Job alerts';

  @override
  String get searchJobsHint => 'Search jobs...';

  @override
  String get alertMeToJobs => 'Alert me to jobs like these';

  @override
  String get clear => 'Clear';

  @override
  String get apply => 'Apply';

  @override
  String get clearAll => 'Clear All';

  @override
  String get viewSaved => 'View Saved';

  @override
  String get undo => 'Undo';

  @override
  String get couldntLoadJobs => 'Couldn\'t load jobs';

  @override
  String get checkConnection => 'Check your connection and try again.';

  @override
  String get noJobsFound => 'No jobs found';

  @override
  String get jobDetailsUnavailable => 'Job details not available';

  @override
  String get filterByLocation => 'Filter by Location';

  @override
  String get enterLocation => 'Enter location';

  @override
  String get filterByJobType => 'Filter by Job Type';

  @override
  String get filterBySalary => 'Filter by Salary';

  @override
  String get minimumSalary => 'Minimum Salary';

  @override
  String get maximumSalary => 'Maximum Salary';

  @override
  String get enterMinimumSalary => 'Enter minimum salary';

  @override
  String get enterMaximumSalary => 'Enter maximum salary';

  @override
  String get closesToday => 'Closes today';

  @override
  String get closesTomorrow => 'Closes tomorrow';

  @override
  String profileCompleteNudge(int percent) {
    return 'Profile $percent% complete — tap to finish';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String autoApplySent(int count) {
    return 'Sent $count for you so far';
  }

  @override
  String unfinishedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count applications you have not finished.',
      one: 'You have 1 application you have not finished.',
    );
    return '$_temp0';
  }

  @override
  String stepsDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String closesInDays(int count) {
    return 'Closes in $count days';
  }

  @override
  String closesOnDay(String day) {
    return 'Closes $day';
  }

  @override
  String jobAddedToSaved(String title) {
    return '$title added to saved jobs';
  }

  @override
  String jobRemovedFromSaved(String title) {
    return '$title removed from saved jobs';
  }

  @override
  String filterSearch(String value) {
    return 'Search: $value';
  }

  @override
  String filterLocation(String value) {
    return 'Location: $value';
  }

  @override
  String filterType(String value) {
    return 'Type: $value';
  }

  @override
  String filterCategory(String value) {
    return 'Category: $value';
  }

  @override
  String filterIndustry(String value) {
    return 'Industry: $value';
  }

  @override
  String filterSalary(String value) {
    return 'Salary: $value';
  }

  @override
  String errorSavingJob(String message) {
    return 'Couldn\'t save this job: $message';
  }

  @override
  String errorUnsavingJob(String message) {
    return 'Couldn\'t remove this job from saved: $message';
  }

  @override
  String salaryMin(String value) {
    return 'Min: $value';
  }

  @override
  String salaryMax(String value) {
    return 'Max: $value';
  }

  @override
  String get close => 'Close';

  @override
  String get applyForJob => 'Apply for Job';

  @override
  String get jobPastDeadline =>
      'This job is past its deadline and no longer accepting applications.';

  @override
  String get jobNotActive =>
      'This job is no longer active and not accepting applications.';

  @override
  String get screeningQuestions => 'Screening Questions';

  @override
  String get coverLetterRequired => 'Cover Letter (required)';

  @override
  String get refineWithAi => 'Refine with AI';

  @override
  String get writeItForMe => 'Write it for me';

  @override
  String get certificatesOptional => 'Certificates (optional)';

  @override
  String get certificatesHint =>
      'Tick any you want to attach to your application:';

  @override
  String get submittingEllipsis => 'Submitting Application...';

  @override
  String get applicationSentTitle => 'Application Sent Successfully!';

  @override
  String get browseMoreJobs => 'Browse More Jobs';

  @override
  String get navigatingToStatus => 'Navigating to Application Status...';

  @override
  String get viewApplicationStatus => 'View Application Status';

  @override
  String get alreadyAppliedTitle => 'You Have Already Applied';

  @override
  String get jobNotAvailable => 'Job Not Available';

  @override
  String get enterNumber => 'Enter a number';

  @override
  String get enterAnswer => 'Enter your answer here...';

  @override
  String get noOptions => 'No options available';

  @override
  String get pickDate => 'Pick a Date';

  @override
  String get fileUploadSoon => 'File upload will be implemented in the future';

  @override
  String get uploadFile => 'Upload File';

  @override
  String get analyzeMyApplication => 'Analyze My Application';

  @override
  String get submitApplication => 'Submit Application';

  @override
  String get pleaseWriteCoverLetter =>
      'Please write a cover letter, or tap \"Write it for me\".';

  @override
  String get yourCv => 'Your CV';

  @override
  String get applyWithWhichCv => 'Apply with which CV?';

  @override
  String get profileSwitched =>
      'Profile switched. Tap Apply Now to continue with it.';

  @override
  String get refineInstruction =>
      'Tell AI how you want to refine your cover letter:';

  @override
  String get refineHint =>
      'e.g., Make it more formal, emphasize my leadership skills, etc.';

  @override
  String get refine => 'Refine';

  @override
  String get coverLetterGenerated => 'Cover letter generated successfully!';

  @override
  String get coverLetterPlaceholder => 'Write your cover letter here...';

  @override
  String get cvYouWillSend => 'CV you will send';

  @override
  String get preview => 'Preview';

  @override
  String get change => 'Change';

  @override
  String get applicationAnalysis => 'Application Analysis';

  @override
  String get noAnalysisTitle => 'No analysis yet for this job';

  @override
  String get noAnalysisMessage =>
      'Go to the apply form, fill in your cover letter and screening answers, then tap \"Analyze My Application\" to get AI-powered feedback.';

  @override
  String get backToJob => 'Back to Job';

  @override
  String get analysisNotOn => 'Subscription Required';

  @override
  String get analysisFailed => 'Analysis Failed';

  @override
  String get analysisNotSwitchedOn =>
      'Pre-application analysis isn\'t switched on for your account.';

  @override
  String get viewPlans => 'View Plans';

  @override
  String get strengths => 'Strengths';

  @override
  String get toImprove => 'To improve';

  @override
  String get matchedKeywords => 'Matched Keywords';

  @override
  String get missingKeywords => 'Missing Keywords';

  @override
  String get onlyAddSkills => 'Only add skills you really have.';

  @override
  String get addSkillsIHave => 'Add skills I have';

  @override
  String get improveMyApplication => 'Improve my application';

  @override
  String get analyzing => 'Analyzing your application...';

  @override
  String get analyzingDetail =>
      'Our AI is reviewing your profile and application against the job requirements.';

  @override
  String get likelihoodHigh => 'High';

  @override
  String get likelihoodMedium => 'Medium';

  @override
  String get likelihoodLow => 'Low';

  @override
  String applicationSentMessage(String job) {
    return 'Your application for $job has been submitted.';
  }

  @override
  String alreadyAppliedMessage(String job) {
    return 'You have already submitted an application for $job.';
  }

  @override
  String applicationIdLabel(String id) {
    return 'Application ID: $id';
  }

  @override
  String appliedOnLabel(String date) {
    return 'Applied on: $date';
  }

  @override
  String selectedDate(String date) {
    return 'Selected date: $date';
  }

  @override
  String selectedFile(String name) {
    return 'Selected file: $name';
  }

  @override
  String pleaseSelectOption(int n) {
    return 'Please select an answer for question $n';
  }

  @override
  String pleaseAnswerQuestion(int n) {
    return 'Please answer question $n';
  }

  @override
  String answerMinimum(int n, String min) {
    return 'The answer for question $n must be at least $min';
  }

  @override
  String pleaseEnterValidNumber(int n) {
    return 'Please enter a valid number for question $n';
  }

  @override
  String coverLetterFailed(String message) {
    return 'Failed to generate cover letter: $message';
  }

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String shortlistChance(String value) {
    return 'Shortlist chance: $value';
  }

  @override
  String get theJob => 'the job';

  @override
  String get thisJob => 'this job';

  @override
  String get preferences => 'Preferences';

  @override
  String get aaPreferencesLocked =>
      'You can set these once Auto-Apply is on for your account.';

  @override
  String get recentlyApplied => 'Recently applied';

  @override
  String get aaNothingYet =>
      'Nothing yet. We\'ll list every job we apply to for you here.';

  @override
  String get aaTurnOnHint =>
      'Turn on Auto-Apply and the jobs we apply to will appear here.';

  @override
  String get notSwitchedOn => 'This isn\'t switched on for your account.';

  @override
  String get aaOffDescription =>
      'Off. Turn it on and we apply to matching jobs for you.';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get total => 'Total';

  @override
  String get matchStyle => 'Match style';

  @override
  String get matchStyleQuestion =>
      'How closely should a job match your profile before we apply?';

  @override
  String get jobPreferences => 'Job preferences';

  @override
  String get jobTitles => 'Job titles';

  @override
  String get leaveEmptyAll => 'Leave empty to apply to all.';

  @override
  String get locations => 'Locations';

  @override
  String get locationExample => 'e.g. Dar es Salaam';

  @override
  String get leaveEmptyLocations => 'Leave empty to apply to all locations.';

  @override
  String get industries => 'Industries';

  @override
  String get leaveEmptyIndustries => 'Leave empty to apply to all industries.';

  @override
  String get remoteJobsOnly => 'Remote jobs only';

  @override
  String get filters => 'Filters';

  @override
  String get filtersSubtitle => 'Companies and keywords to include or skip';

  @override
  String get excludedCompanies => 'Excluded companies';

  @override
  String get companyExample => 'e.g. Acme Corp';

  @override
  String get weSkipCompanies => 'We skip jobs from these companies.';

  @override
  String get keywordsInclude => 'Keywords to include';

  @override
  String get onlyApplyContaining =>
      'Only apply to jobs whose description contains these words.';

  @override
  String get keywordsExclude => 'Keywords to exclude';

  @override
  String get skipContaining =>
      'Skip jobs whose description contains these words.';

  @override
  String get maxPerDay => 'Maximum per day';

  @override
  String get tailorCv => 'Tailor my CV for each job';

  @override
  String get tailorCvHint =>
      'AI adjusts your CV\'s wording to each job before applying.';

  @override
  String get coverLetterInstructions => 'Cover letter instructions';

  @override
  String get coverLetterInstructionsHint =>
      'Tone, style, or points to emphasise';

  @override
  String get sendFollowUp => 'Send a follow-up';

  @override
  String get followUpAfter => 'Follow up after';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get activateAutoApply => 'Activate Auto-Apply';

  @override
  String get activateIntro =>
      'Two quick questions and you are done. You can change these any time.';

  @override
  String get whatRoles => 'What kind of roles are you looking for?';

  @override
  String get weWillPrioritise =>
      'We\'ll prioritise jobs with titles like these. Leave empty to apply to all.';

  @override
  String get activate => 'Activate';

  @override
  String get matchBefore => 'How closely should jobs match before we apply?';

  @override
  String get aaSent => 'Sent';

  @override
  String get aaUnderReview => 'Under review';

  @override
  String get aaInterview => 'Interview';

  @override
  String get matchPrecise => 'Precise';

  @override
  String get matchPreciseDescription =>
      'Only near-perfect fits. Fewer, highly targeted applications.';

  @override
  String get matchBalanced => 'Balanced';

  @override
  String get matchBalancedDescription =>
      'Strong matches in your field — a good mix of quality and volume.';

  @override
  String get matchBroad => 'Broad';

  @override
  String get matchBroadDescription =>
      'Also include closely related roles. The most applications.';

  @override
  String get newAlertTooltip => 'New alert';

  @override
  String get newAlert => 'New Alert';

  @override
  String get noAlertsTitle => 'No job alerts yet';

  @override
  String get noAlertsMessage =>
      'Create an alert and we\'ll notify you when matching jobs are posted.';

  @override
  String get createAlert => 'Create Alert';

  @override
  String get remote => 'Remote';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAlert => 'Delete Alert';

  @override
  String get editJobAlert => 'Edit Job Alert';

  @override
  String get createJobAlert => 'Create Job Alert';

  @override
  String get alertName => 'Alert Name *';

  @override
  String get alertNameHint => 'e.g. Software Jobs in Dar';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get keywords => 'Keywords';

  @override
  String get keywordsHint => 'Separate multiple keywords with commas';

  @override
  String get locationLabel => 'Location';

  @override
  String get remoteOnly => 'Remote only';

  @override
  String get updateAlert => 'Update Alert';

  @override
  String get couldntLoadSettings => 'We couldn\'t load your settings.';

  @override
  String get saved => 'Saved';

  @override
  String get couldntSaveThat => 'Couldn\'t save that. Please try again.';

  @override
  String get nsIntro =>
      'Choose which updates are sent to your phone. Everything still appears in your notifications list.';

  @override
  String get nsJobAlertsSub => 'New jobs that match your profile';

  @override
  String get applicationUpdates => 'Application Updates';

  @override
  String get nsApplicationUpdatesSub => 'Changes to your job applications';

  @override
  String get messages => 'Messages';

  @override
  String get nsMessagesSub => 'New messages from employers';

  @override
  String get passwordUpdated => 'Password updated successfully';

  @override
  String get updateYourPassword => 'Update your password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get enterCurrentPassword => 'Please enter your current password';

  @override
  String get newPassword => 'New Password';

  @override
  String get enterNewPassword => 'Please enter a new password';

  @override
  String get passwordMin8 => 'Password must be at least 8 characters';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get confirmYourPassword => 'Please confirm your new password';

  @override
  String get passwordsDontMatch => 'Passwords do not match';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get noFurtherDetails => 'No further details.';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get couldntLoadNotifications => 'Couldn\'t load notifications';

  @override
  String get allCaughtUp => 'You\'re all caught up';

  @override
  String get allCaughtUpMessage =>
      'Updates about your applications, interviews and job alerts will show up here.';

  @override
  String get savedJobs => 'Saved Jobs';

  @override
  String get salaryNotSpecified => 'Salary not specified';

  @override
  String get viewDetails => 'View Details';

  @override
  String get noSavedTitle => 'No saved jobs yet';

  @override
  String get noSavedMessage =>
      'Tap the bookmark on any job to keep it here for later.';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage =>
      'You have changes that haven\'t been saved. If you leave now, they will be lost.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discard => 'Discard';

  @override
  String aaOnDescription(int count) {
    return 'On. We apply to jobs that match your preferences, up to $count a day.';
  }

  @override
  String deleteAlertConfirm(String name) {
    return 'Delete \"$name\"?';
  }
}
