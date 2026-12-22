import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Stops screenshots, screen recording and the app-switcher preview while a screen that shows
/// something that must not leave the app is open (for example a CV that is still locked).
///
/// Android: sets the window's secure flag (FLAG_SECURE). iOS has no way to block a screenshot,
/// so nothing happens there.
///
/// Screens `hold()` it while open and `release()` it on close. It stays on until every holder
/// has released it, so two protected screens stacked on each other do not switch it off early.
class ScreenSecurity {
  ScreenSecurity._();

  static const _channel = MethodChannel('net.ajiriwa.app/screen_security');

  /// Test builds only: `--dart-define=ALLOW_SCREENSHOTS=true` leaves the protection off so the
  /// protected screens can be captured while testing. Ignored unless the app is a debug build.
  static const bool _allowForTesting = bool.fromEnvironment('ALLOW_SCREENSHOTS');

  static int _holders = 0;

  /// How many screens currently ask for protection.
  @visibleForTesting
  static int get holders => _holders;

  static void hold() {
    _holders++;
    if (_holders == 1) _apply(true);
  }

  static void release() {
    if (_holders == 0) return;
    _holders--;
    if (_holders == 0) _apply(false);
  }

  static Future<void> _apply(bool secure) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (kDebugMode && _allowForTesting) return;
    try {
      await _channel.invokeMethod<void>('setSecure', {'secure': secure});
    } on MissingPluginException {
      // Not running inside the Android app (tests, other embedders).
    } on PlatformException {
      // Better to show the screen than to crash over the flag.
    }
  }

  @visibleForTesting
  static void resetForTest() => _holders = 0;
}
