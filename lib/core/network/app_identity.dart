import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

/// Headers that let the server count daily app users: a random id made once per install (nothing
/// personal, not tied to the phone), the platform, how the app was installed and its version.
class AppIdentity {
  AppIdentity._();

  static const _installKey = 'app_install_id';
  static Future<Map<String, String>>? _headers;
  static Map<String, String> _ready = const {};

  static Future<Map<String, String>> headers() => _headers ??= _load().then((h) => _ready = h);

  /// What is known right now, without waiting: requests never wait on this. The first call starts
  /// loading it, so later requests carry it.
  static Map<String, String> get current {
    headers();
    return _ready;
  }

  static Future<Map<String, String>> _load() async {
    final out = <String, String>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      var id = prefs.getString(_installKey);
      if (id == null || id.isEmpty) {
        id = newInstallId();
        await prefs.setString(_installKey, id);
      }
      out['X-App-Install'] = id;
    } catch (_) {}
    if (!kIsWeb) {
      out['X-App-Platform'] = Platform.isIOS ? 'ios' : 'android';
      out['X-App-Distribution'] = isStoreBuild ? 'store' : 'direct';
    }
    try {
      out['X-App-Version'] = (await PackageInfo.fromPlatform()).version;
    } catch (_) {}
    return out;
  }

  /// 32 random hex characters.
  @visibleForTesting
  static String newInstallId() {
    final r = Random.secure();
    return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }
}
