import '../../l10n/app_localizations.dart';

/// Turns the server's English "5 minutes ago" into the app's language.
///
/// The server words these itself; anything this does not recognise comes back unchanged, so a
/// new wording never blanks out a screen.
String localizeTimeAgo(AppLocalizations l10n, String text) {
  final value = text.trim().toLowerCase();
  if (value.isEmpty) return text;
  if (value == 'just now' || value == '1 second ago' || RegExp(r'^\d+ seconds? ago$').hasMatch(value)) {
    return l10n.timeAgoJustNow;
  }

  final match = RegExp(r'^(\d+|a|an) (minute|hour|day|week|month|year)s? ago$').firstMatch(value);
  if (match == null) return text;

  final amount = match.group(1)!;
  final count = (amount == 'a' || amount == 'an') ? 1 : int.parse(amount);

  return switch (match.group(2)!) {
    'minute' => l10n.timeAgoMinutes(count),
    'hour' => l10n.timeAgoHours(count),
    'day' => l10n.timeAgoDays(count),
    'week' => l10n.timeAgoWeeks(count),
    'month' => l10n.timeAgoMonths(count),
    _ => l10n.timeAgoYears(count),
  };
}
