import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The first page of Browse Jobs, kept on the phone so the list can still be read without data.
///
/// Only the plain, unfiltered first page is kept: that is what people see when they open the tab,
/// and it keeps this small.
class JobsCache {
  JobsCache._();

  static const _key = 'jobs_first_page_cache';

  /// Whether a request is for the plain first page, the only one worth keeping.
  static bool isFirstPage({
    String? query,
    String? location,
    String? jobType,
    int? category,
    int? industry,
    int? minSalary,
    int? maxSalary,
    int? page,
  }) {
    return (query == null || query.isEmpty) &&
        (location == null || location.isEmpty) &&
        (jobType == null || jobType.isEmpty) &&
        category == null &&
        industry == null &&
        minSalary == null &&
        maxSalary == null &&
        (page == null || page == 1);
  }

  static Future<void> save(Map<String, dynamic> response) async {
    try {
      (await SharedPreferences.getInstance()).setString(_key, jsonEncode(response));
    } catch (_) {
      // Caching is a convenience; never let it break loading.
    }
  }

  static Future<Map<String, dynamic>?> read() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return null;
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_key);
    } catch (_) {}
  }
}
