import '../../../../l10n/app_localizations.dart';

/// How closely a job must match before Auto-Apply applies.
///
/// Mirrors resources/js/Utils/autoApplyMatchStyles.js on the web. Raw percentages are never
/// shown: match scores are calibrated so a strong match sits around 45-55%, so a "confident"
/// 70 would silently apply to nothing. Change the calibration there and here together.
enum MatchStyle {
  precise(55, 'Precise', 'Only near-perfect fits. Fewer, highly targeted applications.'),
  balanced(45, 'Balanced', 'Strong matches in your field — a good mix of quality and volume.'),
  broad(35, 'Broad', 'Also include closely related roles. The most applications.');

  final int percentage;
  final String label;
  final String description;

  const MatchStyle(this.percentage, this.label, this.description);

  bool get recommended => this == MatchStyle.balanced;

  static const MatchStyle defaultStyle = MatchStyle.balanced;

  /// The style a stored percentage belongs to. Older rows can hold values no style maps to
  /// (70 was the old default), so bucket rather than match exactly.
  static MatchStyle fromPercentage(int percentage) {
    if (percentage >= 55) return MatchStyle.precise;
    if (percentage >= 40) return MatchStyle.balanced;
    return MatchStyle.broad;
  }
}

/// The style's name and description in the app's language.
extension MatchStyleText on MatchStyle {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        MatchStyle.precise => l10n.matchPrecise,
        MatchStyle.balanced => l10n.matchBalanced,
        MatchStyle.broad => l10n.matchBroad,
      };

  String localizedDescription(AppLocalizations l10n) => switch (this) {
        MatchStyle.precise => l10n.matchPreciseDescription,
        MatchStyle.balanced => l10n.matchBalancedDescription,
        MatchStyle.broad => l10n.matchBroadDescription,
      };
}
