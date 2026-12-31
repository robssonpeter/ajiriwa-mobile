import 'dart:async';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../di/injection_container.dart';
import '../l10n/locale_controller.dart';

/// What the server says about updates for this way of installing the app (`/app-config` › `update`).
class AppUpdateConfig {
  /// Newer than the installed one → a prompt they can put off.
  final String? latestVersion;

  /// Older than this → they must update to keep using the app.
  final String? minVersion;

  /// Where Update goes: the store listing, or the new APK for direct installs.
  final String? url;

  const AppUpdateConfig({this.latestVersion, this.minVersion, this.url});

  static const none = AppUpdateConfig();

  factory AppUpdateConfig.fromJson(Object? json) {
    if (json is! Map) return none;
    String? text(Object? v) {
      final s = v?.toString().trim();
      return s == null || s.isEmpty ? null : s;
    }

    return AppUpdateConfig(
      latestVersion: text(json['latest_version']),
      minVersion: text(json['min_version']),
      url: text(json['url']),
    );
  }
}

enum UpdateStatus { upToDate, available, required }

class UpdateInfo {
  final UpdateStatus status;
  final String? url;

  /// Google Play reports an update for this install, so Update can run Play's own in-app update.
  final bool playUpdate;

  const UpdateInfo(this.status, {this.url, this.playUpdate = false});
}

/// Compares dotted versions segment by segment ("1.10.0" > "1.2.0"); a suffix is ignored ("3-rc1" → 3).
int compareVersions(String a, String b) {
  List<int> parts(String v) =>
      v.split('.').map((s) => int.tryParse(RegExp(r'^\d+').firstMatch(s)?.group(0) ?? '') ?? 0).toList();
  final x = parts(a), y = parts(b);
  for (var i = 0; i < (x.length > y.length ? x.length : y.length); i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}

/// The decision, on its own so it can be tested: below the minimum must update; behind the newest
/// version (the server's or the App Store's), or Play reporting an update, may update.
UpdateInfo decideUpdate({
  required String current,
  required AppUpdateConfig server,
  String? storeVersion,
  String? storeUrl,
  bool playUpdate = false,
}) {
  final url = server.url ?? storeUrl;
  final min = server.minVersion;
  if (min != null && compareVersions(current, min) < 0) {
    return UpdateInfo(UpdateStatus.required, url: url, playUpdate: playUpdate);
  }
  final behind = [server.latestVersion, storeVersion].any((v) => v != null && compareVersions(current, v) < 0);
  if (behind || playUpdate) {
    return UpdateInfo(UpdateStatus.available, url: url, playUpdate: playUpdate);
  }
  return const UpdateInfo(UpdateStatus.upToDate);
}

/// Asks the server, and the store the app came from, whether there is a newer version. Never
/// throws: anything unreachable counts as up to date, so the app always opens.
class AppUpdateService {
  final AppConfig config;

  AppUpdateService(this.config);

  Future<UpdateInfo> check() async {
    if (kIsWeb) return const UpdateInfo(UpdateStatus.upToDate);
    try {
      final pkg = await PackageInfo.fromPlatform();
      await config.refreshed.timeout(const Duration(seconds: 10), onTimeout: () {});

      String? storeVersion;
      String? storeUrl;
      var playUpdate = false;
      if (Platform.isIOS) {
        (storeVersion, storeUrl) = await _appStore(pkg.packageName);
      } else if (config.storeBuild) {
        // Only Play installs can ask Play; a sideloaded APK throws here.
        try {
          final info = await InAppUpdate.checkForUpdate();
          playUpdate = info.updateAvailability == UpdateAvailability.updateAvailable;
        } catch (_) {}
      }

      return decideUpdate(
        current: pkg.version,
        server: config.update,
        storeVersion: storeVersion,
        storeUrl: storeUrl,
        playUpdate: playUpdate,
      );
    } catch (_) {
      return const UpdateInfo(UpdateStatus.upToDate);
    }
  }

  /// Apple's public lookup: the App Store's newest version and listing.
  Future<(String?, String?)> _appStore(String bundleId) async {
    try {
      final res = await Dio(BaseOptions(connectTimeout: const Duration(seconds: 6), receiveTimeout: const Duration(seconds: 6)))
          .get('https://itunes.apple.com/lookup', queryParameters: {
        'bundleId': bundleId,
        'country': 'tz',
        // Apple's CDN can lag a release by hours
        't': DateTime.now().millisecondsSinceEpoch ~/ 60000,
      });
      final results = (res.data is Map ? res.data['results'] : null) as List? ?? const [];
      if (results.isEmpty) return (null, null);
      final r = results.first as Map;
      return (r['version']?.toString(), r['trackViewUrl']?.toString());
    } catch (_) {
      return (null, null);
    }
  }
}

bool _softPromptShown = false;

@visibleForTesting
void resetUpdatePromptForTest() => _softPromptShown = false;

/// Checks once per launch and shows the prompt: "Later" for a new version, no way past it when the
/// installed version is below the minimum.
Future<void> promptForUpdateIfNeeded(BuildContext context, {AppUpdateService? service}) async {
  if (service == null && !sl.isRegistered<AppConfig>()) return;
  final info = await (service ?? AppUpdateService(sl<AppConfig>())).check();
  if (!context.mounted || info.status == UpdateStatus.upToDate) return;
  final required = info.status == UpdateStatus.required;
  if (!required) {
    if (_softPromptShown) return;
    _softPromptShown = true;
  }
  await showUpdateDialog(context, info);
}

Future<void> showUpdateDialog(BuildContext context, UpdateInfo info) {
  final required = info.status == UpdateStatus.required;
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: !required,
    builder: (ctx) {
      final l10n = ctx.l10n;
      final scheme = Theme.of(ctx).colorScheme;
      return PopScope(
        canPop: !required,
        child: AlertDialog(
          icon: Icon(required ? Icons.system_security_update_warning_rounded : Icons.system_update_rounded,
              color: scheme.primary, size: 36),
          title: Text(required ? l10n.updateRequiredTitle : l10n.updateAvailableTitle),
          content: Text(required ? l10n.updateRequiredBody : l10n.updateAvailableBody),
          actions: [
            if (!required) TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.notNow)),
            FilledButton.icon(
              icon: const Icon(Icons.download_rounded, size: 18),
              label: Text(l10n.updateNow),
              onPressed: () async {
                // Play install with an update: Play's own screen downloads it and restarts the app.
                if (info.playUpdate) {
                  try {
                    final result = await InAppUpdate.performImmediateUpdate();
                    if (result == AppUpdateResult.success) return;
                  } catch (_) {}
                }
                final url = info.url;
                if (url != null) {
                  try {
                    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                  } catch (_) {}
                }
                if (!required && ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      );
    },
  );
}
