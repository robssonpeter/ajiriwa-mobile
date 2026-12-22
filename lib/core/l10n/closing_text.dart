import '../../features/applications/domain/utils/application_status.dart';
import '../../l10n/app_localizations.dart';
import '../utils/deadline.dart';

/// "Closes tomorrow", "Inafungwa baada ya siku 5", ... in the app's language.
String localizedClosing(AppLocalizations l10n, ClosingInfo info, String languageCode) {
  if (info.days == 0) return l10n.closesToday;
  if (info.days == 1) return l10n.closesTomorrow;
  if (info.days <= 14) return l10n.closesInDays(info.days);

  final iso = '${info.date.year.toString().padLeft(4, '0')}-${info.date.month.toString().padLeft(2, '0')}-${info.date.day.toString().padLeft(2, '0')}';
  return l10n.closesOnDay(formatClosingDay(iso, languageCode: languageCode) ?? iso);
}
