import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

/// The language the app is shown in: Swahili or English, remembered between launches.
///
/// People who have not chosen yet are asked once (see [hasChosen]); until then the app uses
/// Swahili, the language most of its users read first.
class LocaleController extends ValueNotifier<Locale> {
  static const _key = 'app_locale';
  static const swahili = Locale('sw');
  static const english = Locale('en');

  /// Whether the person has picked a language (here or in Profile).
  final ValueNotifier<bool> hasChosen = ValueNotifier(true);

  LocaleController() : super(swahili);

  /// Restore the saved choice. Call once at start-up.
  Future<void> load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(_key);
      if (saved == null) {
        hasChosen.value = false;
        return;
      }
      value = saved == 'en' ? english : swahili;
      hasChosen.value = true;
    } catch (_) {
      // Storage unavailable: stay on the default and do not nag.
    }
  }

  Future<void> set(Locale locale) async {
    value = locale;
    hasChosen.value = true;
    try {
      await (await SharedPreferences.getInstance()).setString(_key, locale.languageCode);
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}

/// `context.l10n.navJobs` instead of `AppLocalizations.of(context).navJobs`.
extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
