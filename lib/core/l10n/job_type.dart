import '../../l10n/app_localizations.dart';

/// A job type from the server ("Full-Time", "part time", "Contractual") in the app's language; an
/// unknown type is shown as it came. They stayed English on Swahili job cards.
String localizedJobType(AppLocalizations l10n, String raw) {
  final key = raw.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  if (key.startsWith('fulltime') || key == 'permanent') return l10n.jobTypeFullTime;
  if (key.startsWith('parttime')) return l10n.jobTypePartTime;
  if (key.startsWith('contract')) return l10n.jobTypeContract;
  if (key.startsWith('intern')) return l10n.jobTypeInternship;
  if (key.startsWith('freelance')) return l10n.jobTypeFreelance;
  if (key.startsWith('temporary') || key.startsWith('temp')) return l10n.jobTypeTemporary;
  return raw;
}
