import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// Turns the app's own standard error messages ("No internet connection", "Server error", ...)
/// into the language the app is showing.
///
/// These messages are made far from any screen, so there is no context to read the language
/// from: [languageCode] is kept up to date by the app (see main.dart). Only the exact standard
/// texts are translated; a message written by the server is passed through unchanged.
class FailureText {
  FailureText._();

  /// 'sw' or 'en'.
  static String languageCode = 'en';

  static String localize(String message) {
    final l10n = lookupAppLocalizations(Locale(languageCode == 'sw' ? 'sw' : 'en'));

    switch (message) {
      case 'Server error':
        return l10n.errServer;
      case 'Network error':
        return l10n.errNetwork;
      case 'Cache error':
        return l10n.errCache;
      case 'Authentication error':
        return l10n.errAuth;
      case 'No internet connection':
        return l10n.errNoInternet;
      case 'Connection timeout':
        return l10n.errTimeout;
      case 'Not found':
        return l10n.errNotFound;
      case 'Bad request':
        return l10n.errBadRequest;
      case 'Validation failed':
        return l10n.errValidation;
      case 'Payment required':
        return l10n.errPaymentRequired;
      case 'An unexpected error occurred':
        return l10n.errUnexpected;
      case 'This invitation has already been answered.':
        return l10n.errInviteUsed;
      case 'This invitation has expired.':
        return l10n.errInviteExpired;
      case 'Invalid time selected.':
        return l10n.errInviteBadSlot;
      case 'Social sign-in failed':
        return l10n.errSocialSignIn;
      case 'Social sign-in cancelled':
        return l10n.errSocialCancelled;
      case "This isn't included in your current plan.":
        return l10n.notIncluded;
      default:
        return message;
    }
  }
}
