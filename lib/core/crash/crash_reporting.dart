import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Crash reports to Firebase Crashlytics, release builds only. Silent where Firebase has no config
/// (it must never stop the app from starting).
class CrashReporting {
  static bool _ready = false;

  static Future<void> init() async {
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(kReleaseMode);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  static void flutterError(FlutterErrorDetails details) {
    if (_ready) FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  }

  static void error(Object error, StackTrace stack, {bool fatal = false}) {
    if (_ready) FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);
  }

  /// Which account a crash came from (the numeric user id only), so support can find it.
  static void setUser(int? userId) {
    if (_ready) FirebaseCrashlytics.instance.setUserIdentifier(userId?.toString() ?? '');
  }
}
