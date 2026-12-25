import 'package:intl/intl.dart';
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

/// "just now", "5 minutes ago", ... for a moment in time; an older date reads "17 Aug 2026"
/// (it was 17/8/2026, which reads differently in different places).
String localizedAgo(AppLocalizations l10n, DateTime? time, {DateTime? now}) {
  if (time == null) return '';
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return l10n.timeAgoJustNow;
  if (diff.inHours < 1) return l10n.timeAgoMinutes(diff.inMinutes);
  if (diff.inDays < 1) return l10n.timeAgoHours(diff.inHours);
  if (diff.inDays < 7) return l10n.timeAgoDays(diff.inDays);
  return DateFormat.yMMMd(l10n.localeName).format(time);
}
