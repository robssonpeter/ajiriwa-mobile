import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The last dashboard each profile saw, kept on the phone so the dashboard opens at once and is
/// refreshed behind it, instead of a skeleton for as long as the server takes. Cleared on sign-out.
class DashboardCache {
  DashboardCache._();

  static const _prefix = 'dashboard_cache_';

  static String _key(String? candidateId) => '$_prefix${candidateId ?? 'default'}';

  static Future<void> save(String? candidateId, Map<String, dynamic> response) async {
    try {
      await (await SharedPreferences.getInstance()).setString(_key(candidateId), jsonEncode(response));
    } catch (_) {
      // Caching is a convenience; never let it break loading.
    }
  }

  static Future<Map<String, dynamic>?> read(String? candidateId) async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key(candidateId));
      if (raw == null) return null;
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
        await prefs.remove(key);
      }
    } catch (_) {}
  }
}
