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
  String get myProfile => 'My profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutConfirm => 'Are you sure you want to log out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get switchProfile => 'Switch profile';

  @override
  String get myResume => 'My resume';

  @override
  String get jobSearch => 'Job search';

  @override
  String get account => 'Account';

  @override
  String get support => 'Support';

  @override
  String get viewResume => 'View resume';

  @override
  String get editResume => 'Edit resume';

  @override
  String get uploadDocuments => 'Upload documents';

  @override
  String get autoApply => 'Auto-Apply';

  @override
  String get autoApplySubtitle => 'Apply to matching jobs automatically';

  @override
  String get jobAlerts => 'Job alerts';

  @override
  String get jobAlertsSubtitle => 'Get notified about matching jobs';

  @override
  String get personalInformation => 'Personal information';

  @override
  String get changePassword => 'Change password';

  @override
  String get notificationSettings => 'Notification settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get appearanceSystem => 'Match my phone';

  @override
  String get helpCenter => 'Help center';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get aboutAjiriwa => 'About Ajiriwa';

  @override
  String get visitUs => 'Visit us at ajiriwa.net';

  @override
  String get myApplications => 'My applications';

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
  String get browseJobs => 'Browse jobs';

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
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get recommendedForYou => 'Recommended for you';

  @override
  String get seeAll => 'See all';

  @override
  String get viewAll => 'View all';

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
  String get jobDetailsTitle => 'Job details';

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
  String get applyNow => 'Apply now';

  @override
  String get viewApplication => 'View application';

  @override
  String get closedLabel => 'Closed';

  @override
  String get checkingEligibility => 'Checking eligibility';

  @override
  String get completeProfileToApply => 'Complete profile to apply';

  @override
  String get submittingApplication => 'Submitting application';

  @override
  String get loginRequiredTitle => 'Login required';

  @override
  String get loginRequiredMessage =>
      'You need to be logged in to apply for this job.';

  @override
  String get loginLabel => 'Login';

  @override
  String get browseJobsTitle => 'Browse jobs';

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
  String get clearAll => 'Clear all';

  @override
  String get viewSaved => 'View saved';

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
  String get filterByLocation => 'Filter by location';

  @override
  String get enterLocation => 'Enter location';

  @override
  String get filterByJobType => 'Filter by job type';

  @override
  String get filterBySalary => 'Filter by salary';

  @override
  String get minimumSalary => 'Minimum salary';

  @override
  String get maximumSalary => 'Maximum salary';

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
  String get applyForJob => 'Apply for job';

  @override
  String get jobPastDeadline =>
      'This job is past its deadline and no longer accepting applications.';

  @override
  String get jobNotActive =>
      'This job is no longer active and not accepting applications.';

  @override
  String get screeningQuestions => 'Screening questions';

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
  String get submittingEllipsis => 'Submitting application...';

  @override
  String get applicationSentTitle => 'Application sent successfully!';

  @override
  String get browseMoreJobs => 'Browse more jobs';

  @override
  String get navigatingToStatus => 'Navigating to application status...';

  @override
  String get viewApplicationStatus => 'View application status';

  @override
  String get alreadyAppliedTitle => 'You have already applied';

  @override
  String get jobNotAvailable => 'Job not available';

  @override
  String get enterNumber => 'Enter a number';

  @override
  String get enterAnswer => 'Enter your answer here...';

  @override
  String get noOptions => 'No options available';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get fileUploadSoon => 'File upload will be implemented in the future';

  @override
  String get uploadFile => 'Upload file';

  @override
  String get analyzeMyApplication => 'Analyze my application';

  @override
  String get submitApplication => 'Submit application';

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
  String get applicationAnalysis => 'Application analysis';

  @override
  String get noAnalysisTitle => 'No analysis yet for this job';

  @override
  String get noAnalysisMessage =>
      'Go to the apply form, fill in your cover letter and screening answers, then tap \"Analyze My Application\" to get AI-powered feedback.';

  @override
  String get backToJob => 'Back to job';

  @override
  String get analysisNotOn => 'Subscription required';

  @override
  String get analysisFailed => 'Analysis failed';

  @override
  String get analysisNotSwitchedOn =>
      'Pre-application analysis isn\'t switched on for your account.';

  @override
  String get viewPlans => 'View plans';

  @override
  String get strengths => 'Strengths';

  @override
  String get toImprove => 'To improve';

  @override
  String get matchedKeywords => 'Matched keywords';

  @override
  String get missingKeywords => 'Missing keywords';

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
  String get newAlert => 'New alert';

  @override
  String get noAlertsTitle => 'No job alerts yet';

  @override
  String get noAlertsMessage =>
      'Create an alert and we\'ll notify you when matching jobs are posted.';

  @override
  String get createAlert => 'Create alert';

  @override
  String get remote => 'Remote';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAlert => 'Delete alert';

  @override
  String get editJobAlert => 'Edit job alert';

  @override
  String get createJobAlert => 'Create job alert';

  @override
  String get alertName => 'Alert name *';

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
  String get updateAlert => 'Update alert';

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
  String get applicationUpdates => 'Application updates';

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
  String get currentPassword => 'Current password';

  @override
  String get enterCurrentPassword => 'Please enter your current password';

  @override
  String get newPassword => 'New password';

  @override
  String get enterNewPassword => 'Please enter a new password';

  @override
  String get passwordMin8 => 'Password must be at least 8 characters';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get confirmYourPassword => 'Please confirm your new password';

  @override
  String get passwordsDontMatch => 'Passwords do not match';

  @override
  String get updatePassword => 'Update password';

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
  String get savedJobs => 'Saved jobs';

  @override
  String get salaryNotSpecified => 'Salary not specified';

  @override
  String get viewDetails => 'View details';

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

  @override
  String get sectionPersonalInfo => 'Personal info';

  @override
  String get sectionCareerObjective => 'Career objective';

  @override
  String get sectionExperience => 'Experience';

  @override
  String get sectionEducation => 'Education';

  @override
  String get sectionSkills => 'Skills';

  @override
  String get sectionLanguages => 'Languages';

  @override
  String get sectionCertifications => 'Certifications';

  @override
  String get sectionReferees => 'Referees';

  @override
  String get sections => 'Sections';

  @override
  String get profileBuilder => 'Profile builder';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get required => 'Required';

  @override
  String get country => 'Country';

  @override
  String get present => 'Present';

  @override
  String get current => 'Current';

  @override
  String get personalSaved => 'Personal information saved!';

  @override
  String get personalSub => 'Your basic contact and identity details';

  @override
  String get firstNameLabel => 'First name *';

  @override
  String get lastNameLabel => 'Last name *';

  @override
  String get headline => 'Professional title / headline';

  @override
  String get headlineHint => 'e.g. Senior Software Engineer';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get whereBased => 'Where are you based?';

  @override
  String get address => 'Address';

  @override
  String get personalDetails => 'Personal details';

  @override
  String get optionalDemographic => 'Optional demographic information';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get professionalSuggestions => 'Professional suggestions';

  @override
  String get tapOptionYouLike =>
      'Tap the option you like. You can edit it afterwards.';

  @override
  String get personaliseThis => 'Personalise this';

  @override
  String get useThis => 'Use this';

  @override
  String get refineSuggestion => 'Refine suggestion';

  @override
  String get provideDetails =>
      'Provide a few more details to personalize this objective:';

  @override
  String get complete => 'Complete';

  @override
  String get careerSaved => 'Career objective saved!';

  @override
  String get careerObjectiveSub => 'A brief summary of your professional goals';

  @override
  String get careerHint =>
      'Write a compelling summary that highlights your skills, experience, and career goals.';

  @override
  String get getSuggestions => 'Get suggestions';

  @override
  String get careerPlaceholder =>
      'Write your career objective or personal summary here...';

  @override
  String get aiExperienceSuggestions => 'AI experience suggestions';

  @override
  String get chooseRefinedRole => 'Choose a refined description for your role.';

  @override
  String get addWorkExperience => 'Add work experience';

  @override
  String get editWorkExperience => 'Edit work experience';

  @override
  String get jobTitleLabel => 'Job title *';

  @override
  String get companyLabel => 'Company *';

  @override
  String get startDateLabel => 'Start date *';

  @override
  String get endDateLabel => 'End date *';

  @override
  String get currentlyWorkHere => 'I currently work here';

  @override
  String get description => 'Description';

  @override
  String get saveExperience => 'Save experience';

  @override
  String get deleteExperience => 'Delete experience';

  @override
  String get experienceAdded => 'Experience added!';

  @override
  String get experienceUpdated => 'Experience updated!';

  @override
  String get experienceRemoved => 'Experience removed!';

  @override
  String get workExperience => 'Work experience';

  @override
  String get workExperienceSub => 'Add your professional work history';

  @override
  String get noExperienceTitle => 'No work experience added yet';

  @override
  String get noExperienceHint =>
      'Tap the button below to add your first experience';

  @override
  String get addExperience => 'Add experience';

  @override
  String get aiEducationSuggestions => 'AI education suggestions';

  @override
  String get chooseRefinedEducation =>
      'Choose a refined description for your education.';

  @override
  String get addEducation => 'Add education';

  @override
  String get editEducation => 'Edit education';

  @override
  String get institutionLabel => 'Institution / school *';

  @override
  String get degreeLabel => 'Degree / qualification *';

  @override
  String get fieldOfStudy => 'Field of study';

  @override
  String get educationLevel => 'Education level';

  @override
  String get startYearLabel => 'Start year *';

  @override
  String get endYearLabel => 'End year *';

  @override
  String get enterValidYear => 'Enter a valid year';

  @override
  String get currentlyStudying => 'Currently studying here';

  @override
  String get mustBeAfterStart => 'Must be after start year';

  @override
  String get saveEducation => 'Save education';

  @override
  String get deleteEducation => 'Delete education';

  @override
  String get educationAdded => 'Education added!';

  @override
  String get educationUpdated => 'Education updated!';

  @override
  String get educationRemoved => 'Education removed!';

  @override
  String get educationSub => 'Your academic qualifications and training';

  @override
  String get noEducationTitle => 'No education added yet';

  @override
  String get noEducationHint =>
      'Tap the button below to add your qualifications';

  @override
  String get addSkill => 'Add skill';

  @override
  String get editSkill => 'Edit skill';

  @override
  String get skillNameLabel => 'Skill name *';

  @override
  String get skillNameHint => 'e.g. Flutter, Python, Project Management';

  @override
  String get proficiencyLevel => 'Proficiency level';

  @override
  String get saveSkill => 'Save skill';

  @override
  String get removeSkill => 'Remove skill';

  @override
  String get deleteSkill => 'Delete skill';

  @override
  String get skillAdded => 'Skill added!';

  @override
  String get skillUpdated => 'Skill updated!';

  @override
  String get skillRemoved => 'Skill removed!';

  @override
  String get skillsSub => 'Highlight your key professional skills';

  @override
  String get noSkillsTitle => 'No skills added yet';

  @override
  String get skillsTapHint => 'Tap a skill to change it or remove it';

  @override
  String get addLanguage => 'Add language';

  @override
  String get editLanguage => 'Edit language';

  @override
  String get languageNameLabel => 'Language *';

  @override
  String get overallLevel => 'Overall level';

  @override
  String get proficiencyBreakdown => 'Proficiency breakdown';

  @override
  String get listening => 'Listening';

  @override
  String get speaking => 'Speaking';

  @override
  String get reading => 'Reading';

  @override
  String get writing => 'Writing';

  @override
  String get saveLanguage => 'Save language';

  @override
  String get deleteLanguage => 'Delete language';

  @override
  String get languageAdded => 'Language added!';

  @override
  String get languageUpdated => 'Language updated!';

  @override
  String get languageRemoved => 'Language removed!';

  @override
  String get languagesSub => 'Languages you speak and your proficiency';

  @override
  String get noLanguagesTitle => 'No languages added yet';

  @override
  String get addCertificationAward => 'Add certification / award';

  @override
  String get editCertificationAward => 'Edit certification / award';

  @override
  String get awardNameLabel => 'Award / certification name *';

  @override
  String get issuerLabel => 'Issuing organisation *';

  @override
  String get dateIssued => 'Date issued';

  @override
  String get industry => 'Industry';

  @override
  String get currentAttachment => 'Current attachment';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get changeFile => 'Change file';

  @override
  String get deleteAward => 'Delete award';

  @override
  String get certificationAdded => 'Certification added!';

  @override
  String get certificationUpdated => 'Certification updated!';

  @override
  String get certificationRemoved => 'Certification removed!';

  @override
  String get certificationsSub =>
      'Professional certifications, awards and achievements';

  @override
  String get noCertificationsTitle => 'No certifications added yet';

  @override
  String get noCertificationsHint =>
      'Add your professional certifications and awards';

  @override
  String get addCertification => 'Add certification';

  @override
  String get addReferee => 'Add referee';

  @override
  String get editReferee => 'Edit referee';

  @override
  String get fullNameLabel => 'Full name *';

  @override
  String get positionLabel => 'Position / title *';

  @override
  String get refCompanyLabel => 'Company / organisation *';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get relationship => 'Relationship';

  @override
  String get relationshipHint => 'e.g. Former Manager, Colleague';

  @override
  String get saveReferee => 'Save referee';

  @override
  String get deleteReferee => 'Delete referee';

  @override
  String get refereeAdded => 'Referee added!';

  @override
  String get refereeUpdated => 'Referee updated!';

  @override
  String get refereeRemoved => 'Referee removed!';

  @override
  String get refereesSub => 'Professional references who can vouch for you';

  @override
  String get noRefereesTitle => 'No referees added yet';

  @override
  String get noRefereesHint =>
      'Add professional references who can vouch for your work';

  @override
  String get doneViewProfile => 'Done – view profile';

  @override
  String get refresh => 'Refresh';

  @override
  String get errorLoadingResume => 'Error loading resume';

  @override
  String get download => 'Download';

  @override
  String get changeTheme => 'Change theme';

  @override
  String get chooseCvTheme => 'Choose CV theme';

  @override
  String get noInternetCheck =>
      'No internet connection. Please check your network settings and try again.';

  @override
  String get authTokenMissing =>
      'Authentication token not found. Please log in again.';

  @override
  String get resumeNetworkError =>
      'Network error: Unable to connect to server. Please check your internet connection.';

  @override
  String get resumeTimeout =>
      'Request timed out. The server is taking too long to respond.';

  @override
  String get sessionExpired =>
      'Authentication error: Your session has expired. Please log in again.';

  @override
  String get accessDenied =>
      'Access denied: You do not have permission to view this resume.';

  @override
  String get resumeNotFound =>
      'Resume not found: The requested resume does not exist.';

  @override
  String get serverError =>
      'Server error: Something went wrong on our servers. Please try again later.';

  @override
  String get checkingResumeStatus => 'Checking resume status...';

  @override
  String get couldNotCheckStatus =>
      'Could not check resume status. Please try again.';

  @override
  String get preparingPdf => 'Preparing your resume PDF...';

  @override
  String get pdfTakingLong =>
      'Resume preparation is taking longer than expected. Please try again in a moment.';

  @override
  String get downloadStarted => 'Resume download started';

  @override
  String get couldNotStartDownload =>
      'Could not start download. Please try again later.';

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String fetchSuggestionsFailed(String error) {
    return 'Failed to fetch suggestions: $error';
  }

  @override
  String completeTemplateFailed(String error) {
    return 'Failed to complete template: $error';
  }

  @override
  String aiFetchFailed(String error) {
    return 'Failed to fetch AI suggestions: $error';
  }

  @override
  String ratingOutOf(int rating) {
    return 'Rating: $rating / 5';
  }

  @override
  String themesCount(int count) {
    return '$count themes';
  }

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get attachmentOptional => 'Attachment (optional)';

  @override
  String get certificationsAndAwards => 'Certifications & awards';

  @override
  String get saving => 'Saving...';

  @override
  String get saveAndContinue => 'Save & continue';

  @override
  String get aiSuggestions => 'AI suggestions';

  @override
  String get achievementsDescription => 'Achievements / description';

  @override
  String get languageNameHint => 'e.g. English, French, Swahili';

  @override
  String removeNamed(String name) {
    return 'Remove \"$name\"?';
  }

  @override
  String optionNumber(int n) {
    return 'Option $n';
  }

  @override
  String removeEducationConfirm(String degree, String institution) {
    return 'Remove \"$degree\" from $institution?';
  }

  @override
  String removeExperienceConfirm(String title, String company) {
    return 'Remove \"$title\" at $company?';
  }

  @override
  String get loginButton => 'Login';

  @override
  String get registerButton => 'Register';

  @override
  String get password => 'Password';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPasswordQ => 'Forgot password?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInSubtitle => 'Sign in to find and apply for jobs';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get forgotInstructions =>
      'Enter your email to receive password reset instructions';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get rememberPasswordQ => 'Remember your password?';

  @override
  String get couldNotOpenLink => 'Could not open the link';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get registerSub =>
      'Find and apply for jobs faster. It takes about a minute.';

  @override
  String get fullName => 'Full name';

  @override
  String get pleaseEnterName => 'Please enter your name';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signIn => 'Sign in';

  @override
  String get tooWeak => 'Too weak';

  @override
  String get okay => 'Okay';

  @override
  String get good => 'Good';

  @override
  String get strong => 'Strong';

  @override
  String get almostThere => 'Almost there';

  @override
  String get addPhoneChoosePassword =>
      'Add your phone number and choose a password.';

  @override
  String get employersUseThis => 'Employers use this to reach you.';

  @override
  String get pleaseEnterPhone => 'Please enter your phone number';

  @override
  String get numberTooShort => 'That number looks too short';

  @override
  String get pleaseChoosePassword => 'Please choose a password';

  @override
  String get useAtLeast8 => 'Use at least 8 characters';

  @override
  String get createAccount => 'Create account';

  @override
  String get termsPrefix => 'By creating an account you agree to our ';

  @override
  String get termsWord => 'Terms';

  @override
  String get termsAnd => ' and ';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get welcomeToAjiriwa => 'Welcome to Ajiriwa';

  @override
  String get cvChoiceIntro =>
      'Employers find you through your CV. Choose how you would like to add yours.';

  @override
  String get uploadMyCv => 'Upload my CV';

  @override
  String get uploadDescription =>
      'We read it and fill in your profile for you. You can review everything afterwards.';

  @override
  String get fastestBadge => 'Fastest · about 1 minute';

  @override
  String get fillMyself => 'I\'ll fill it in myself';

  @override
  String get fillDescription =>
      'Answer a few simple questions, one section at a time.';

  @override
  String get about5Minutes => 'About 5 minutes';

  @override
  String get cvPrivate =>
      'Your CV is private until you apply. You can change anything later.';

  @override
  String get allSet => 'You\'re all set';

  @override
  String get cvReadSuccess =>
      'We read your CV and filled in your profile. Take a quick look, then start finding jobs.';

  @override
  String get addMoreDetails =>
      'Add more details in your profile to increase your chances of being found by employers.';

  @override
  String get reviewEditProfile => 'Review & edit profile';

  @override
  String get uploadYourCv => 'Upload your CV';

  @override
  String get readItFills =>
      'We\'ll read it and fill in your profile. It only takes a moment.';

  @override
  String get supportedFormats =>
      'Supported formats: PDF, DOC, DOCX (max 10 MB)';

  @override
  String get readingCv => 'Reading your CV…';

  @override
  String get tapToChooseCv => 'Tap to choose your CV';

  @override
  String get leavePayment => 'Leave payment?';

  @override
  String get alreadyPaidNote =>
      'If you\'ve already paid, it will still be applied to your account.';

  @override
  String get stay => 'Stay';

  @override
  String get leave => 'Leave';

  @override
  String get securePayment => 'Secure payment';

  @override
  String get paymentStarting => 'Starting your payment…';

  @override
  String get paymentFailedTryAgain =>
      'The payment could not be completed. Please try again.';

  @override
  String get payingFromBalance => 'Paying from your balance…';

  @override
  String get balanceNotConfirmed => 'Your balance payment was not confirmed.';

  @override
  String get openingSecurePage => 'Opening the secure payment page…';

  @override
  String get paymentPageCouldNotOpen => 'The payment page could not be opened.';

  @override
  String get enterMpesaNumber =>
      'Enter your M-Pesa phone number, for example 0712 345 678.';

  @override
  String get checkPhonePin => 'Check your phone and enter your M-Pesa PIN…';

  @override
  String get paymentNotConfirmed => 'The payment was not confirmed.';

  @override
  String get checkingPayment => 'Checking your payment…';

  @override
  String get getPaymentPrompt => 'Get a payment prompt on your phone';

  @override
  String get cardOrMobileMoney => 'Card or other mobile money';

  @override
  String get cardSubtitle => 'Visa, Mastercard and other mobile money services';

  @override
  String get ajiriwaBalance => 'Ajiriwa balance';

  @override
  String get sendRequestToNumber =>
      'We\'ll send a payment request to this number.';

  @override
  String get chooseAnotherWay => 'Choose another way to pay';

  @override
  String get notHeardBack =>
      'We haven\'t heard back yet. If you entered your PIN, your payment will be applied in a moment.';

  @override
  String get paymentReceived => 'Payment received';

  @override
  String get payOnceForJob => 'Pay once for this job. No subscription needed.';

  @override
  String get payOnce => 'Pay once. No subscription needed.';

  @override
  String get upgradeOnWebsite => 'Upgrade on the website';

  @override
  String get notNow => 'Not now';

  @override
  String get notIncluded => 'It isn\'t included in your current plan.';

  @override
  String get notIncludedPayOnce =>
      'It isn\'t included in your current plan. You can pay for just this one use, or get a plan.';

  @override
  String get seeSubscriptionPlans => 'See subscription plans';

  @override
  String get couldntOpenWebsite => 'Couldn\'t open the website.';

  @override
  String get featureCvOptimization => 'CV optimization';

  @override
  String get featureAiCoverLetters => 'AI cover letters';

  @override
  String get featureAnalysis => 'application analysis';

  @override
  String get subscriptionPlans => 'Subscription plans';

  @override
  String get billedMonthly => 'Billed monthly';

  @override
  String get unlockPremium => 'Unlock premium features';

  @override
  String get premiumHint =>
      'Get unlimited CV optimizations, AI cover letters, and more with a premium plan.';

  @override
  String get paymentSuccessful => 'Payment successful!';

  @override
  String get subscriptionActivated => 'Your subscription has been activated.';

  @override
  String get done => 'Done';

  @override
  String get paymentPending => 'Payment pending';

  @override
  String get loadingSecurePayment => 'Loading secure payment...';

  @override
  String get exitPayment => 'Exit payment?';

  @override
  String get exitPaymentMessage =>
      'Are you sure you want to exit? Your payment may not be completed.';

  @override
  String get exit => 'Exit';

  @override
  String get optimizationStarted =>
      'Optimization started! This may take ~30 seconds.';

  @override
  String get tailorHero => 'Tailor your CV to match job requirements';

  @override
  String get refinementHint => 'Optional: Add refinement instructions...';

  @override
  String get optimizeMyCv => 'Optimize My CV for this Job';

  @override
  String get generatePdf => 'Generate PDF';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusProcessing => 'Processing';

  @override
  String get statusFailed => 'Failed';

  @override
  String get deleteOptimization => 'Delete optimization';

  @override
  String get deleteOptimizationConfirm =>
      'Are you sure you want to delete this CV optimization?';

  @override
  String get cvEmptyForJob =>
      'Your tailored CVs for this job will appear here.';

  @override
  String get cvEmptyGeneral =>
      'Open a job and tap \"Optimize CV for this Job\" to tailor your CV to it.';

  @override
  String get optimizedReady => 'Your optimized CV is ready!';

  @override
  String get tapToOpenPdf => 'Tap below to open the PDF';

  @override
  String get openPdf => 'Open PDF';

  @override
  String get aiOptimizing => 'AI is optimizing your CV...';

  @override
  String get applicationWithdrawn => 'Application withdrawn successfully';

  @override
  String get applicationDetails => 'Application details';

  @override
  String get couldntLoadApplication => 'Couldn\'t load this application';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get applicationStatusTitle => 'Application status';

  @override
  String get draftSavedLabel => 'Draft saved';

  @override
  String get appliedOnShort => 'Applied on';

  @override
  String get coverLetter => 'Cover letter';

  @override
  String get attachedDocuments => 'Attached documents';

  @override
  String get statusHistory => 'Status history';

  @override
  String get processingDots => 'Processing...';

  @override
  String get withdrawApplication => 'Withdraw application';

  @override
  String get interviewFaceToFace => 'Face to face';

  @override
  String get interviewTelephone => 'Telephone';

  @override
  String get interviewVirtual => 'Virtual';

  @override
  String get interview => 'Interview';

  @override
  String get interviewScheduled => 'Interview scheduled';

  @override
  String get virtualMeetingLink => 'Virtual meeting link available';

  @override
  String get preparationTips => 'Preparation tips';

  @override
  String get likelyQuestions => 'Likely questions';

  @override
  String get questionsToAsk => 'Questions to ask';

  @override
  String get refreshTips => 'Refresh tips';

  @override
  String get generatingTips => 'Generating personalised tips...';

  @override
  String get tipsIntro =>
      'Get AI-powered tips, likely interview questions, and smart questions to ask the interviewer.';

  @override
  String get generatePrepTips => 'Generate prep tips';

  @override
  String get withdrawConfirm =>
      'Withdraw this application? It will be removed from your applications and cannot be undone. If the employer already got it by email, we cannot take that email back.';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get finishBeforeCloses => 'Finish and submit before the job closes.';

  @override
  String get jobClosedDraft =>
      'This job has closed, so this draft can no longer be submitted.';

  @override
  String get continueApplicationLong => 'Continue application';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get jobDetailsNotLoaded => 'Error: Job details not loaded';

  @override
  String get jobDetailsNotAvailable => 'Error: Job details not available';

  @override
  String get applicationUrlMissing => 'Error: Application URL not available';

  @override
  String get jobApplicationTitle => 'Job application';

  @override
  String get applicationInstructions => 'Application instructions';

  @override
  String get followedInstructions => 'I followed the instructions';

  @override
  String get appliedViaInstructions => 'Applied via instructions';

  @override
  String get invalidJobId => 'Error: invalid job ID';

  @override
  String get applicationEmailMissing =>
      'Error: Application email not available';

  @override
  String get applicationSubmitted => 'Application submitted';

  @override
  String get applicationSubmittedSuccess =>
      'Your application has been submitted successfully.';

  @override
  String get ok => 'OK';

  @override
  String get failedToLoadPage => 'Failed to load webpage';

  @override
  String get didYouApply => 'Did you apply?';

  @override
  String get didYouCompleteExternal =>
      'Did you complete the application on the external website?';

  @override
  String get noIDidnt => 'No, I didn\'t';

  @override
  String get yesIApplied => 'Yes, I applied';

  @override
  String niceToMeetYou(String name) {
    return 'Nice to meet you, $name';
  }

  @override
  String welcomeName(String name) {
    return 'Welcome, $name';
  }

  @override
  String balanceAvailable(String amount) {
    return 'Available: $amount';
  }

  @override
  String balanceNotEnough(String amount) {
    return 'Not enough: you have $amount';
  }

  @override
  String payAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String payAmountOnce(String amount) {
    return 'Pay $amount once';
  }

  @override
  String unlockFeature(String feature) {
    return 'Unlock $feature';
  }

  @override
  String featureNotSwitchedOn(String feature) {
    return '$feature isn\'t switched on for your account.';
  }

  @override
  String subscribeTo(String plan) {
    return 'Subscribe to $plan';
  }

  @override
  String paymentStatusLater(String status) {
    return 'Your payment status: $status. Please check back later.';
  }

  @override
  String optimizedCvVersion(int version) {
    return 'Optimized CV v$version';
  }

  @override
  String cannotOpenFile(String name) {
    return 'Cannot open $name';
  }

  @override
  String openUntil(String date) {
    return 'Open until $date';
  }

  @override
  String fromAmount(String amount) {
    return 'From $amount';
  }

  @override
  String upToAmount(String amount) {
    return 'Up to $amount';
  }

  @override
  String couldNotLaunch(String url) {
    return 'Could not launch $url';
  }

  @override
  String get uploading => 'Uploading…';

  @override
  String get processingEllipsis => 'Processing…';

  @override
  String get aboutAjiriwaText =>
      'Ajiriwa is a job board platform connecting job seekers with employers across Africa.';

  @override
  String profilePercentComplete(int percent) {
    return 'Your profile is $percent% complete';
  }

  @override
  String couldNotOpenUrl(String url) {
    return 'Could not open $url';
  }

  @override
  String statusLine(String status) {
    return 'Status: $status';
  }

  @override
  String get errServer => 'Server error';

  @override
  String get errNetwork => 'Network error';

  @override
  String get errCache => 'Cache error';

  @override
  String get errAuth => 'Authentication error';

  @override
  String get errNoInternet => 'No internet connection';

  @override
  String get errTimeout => 'Connection timeout';

  @override
  String get errNotFound => 'Not found';

  @override
  String get errBadRequest => 'Bad request';

  @override
  String get errValidation => 'Validation failed';

  @override
  String get errPaymentRequired => 'Payment required';

  @override
  String get errUnexpected => 'An unexpected error occurred';

  @override
  String get myInterviews => 'My interviews';

  @override
  String get interviewsUpcoming => 'Upcoming';

  @override
  String get interviewsAwaitingDetails => 'Waiting for details';

  @override
  String get interviewsPast => 'Past';

  @override
  String get noInterviewsTitle => 'No interviews yet';

  @override
  String get noInterviewsMessage =>
      'When an employer invites you to an interview, it will show up here.';

  @override
  String get interviewToday => 'Today';

  @override
  String get interviewTomorrow => 'Tomorrow';

  @override
  String get interviewConfirmAttend => 'Confirm I\'ll attend';

  @override
  String get interviewConfirming => 'Confirming…';

  @override
  String get interviewConfirmed => 'You\'ve confirmed you\'ll attend';

  @override
  String get interviewPrepare => 'Prepare';

  @override
  String get interviewPrepTitle => 'Prepare for your interview';

  @override
  String get interviewPrepMaking => 'Making your preparation tips…';

  @override
  String get interviewPrepTips => 'Tips';

  @override
  String get interviewPrepLikely => 'Questions they may ask';

  @override
  String get interviewPrepAsk => 'Questions you can ask';

  @override
  String get interviewPrepRefresh => 'Make new tips';

  @override
  String get interviewJoin => 'Join meeting';

  @override
  String get interviewTypeFaceToFace => 'Face to face';

  @override
  String get interviewTypePhone => 'Phone';

  @override
  String get interviewTypeVirtual => 'Online';

  @override
  String get interviewDateFromEmail =>
      'Date read from the employer\'s email. Place or link not confirmed on Ajiriwa.';

  @override
  String get interviewDetailsPending =>
      'Invited. The employer hasn\'t sent a date yet.';

  @override
  String get interviewSelfReported =>
      'You told us you were invited. We have no date from the employer.';

  @override
  String get interviewViewApplication => 'View application';

  @override
  String interviewInDays(int days) {
    return 'In $days days';
  }

  @override
  String get sortedForYou => 'Most relevant to you first';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get signInToContinueMessage =>
      'Create a free account or sign in to apply for jobs, save them and set alerts.';

  @override
  String get browseWithoutSignIn => 'Browse jobs without signing in';

  @override
  String get signInToApply => 'Sign in to apply';

  @override
  String get makeCvForMe => 'Make my CV for me';

  @override
  String get makeCvDescription =>
      'Tell us a little about yourself and we\'ll write a professional CV for you.';

  @override
  String get cvaStepAbout => 'About you';

  @override
  String get cvaStepWork => 'Work';

  @override
  String get cvaStepStudy => 'Education';

  @override
  String get cvaStepSkills => 'Skills';

  @override
  String get cvaFirstName => 'First name';

  @override
  String get cvaLastName => 'Last name';

  @override
  String get cvaPhone => 'Phone';

  @override
  String get cvaEmail => 'Email';

  @override
  String get cvaLocation => 'Where you live';

  @override
  String get cvaJobTitle => 'The job you do or want';

  @override
  String get cvaJobTitleHint => 'e.g. Accountant';

  @override
  String get cvaObjective => 'What kind of job are you looking for?';

  @override
  String get cvaObjectiveHint => 'One or two sentences are enough';

  @override
  String get cvaWorkIntro =>
      'Add the jobs you have done, newest first. No experience yet? Skip this step.';

  @override
  String get cvaCompany => 'Employer';

  @override
  String get cvaRole => 'Your job title';

  @override
  String get cvaStarted => 'Started';

  @override
  String get cvaStartedHint => 'e.g. March 2021';

  @override
  String get cvaEnded => 'Ended';

  @override
  String get cvaStillWorking => 'I still work here';

  @override
  String get cvaDidWhat => 'What did you do there?';

  @override
  String get cvaDidWhatHint =>
      'Write it simply. We\'ll make it sound professional.';

  @override
  String get cvaAddJob => 'Add a job';

  @override
  String get cvaStudyIntro => 'Add your schools and training, latest first.';

  @override
  String get cvaSchool => 'School or college';

  @override
  String get cvaQualification => 'What you studied';

  @override
  String get cvaQualificationHint => 'e.g. Diploma in Accounting';

  @override
  String get cvaYearDone => 'Year finished';

  @override
  String get cvaStillStudying => 'I\'m still studying';

  @override
  String get cvaAddSchool => 'Add education';

  @override
  String get cvaSkillsIntro => 'Type a skill or language and tap Add.';

  @override
  String get cvaSkillsLabel => 'Skills';

  @override
  String get cvaLanguagesLabel => 'Languages you speak';

  @override
  String get cvaAdd => 'Add';

  @override
  String get cvaRemove => 'Remove';

  @override
  String get cvaNeedName => 'Please add your first and last name.';

  @override
  String get cvaNeedSomething =>
      'Tell us about yourself, or add a job, school or skill, so we have something to write about.';

  @override
  String get cvaNext => 'Next';

  @override
  String get cvaBack => 'Back';

  @override
  String get cvaWriteMyCv => 'Write my CV';

  @override
  String get cvaWriting => 'Writing your CV…';

  @override
  String get cvaWritingWait => 'This can take up to a minute.';

  @override
  String get cvaQuestionsTitle => 'A few quick questions';

  @override
  String get cvaQuestionsIntro => 'Your answers will make your CV stronger.';

  @override
  String get cvaYourAnswer => 'Your answer';

  @override
  String get cvaSendAnswers => 'Update my CV';

  @override
  String get cvaSkipQuestions => 'Skip the questions';

  @override
  String get cvaReadyTitle => 'Your CV is ready';

  @override
  String get cvaReadyIntro =>
      'Read it through. You can change anything later in your profile.';

  @override
  String get cvaSummary => 'Summary';

  @override
  String get cvaWorkHeading => 'Work experience';

  @override
  String get cvaEducationHeading => 'Education';

  @override
  String get cvaSaveToProfile => 'Save to my profile';

  @override
  String get cvaStartOver => 'Start again';

  @override
  String get cvaSaved => 'Your CV is saved to your profile.';

  @override
  String get cvaSavedDraft =>
      'Your CV is saved as a draft. Choose a plan to unlock it and apply with it.';

  @override
  String get cvaChoosePlan => 'Choose a plan';

  @override
  String get cvaGoToDashboard => 'Go to my dashboard';

  @override
  String get cvaSaveFailed => 'We couldn\'t save your CV. Please try again.';

  @override
  String get cvaBuildFailed =>
      'We couldn\'t write your CV just now. Please try again.';

  @override
  String get makeCvBadge => 'We write it for you';

  @override
  String get myAssessments => 'My assessments';

  @override
  String get assessmentsToDo => 'To do';

  @override
  String get assessmentsDone => 'Done';

  @override
  String get assessmentsMissed => 'Expired';

  @override
  String get noAssessmentsTitle => 'No assessments yet';

  @override
  String get noAssessmentsMessage =>
      'When an employer sends you a timed assessment, it will show up here.';

  @override
  String get assessmentContinue => 'Continue';

  @override
  String get assessmentStart => 'Start assessment';

  @override
  String assessmentQuestionsCount(int count) {
    return '$count questions';
  }

  @override
  String assessmentMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String assessmentPassMark(int percent) {
    return 'Pass mark: $percent%';
  }

  @override
  String assessmentDueBy(String date) {
    return 'Complete it by $date';
  }

  @override
  String get assessmentInstructionsTitle => 'Before you start';

  @override
  String get assessmentRulesTitle => 'How it works';

  @override
  String get assessmentRuleTimer =>
      'The clock starts when you tap Start and cannot be paused, even if you close the app.';

  @override
  String get assessmentRuleLeave =>
      'Leaving the app during the test is recorded and shown to the employer. Too many times ends the test.';

  @override
  String get assessmentRuleSaved => 'Your answers are saved as you go.';

  @override
  String get assessmentStartFailed =>
      'We couldn\'t start the assessment. Check your connection and try again.';

  @override
  String assessmentQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get assessmentRequired => 'Required';

  @override
  String assessmentPoints(int points) {
    return '$points pts';
  }

  @override
  String get assessmentTypeAnswer => 'Type your answer';

  @override
  String get assessmentFileNotSupported =>
      'File answers can\'t be given in the app. You can skip this question.';

  @override
  String get assessmentPrevious => 'Previous';

  @override
  String get assessmentNext => 'Next';

  @override
  String get assessmentSubmit => 'Submit';

  @override
  String get assessmentSubmitTitle => 'Submit your answers?';

  @override
  String assessmentSubmitAnswered(int answered, int total) {
    return 'You answered $answered of $total questions. You can\'t change them after submitting.';
  }

  @override
  String assessmentSubmitMissing(int missing) {
    return '$missing required questions have no answer yet.';
  }

  @override
  String get assessmentKeepGoing => 'Keep going';

  @override
  String get assessmentSubmitting => 'Submitting your answers…';

  @override
  String get assessmentSubmitFailed =>
      'We couldn\'t submit. Check your connection and try again. Your time is still running.';

  @override
  String get assessmentLeaveTitle => 'Leave the test?';

  @override
  String get assessmentLeaveMessage =>
      'The clock keeps running and leaving is recorded. You can come back to it from My Assessments.';

  @override
  String get assessmentLeave => 'Leave';

  @override
  String get assessmentSubmittedTitle => 'Assessment submitted';

  @override
  String get assessmentSubmittedMessage =>
      'The employer will see your answers.';

  @override
  String get assessmentTimeUp => 'Time is up. Your answers were submitted.';

  @override
  String get assessmentEndedLeaving =>
      'The test was ended because you left the app too many times. Your answers were submitted.';

  @override
  String assessmentScore(int percent) {
    return 'Your score: $percent%';
  }

  @override
  String get assessmentPassed => 'You passed';

  @override
  String get assessmentNotPassed => 'You did not reach the pass mark';

  @override
  String get assessmentBackToList => 'Back to my assessments';

  @override
  String get assessmentStatusPending => 'Not started';

  @override
  String get assessmentStatusInProgress => 'In progress';

  @override
  String get assessmentStatusExpired => 'Expired';

  @override
  String get assessmentStatusCompleted => 'Submitted';

  @override
  String get unlockCvToApply => 'Unlock your CV to apply';

  @override
  String get cvLockedExplanation =>
      'A CV made with the CV assistant is unlocked when you choose a plan.';

  @override
  String get cvLockedTitle => 'Your CV is locked';

  @override
  String get cvLockedDownloadMessage =>
      'A CV made with the CV assistant is unlocked when you choose a plan. Then you can download it and apply with it.';

  @override
  String get cvaStepDetails => 'Your details';

  @override
  String get cvaStepReferees => 'Referees';

  @override
  String get cvaStepLanguage => 'Language';

  @override
  String get cvaMiddleName => 'Middle name (optional)';

  @override
  String get cvaStoryTitle => 'Tell us about yourself';

  @override
  String get cvaStoryIntro =>
      'Write freely, in Swahili or English. The more you tell us, the better your CV will be.';

  @override
  String get cvaStoryIdeasHeading => 'You could talk about:';

  @override
  String get cvaStoryIdea1 => 'Who you are and the work you do or want to do';

  @override
  String get cvaStoryIdea2 => 'What you are good at';

  @override
  String get cvaStoryIdea3 => 'What you have achieved and are proud of';

  @override
  String get cvaStoryIdea4 => 'Where you want to be in a few years';

  @override
  String get cvaStoryIdea5 =>
      'The kind of job and workplace you are looking for';

  @override
  String get cvaStoryLabel => 'About me';

  @override
  String get cvaStoryHint => 'Start writing here…';

  @override
  String get cvaRefIntro =>
      'Add people who can speak well of your work. You can skip this.';

  @override
  String get cvaRefName => 'Name';

  @override
  String get cvaRefPosition => 'Their job title';

  @override
  String get cvaRefCompany => 'Where they work';

  @override
  String get cvaRefPhone => 'Phone';

  @override
  String get cvaAddReferee => 'Add a referee';

  @override
  String get cvaLangTitle => 'Which language should your CV be in?';

  @override
  String get cvaLangIntro =>
      'You can tell us about yourself in Swahili and still get an English CV, or the other way round.';

  @override
  String get cvaLangSwahili => 'Kiswahili';

  @override
  String get cvaLangSwahiliDesc => 'Your CV is written in Swahili';

  @override
  String get cvaLangEnglish => 'English';

  @override
  String get cvaLangEnglishDesc => 'Your CV is written in English';

  @override
  String get cvaNeedLanguage => 'Please choose the language of your CV.';

  @override
  String get stepAccount => 'Account';

  @override
  String get stepYourCv => 'Your CV';

  @override
  String get stepDone => 'Done';

  @override
  String get orUseEmail => 'or use your email';

  @override
  String get doThisLater => 'I\'ll do this later';

  @override
  String get makeCvEntrySubtitle => 'Answer a few questions and we write it';

  @override
  String get cvaReplaceTitle => 'Replace what is in your profile?';

  @override
  String get cvaReplaceMessage =>
      'The CV we write will replace the work, education, skills and languages now in this profile.';

  @override
  String get cvaYearStarted => 'Year started';

  @override
  String get cvaDesignTitle => 'Choose a design';

  @override
  String get cvaDesignHint =>
      'Pick a design and a colour for your CV. You can change them later.';

  @override
  String get cvaDesignTapHint => 'Tap a design to see your CV in it.';

  @override
  String get cvaPreviewTitle => 'Preview of your CV';

  @override
  String get cvaPreviewLine => 'Unlock it to download the PDF.';

  @override
  String get cvaUnlock => 'Unlock';

  @override
  String cvaPremiumTitle(String name) {
    return '$name is a Premium design';
  }

  @override
  String get cvaPremiumLine => 'You can preview it only. Unlock it to use it.';

  @override
  String get cvaUseThisDesign => 'Use this design';

  @override
  String get cvaUnlockThisDesign => 'Unlock this design';

  @override
  String get cvaDesignDone => 'Done';

  @override
  String get cvColour => 'Colour';

  @override
  String get cvThemeSaveFailed =>
      'Couldn\'t save your choice. Please try again.';

  @override
  String get cvaSaveAndDesign => 'Save and choose a design';

  @override
  String get keepBrowsing => 'Keep browsing';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get goBackTooltip => 'Back';

  @override
  String get goForwardTooltip => 'Forward';

  @override
  String get reloadTooltip => 'Reload';

  @override
  String get closeTooltip => 'Close';

  @override
  String get employerMessages => 'Messages from the employer';

  @override
  String get youLabel => 'You';

  @override
  String get actionNeeded => 'Action needed';

  @override
  String get showFullMessage => 'Show full message';

  @override
  String get hideFullMessage => 'Hide';

  @override
  String get replyInterview => 'Interview invitation';

  @override
  String get replyRejected => 'Not selected';

  @override
  String get replyOffer => 'Job offer';

  @override
  String get replyShortlisted => 'Shortlisted';

  @override
  String get replyAcknowledged => 'Application received';

  @override
  String fromLabel(String name) {
    return 'From $name';
  }

  @override
  String get errSocialSignIn =>
      'We couldn\'t sign you in with that account. Please try again.';

  @override
  String get errSocialCancelled => 'Sign-in was cancelled.';

  @override
  String get continueWithLinkedIn => 'Continue with LinkedIn';

  @override
  String assessmentMcqResult(int correct, int total) {
    return 'Multiple choice: $correct of $total correct';
  }

  @override
  String get assessmentAwaitingMarking =>
      'Your written answers will be marked by the employer. Your final score will show here once they have.';

  @override
  String get assessmentBeingMarked => 'Being marked';

  @override
  String get openInAnotherApp => 'Open in another app';

  @override
  String get attachmentLoadFailed =>
      'We couldn\'t load this file. Check your connection and try again.';

  @override
  String attachmentCompleted(String date) {
    return 'Completed $date';
  }

  @override
  String get viewFile => 'View';

  @override
  String get interviewsChooseTime => 'Choose a time';

  @override
  String get interviewChooseTimeButton => 'Choose a time';

  @override
  String get interviewChooseTimeTitle => 'Choose a time for your interview';

  @override
  String interviewChooseTimeIntro(String company) {
    return '$company offered these times. Pick the one that suits you.';
  }

  @override
  String get interviewBookThis => 'Book this time';

  @override
  String get interviewBooking => 'Booking…';

  @override
  String get interviewBooked => 'Your interview is booked.';

  @override
  String interviewChooseBefore(String date) {
    return 'Choose before $date';
  }

  @override
  String get interviewTimeToBeConfirmed => 'Time to be confirmed';

  @override
  String get errInviteUsed => 'This invitation has already been answered.';

  @override
  String get errInviteExpired => 'This invitation has expired.';

  @override
  String get errInviteBadSlot =>
      'That time is not available any more. Please choose another.';

  @override
  String get interviewCantAttend => 'I can\'t attend';

  @override
  String get interviewDeclineTitle => 'Can\'t make this interview?';

  @override
  String interviewDeclineMessage(String company) {
    return 'We will tell $company that you cannot attend. You can add a reason if you like.';
  }

  @override
  String get interviewTheEmployer => 'the employer';

  @override
  String get interviewDeclineReasonLabel => 'Reason (optional)';

  @override
  String get interviewDeclineConfirm => 'Tell the employer';

  @override
  String get interviewDeclineSent =>
      'The employer has been told you can\'t attend.';

  @override
  String get interviewDeclinedNote => 'You told the employer you can\'t attend';

  @override
  String get coverLetterWriteOwnHint =>
      'You can still write your own cover letter in the box below.';

  @override
  String get coverLetterWriteOwn => 'Write my own';

  @override
  String featureNeedsUpgrade(String feature) {
    return '$feature needs an upgrade';
  }

  @override
  String get coverLetterEmpty =>
      'The letter didn\'t come through. Please try again.';

  @override
  String get generateAnyway => 'Write it anyway';

  @override
  String get coverLetterWriteAgainInstructions =>
      'Write the complete cover letter again from the start.';

  @override
  String get coverLetterAlreadyUsed =>
      'You have already used the cover letter you bought for this job.';

  @override
  String coverLetterCheckClaims(String claims) {
    return 'Check before sending. We could not confirm these from your profile: $claims. Edit or remove them if they are not true.';
  }

  @override
  String get coverLetterStageStarting => 'Getting started';

  @override
  String get coverLetterStageReading =>
      'Reading the job advert and your profile';

  @override
  String get coverLetterStageDrafting => 'Writing your first draft';

  @override
  String get coverLetterStagePolishing =>
      'Polishing the wording so it sounds like you';

  @override
  String get coverLetterStageChecking =>
      'Checking every claim against your profile';

  @override
  String get coverLetterStageFixing =>
      'Correcting details we could not confirm';

  @override
  String get useAnotherCv => 'Use another CV';

  @override
  String cvPercentComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String get customizeCv => 'Customize';

  @override
  String cvPageLabel(int number) {
    return 'Page $number';
  }

  @override
  String get cvSavedToPhone => 'CV saved';

  @override
  String get storeCycleWeekly => 'Weekly';

  @override
  String get storeCycleMonthly => 'Monthly';

  @override
  String get storeCycleYearly => 'Yearly';

  @override
  String get chooseBillingPeriod => 'How often do you want to pay?';

  @override
  String get manageStoreSubscription =>
      'Manage your subscription in Google Play';

  @override
  String planActive(String plan) {
    return '$plan is now active on your account.';
  }

  @override
  String get assistantTitle => 'Ari';

  @override
  String get assistantOpenTooltip => 'Ask Ari';

  @override
  String get assistantAskAboutJob => 'Ask Ari about this job';

  @override
  String assistantGreeting(String name) {
    return 'Hi $name, I\'m Ari. How can I help?';
  }

  @override
  String get assistantGreetingNoName => 'How can I help?';

  @override
  String get assistantIntro =>
      'Ask me about jobs, your CV or your applications. I can also make changes for you.';

  @override
  String assistantIntroJob(String job) {
    return 'Ask me anything about $job.';
  }

  @override
  String get assistantStartFindJobs => 'Find jobs that fit my CV';

  @override
  String get assistantStartImproveCv => 'How can I improve my CV?';

  @override
  String get assistantStartApplications => 'How are my applications doing?';

  @override
  String get assistantStartHowTo => 'How do I use the app?';

  @override
  String get assistantStartFit => 'Am I a good fit for this job?';

  @override
  String get assistantStartJobSummary => 'What does this job require?';

  @override
  String get assistantStartCoverLetter => 'Write a cover letter for this job';

  @override
  String get assistantInputHint => 'Ask anything…';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantStop => 'Stop';

  @override
  String get assistantNewChat => 'New chat';

  @override
  String get assistantThinking => 'Thinking…';

  @override
  String get assistantToolJobs => 'Looking for jobs…';

  @override
  String get assistantToolJob => 'Reading the job…';

  @override
  String get assistantToolSaved => 'Checking your saved jobs…';

  @override
  String get assistantToolApplications => 'Checking your applications…';

  @override
  String get assistantToolCoverLetter =>
      'Writing your cover letter… this can take a minute';

  @override
  String get assistantToolApply => 'Sending your application…';

  @override
  String get assistantToolAnalysis => 'Comparing your CV with the job…';

  @override
  String get assistantToolCvRead => 'Reading your CV…';

  @override
  String get assistantToolCvWrite => 'Updating your CV…';

  @override
  String get assistantToolGeneric => 'Working on it…';

  @override
  String get assistantErrorBusy =>
      'You\'ve sent many messages in a short time. Wait a minute and try again.';

  @override
  String get assistantErrorFailed => 'Ari couldn\'t answer. Please try again.';

  @override
  String get assistantOpen => 'Open';

  @override
  String assistantOpenScreen(String screen) {
    return 'Open $screen';
  }

  @override
  String get assistantHelpful => 'Helpful';

  @override
  String get assistantNotHelpful => 'Not helpful';

  @override
  String get assistantSaveFailed => 'Couldn\'t save the job. Please try again.';

  @override
  String get assistantDraft => 'Not sent yet';

  @override
  String get assistantCurrentTemplate => 'Current';

  @override
  String assistantUseTemplate(String name) {
    return 'Use the $name template for my CV';
  }

  @override
  String get assistantCoverLetter => 'Cover letter';

  @override
  String assistantCoverLetterFor(String job) {
    return 'Cover letter for $job';
  }

  @override
  String get assistantShowAll => 'Show all';

  @override
  String get assistantShowLess => 'Show less';

  @override
  String get assistantCopy => 'Copy';

  @override
  String get assistantCopied => 'Copied';

  @override
  String assistantApplied(String job) {
    return 'Application sent for $job';
  }

  @override
  String get assistantAppliedNoJob => 'Application sent';

  @override
  String get assistantUpgradeTitle => 'This needs a plan';

  @override
  String get assistantUpgradeBody =>
      'Editing your CV, writing cover letters and optimizing your CV through Ari come with a plan that includes the CV assistant.';

  @override
  String get assistantToolPlan => 'Checking your plan…';

  @override
  String get assistantOutcomePending => 'Awaiting response';

  @override
  String get assistantOutcomeNoResponse => 'No response';

  @override
  String get assistantOutcomeAssessment => 'Test requested';

  @override
  String get assistantOutcomeHired => 'Hired';

  @override
  String get assistantOutcomeWithdrawn => 'Withdrawn';

  @override
  String get cvoTitle => 'Optimize your CV';

  @override
  String get cvoIntro =>
      'We rewrite your CV for this job: the keywords the employer looks for and your most relevant experience first. Your original CV stays as it is.';

  @override
  String get cvoRefineLabel => 'Anything to focus on? (optional)';

  @override
  String get cvoOptimizeAgain => 'Optimize again';

  @override
  String get cvoVersions => 'Your optimized CVs';

  @override
  String cvoVersion(int version) {
    return 'Version $version';
  }

  @override
  String get cvoNewest => 'Latest';

  @override
  String get cvoViewCv => 'View CV';

  @override
  String get cvoApplyWithThis => 'Apply with this CV';

  @override
  String get cvoWorking =>
      'Optimizing your CV… this usually takes under a minute.';

  @override
  String get cvoFailed => 'This optimization didn\'t work. Try again.';

  @override
  String get applyUseNormalCv => 'Use my usual CV';

  @override
  String get applyUseOptimizedAgain => 'Use the optimized CV';

  @override
  String get pushActionStartNow => 'Start now';

  @override
  String get pushActionViewInterview => 'View interview';

  @override
  String get pushActionContinueApplying => 'Continue applying';

  @override
  String get pushActionViewJob => 'View job';

  @override
  String get pushActionOpen => 'Open';

  @override
  String get pushActionRemind1h => 'Remind me in 1 hour';

  @override
  String get pushActionRemindLater => 'Remind me later';

  @override
  String pushReminderTitle(String title) {
    return 'Reminder: $title';
  }

  @override
  String cvoMatchScore(int score) {
    return 'Matches this job: $score%';
  }

  @override
  String get cvYouWillSendOptimized =>
      'CV you will send · optimized for this job';

  @override
  String get coverLetterFromOtherCv =>
      'Your cover letter was written from the other CV. You can rewrite it.';

  @override
  String get fixesTitle => 'How to fix it';

  @override
  String get fixesIntro =>
      'Each fix is written from your CV. Edit it if you like, then tap Use this.';

  @override
  String get fixUseThis => 'Use this';

  @override
  String get fixEmptyHint => 'Write it here, or ask Ari to write it with you.';

  @override
  String get fixApplied => 'Added';

  @override
  String get fixAskAssistant => 'Ask Ari';

  @override
  String get fixFillBlanks => 'Fill in the parts in [brackets] first.';

  @override
  String get fixBlanksHint =>
      'Replace the parts in [brackets] with your own details.';

  @override
  String get fixAddedToCv =>
      'Added to the CV for this job. Your main profile is unchanged.';

  @override
  String get fixAddedToApplication => 'Added to your application.';

  @override
  String get fixLocked => 'Unlock the full analysis to use this fix.';

  @override
  String get fixTargetCv => 'Your CV';

  @override
  String get fixTargetCoverLetter => 'Cover letter';

  @override
  String get fixTargetScreening => 'Your answer';

  @override
  String get gapsTitle => 'What you don\'t meet yet';

  @override
  String get gapAddToLetter => 'Add to my cover letter';

  @override
  String get fixWithAi => 'Fix with AI';

  @override
  String get editMyself => 'Edit it myself';

  @override
  String get checkAgain => 'Check again';

  @override
  String scoreWas(int previous) {
    return 'Before: $previous';
  }

  @override
  String askAssistantAboutFix(String title, String text) {
    return 'Help me with this point from the analysis of my application for this job: \"$title\". The suggested text is: \"$text\". Ask me what you need to know about my real experience, then help me write it.';
  }

  @override
  String assistantFixReady(String title) {
    return 'Ready for: $title';
  }

  @override
  String get fixImprovedWithAi => 'Improved with AI';

  @override
  String scoreExpected(int points) {
    return '+$points expected · Check again to confirm';
  }

  @override
  String get analysisPreviewBanner =>
      'Free preview: one fix is open. Unlock the full analysis to use all the fixes for this job.';

  @override
  String get unlockAnalysis => 'Unlock full analysis';

  @override
  String get keywordSheetWhy =>
      'The job advert asks for this, and your CV doesn\'t show it yet. Only add it if it\'s true.';

  @override
  String keywordAddSkill(String keyword) {
    return 'Add \"$keyword\" to my skills';
  }

  @override
  String get keywordMentionInLetter =>
      'Mention it in my cover letter (with Ari)';

  @override
  String get keywordDontHave => 'I don\'t have this';

  @override
  String get keywordAdded => 'Added to your skills.';

  @override
  String get keywordTapHint =>
      'Tap a keyword you really have to add it to your application.';

  @override
  String keywordFixTitle(String keyword) {
    return 'Show \"$keyword\" in your cover letter';
  }

  @override
  String keywordAskAssistant(String keyword) {
    return 'Help me show \"$keyword\" in my cover letter for this job. Ask me where I have really used it, then write one sentence for my cover letter.';
  }

  @override
  String analysisStepJob(String job) {
    return 'Reading the requirements for $job';
  }

  @override
  String get analysisStepCv => 'Comparing them with your CV and profile';

  @override
  String get analysisStepLetter => 'Reviewing your cover letter and answers';

  @override
  String get analysisStepNoLetter => 'No cover letter yet: we\'ll suggest one';

  @override
  String get analysisStepScore => 'Scoring your match and writing your fixes';

  @override
  String analysisCheckedOn(String when) {
    return 'Checked $when. Tap Check again after you change something.';
  }

  @override
  String get rechecksUsedUp =>
      'You\'ve used the free re-checks for this job. Buy the analysis again to check it again, with new re-checks.';

  @override
  String get buyAnalysisAgain => 'Buy again';

  @override
  String checkAgainLeft(int count) {
    return 'Check again ($count left)';
  }

  @override
  String get assistantUnlockForJob => 'Unlock for this job';

  @override
  String get assistantCoverLetterLockedBody =>
      'The cover letter writer is a paid feature. Unlock it for this job and I will write your letter right away.';

  @override
  String get assistantWriteCoverLetterNow =>
      'Write my cover letter for this job';

  @override
  String sectionClosedDraftsCount(int count) {
    return 'Closed drafts ($count)';
  }

  @override
  String get filterByCategory => 'Filter by category';

  @override
  String get noJobsMatchHint => 'Try other words, or clear the filters.';

  @override
  String get aaComesWithPlan =>
      'Auto-Apply comes with a plan that includes it. Once it is on, it applies to matching jobs for you every day.';

  @override
  String get currentStatus => 'Current status';

  @override
  String get sponsored => 'Sponsored';

  @override
  String get jobTypeFullTime => 'Full-time';

  @override
  String get jobTypePartTime => 'Part-time';

  @override
  String get jobTypeContract => 'Contract';

  @override
  String get jobTypeInternship => 'Internship';

  @override
  String get jobTypeFreelance => 'Freelance';

  @override
  String get jobTypeTemporary => 'Temporary';

  @override
  String get cvTooIncompleteToApply => 'Not complete enough to apply with yet';

  @override
  String get thisWeek => 'This week';

  @override
  String get earlier => 'Earlier';

  @override
  String get alertNameOptional => 'Alert name (optional)';

  @override
  String get share => 'Share';

  @override
  String get preparingCoverLetterPdf => 'Preparing your cover letter PDF…';

  @override
  String get coverLetterSavedToPhone => 'Cover letter saved to your phone';

  @override
  String get downloadPdf => 'Download PDF';

  @override
  String get prepareApplicationTitle => 'Prepare your application';

  @override
  String get prepareApplicationBodyUrl =>
      'You apply for this job on the employer\'s website. Get a cover letter written for it, ready to download as a PDF and upload.';

  @override
  String get prepareApplicationBodyInstructions =>
      'Follow the advert\'s instructions to apply. Get a cover letter written for it, ready to download as a PDF and attach.';

  @override
  String get writeCoverLetterShort => 'Write my cover letter';

  @override
  String get writeCoverLetterForThisJob => 'Write a cover letter for this job';

  @override
  String aaNextRound(String time, int count) {
    return 'Next round at $time · $count left today';
  }

  @override
  String get aaLockedTitle => 'Let Ajiriwa apply for you';

  @override
  String get aaBenefitMatch =>
      'Every day we find jobs that match your CV and preferences.';

  @override
  String get aaBenefitApply =>
      'We apply for you with your CV, and a tailored CV when your plan has it.';

  @override
  String get aaBenefitTrack =>
      'You see every application here, day by day, with the employers’ replies.';

  @override
  String get aaSeePlan => 'See the plan that includes it';

  @override
  String get aaUpNext => 'Up next';

  @override
  String aaMatchedCount(int count) {
    return '$count matched';
  }

  @override
  String get aaUpNextEmpty =>
      'No new matches waiting. We look for new jobs every 30 minutes.';

  @override
  String aaInNextRound(String time) {
    return 'In the next round, $time';
  }

  @override
  String get aaAfterLimit => 'After today’s limit';

  @override
  String get aaActivity => 'Activity';

  @override
  String get aaNoneThatDay => 'Nothing was sent that day.';

  @override
  String get aaAddRoles => 'Add roles';

  @override
  String get aaRoleTypeHint => 'Start typing, e.g. Accountant';

  @override
  String aaAddTyped(String title) {
    return 'Add “$title”';
  }

  @override
  String get aaSuggestFromCv => 'Suggest roles from my CV';

  @override
  String get aaSuggesting => 'Reading your CV…';

  @override
  String get aaSuggestedForYou => 'Suggested from your CV: tap to pick';

  @override
  String get aaSuggestNone =>
      'No suggestions came back. Type the roles you want instead.';

  @override
  String get aaSuggestFailed =>
      'We could not read your CV right now. Type the roles you want instead.';

  @override
  String aaAddCount(int count) {
    return 'Add $count';
  }

  @override
  String get aaSetupIntroTitle => 'How Auto-Apply works';

  @override
  String get aaHowMatch =>
      'Every 30 minutes we look for new jobs that match your CV and the roles you choose.';

  @override
  String get aaHowSend =>
      'Once an hour we apply to the best matches, in your name and with your CV, up to your daily limit. These are real applications that employers will see.';

  @override
  String get aaHowControl =>
      'Everything we send shows up here. Change your choices or switch it off any time.';

  @override
  String get aaRolesIntro =>
      'We apply to jobs with titles like these. Type to see real job titles, or let us suggest some from your CV.';

  @override
  String get aaNoRolesWarning =>
      'With no roles, we may apply to any job that matches your CV, even in other fields.';

  @override
  String get aaPerDayHelp =>
      'Start low: you can raise it once you like what we send.';

  @override
  String get aaTurnOn => 'Turn on Auto-Apply';

  @override
  String get aaSkipRoles => 'Skip';

  @override
  String get aaShowAround => 'Show me around';

  @override
  String aaTourStep(int n, int count) {
    return '$n of $count';
  }

  @override
  String get aaEndTour => 'End the tour';

  @override
  String get aaAskAbout => 'Ask about this';

  @override
  String get aaTour1Title => 'On, off, and the next round';

  @override
  String get aaTour1Text =>
      'This switch turns Auto-Apply on or off. Below it: when the next round runs and how many applications today’s limit still allows.';

  @override
  String get aaTour1Ask =>
      'How often does Auto-Apply run, and how is the daily limit counted?';

  @override
  String get aaTour2Title => 'Up next';

  @override
  String get aaTour2Text =>
      'Jobs we matched but have not applied to yet, best match first. The top ones go out in the next round; the rest wait for the daily limit. Tap one to see the job.';

  @override
  String get aaTour2Ask => 'How does Auto-Apply decide which jobs to apply to?';

  @override
  String get aaTour3Title => 'Activity';

  @override
  String get aaTour3Text =>
      'Everything we sent, day by day. Tap a day to see those applications and how each one is going.';

  @override
  String get aaTour3Ask =>
      'How do I follow the applications Auto-Apply sent, and will I see employers’ replies?';

  @override
  String get aaTour4Title => 'Your preferences';

  @override
  String get aaTour4Text =>
      'The roles, match style and daily limit decide what we apply to. The rest is optional: locations, filters, a tailored CV, a cover letter note and follow-ups.';

  @override
  String get aaTour4Ask =>
      'Which Auto-Apply preferences matter most, and what do the optional ones do?';

  @override
  String get aaAskMatchStyle =>
      'What is the difference between Precise, Balanced and Broad in Auto-Apply?';

  @override
  String get aaAskPreferences =>
      'How do job titles, locations and industries change what Auto-Apply applies to?';

  @override
  String get aaAskApplications =>
      'What do the daily limit, tailored CV, cover letter note and follow-up do in Auto-Apply?';

  @override
  String get aaRecommended => 'Recommended';

  @override
  String applyNeedsPercent(int percent, int required) {
    return 'Your profile is $percent% complete. Applying needs $required%.';
  }

  @override
  String get docNoneYet =>
      'You have no documents yet. Add a certificate or another document to send with this application.';

  @override
  String get docAdd => 'Add a certificate or document';

  @override
  String get docAddAnother => 'Add another document';

  @override
  String get docAddTitle => 'Add a document';

  @override
  String get docAddIntro =>
      'A certificate, a licence or any other document. It is saved to your profile, so it is there for your next applications too.';

  @override
  String get docChoose => 'Choose a file';

  @override
  String get docTypes =>
      'PDF, Word or a photo, up to 10 MB. Big files are made smaller for you.';

  @override
  String get docName => 'Name';

  @override
  String get docNameHint => 'e.g. Degree certificate, Driving licence';

  @override
  String get docUpload => 'Upload and attach';

  @override
  String docUploading(int percent) {
    return 'Uploading… $percent%';
  }

  @override
  String get docUploadFailed =>
      'The upload did not go through. Check your connection and try again.';

  @override
  String get docTooBig => 'That file is over 10 MB. Choose a smaller one.';

  @override
  String docAdded(String name) {
    return '“$name” added and attached';
  }

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your Ajiriwa account?';

  @override
  String get deleteAccountWhat =>
      'Your account and all your CV profiles are deleted, with the applications, documents and settings in them.';

  @override
  String get deleteAccountNoUndo =>
      'This cannot be undone. Employers will no longer see your CV.';

  @override
  String get deleteAccountSubscription =>
      'A subscription bought through Google Play is not cancelled by this: cancel it in Google Play first.';

  @override
  String get deleteAccountPassword => 'Password';

  @override
  String get deleteAccountPasswordHelp =>
      'Leave it empty if you sign in with Google, Apple or LinkedIn.';

  @override
  String get deleteAccountTypeDelete => 'Type DELETE to confirm';

  @override
  String get deleteAccountButton => 'Delete my account';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get fixDoneCv => 'Added to your CV for this job';

  @override
  String get fixDoneCoverLetter => 'Added to your cover letter';

  @override
  String get fixDoneAnswer => 'Answer added';

  @override
  String get fixInCvNow => 'This text is in your CV for this job now';

  @override
  String get fixInCoverLetterNow => 'This text is in your cover letter now';

  @override
  String get fixInAnswerNow => 'This is your answer now';

  @override
  String get fixEdit => 'Edit';

  @override
  String get fixSave => 'Save';

  @override
  String get backToApplication => 'Back to application';

  @override
  String get nextFix => 'Next fix';

  @override
  String get noChecksLeft => 'No checks left for this job';

  @override
  String get buyAnotherCheck => 'Buy another check';

  @override
  String get nothingToFix => 'Nothing to fix for this job';

  @override
  String allFixesAdded(int count) {
    return '✓ All $count fixes added';
  }

  @override
  String fixesProgress(int added, int total, int left) {
    return '$added of $total added · $left left';
  }

  @override
  String previewLockedLine(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more fixes are locked',
      one: '1 more fix is locked',
    );
    return 'Free preview · $_temp0';
  }

  @override
  String get unlockShort => 'Unlock';

  @override
  String lockedFixesCard(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more fixes for this job are locked',
      one: '1 more fix for this job is locked',
    );
    return '$_temp0';
  }

  @override
  String get applicationImproved => 'Your application is improved';

  @override
  String get improvedCoverLetter => 'Cover letter';

  @override
  String get improvedCv => 'CV for this job';

  @override
  String get improvedWhat => 'improved';

  @override
  String get improvedAnswersLabel => 'Employer\'s questions';

  @override
  String improvedAnswersValue(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers',
      one: '1 answer',
    );
    return '$_temp0';
  }

  @override
  String scoreBeforeChanges(int score) {
    return '$score/100 was your score before these changes.';
  }

  @override
  String get improvedTag => 'Improved';

  @override
  String get openAnalysis => 'Open analysis';

  @override
  String get updateAvailableTitle => 'A new version is ready';

  @override
  String get updateAvailableBody =>
      'Update Ajiriwa to get the latest improvements and fixes.';

  @override
  String get updateRequiredTitle => 'Please update Ajiriwa';

  @override
  String get updateRequiredBody =>
      'This version of Ajiriwa is no longer supported. Update to keep finding and applying for jobs.';

  @override
  String get updateNow => 'Update';
}
