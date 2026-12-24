import 'dart:convert';
import 'dart:ui';

import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../navigation/web_links.dart';

/// Notifications with buttons: the app shows pushes itself (the server sends them as data only to
/// app versions that say they can), so it can add "Start now" / "Remind me later" to them.
///
/// Everything here also runs in a background isolate (the app closed), so it uses no BuildContext:
/// the language comes from the saved choice.
class PushActions {
  const PushActions._();

  static const channelId = 'ajiriwa_default';
  static const channelName = 'Ajiriwa notifications';
  static const icon = '@drawable/ic_notification';

  /// Opens the notification's screen.
  static const open = 'open';

  /// Brings the notification back later.
  static const remindIn1Hour = 'remind_1h';
  static const remindIn3Hours = 'remind_3h';

  static const _assessment = {'assessment_invitation', 'assessment_reminder'};
  static const _interview = {'interview_scheduled', 'interview_reminder', 'interview_self_schedule'};

  /// The buttons for a notification type, as (action id, label). None for types without a next step
  /// worth a button: tapping the notification still opens it.
  static List<(String, String)> buttonsFor(String? type, AppLocalizations l10n) {
    if (_assessment.contains(type)) {
      return [(open, l10n.pushActionStartNow), (remindIn1Hour, l10n.pushActionRemind1h)];
    }
    if (_interview.contains(type)) {
      return [(open, l10n.pushActionViewInterview), (remindIn1Hour, l10n.pushActionRemind1h)];
    }
    switch (type) {
      case 'draft_application_reminder':
        return [(open, l10n.pushActionContinueApplying), (remindIn3Hours, l10n.pushActionRemindLater)];
      case 'promoted_job_match':
        return [(open, l10n.pushActionViewJob), (remindIn3Hours, l10n.pushActionRemindLater)];
      case 'locked_cv_draft_reminder':
        return [(open, l10n.pushActionOpen), (remindIn3Hours, l10n.pushActionRemindLater)];
    }
    return const [];
  }

  /// How long "remind me" waits, or null for other actions.
  static Duration? delayFor(String? actionId) => switch (actionId) {
        remindIn1Hour => const Duration(hours: 1),
        remindIn3Hours => const Duration(hours: 3),
        _ => null,
      };

  /// The app screen a push leads to (from its link), or null for "just open the app".
  static String? screenFor(Map<String, dynamic> data) {
    final raw = (data['url'] ?? data['link'])?.toString();
    final uri = raw == null ? null : Uri.tryParse(raw);
    return uri == null ? null : WebLinks.appLocationFor(uri);
  }

  /// What a notification carries: its screen, and its data to show it again for a reminder.
  static String payloadFor(Map<String, dynamic> data) =>
      jsonEncode({'path': screenFor(data), 'data': data.map((k, v) => MapEntry(k, '$v'))});

  static (String?, Map<String, dynamic>) readPayload(String? payload) {
    if (payload == null || payload.isEmpty) return (null, const {});
    try {
      final json = jsonDecode(payload);
      if (json is Map) {
        final data = json['data'];
        return (json['path'] as String?, data is Map ? Map<String, dynamic>.from(data) : const {});
      }
    } catch (_) {
      // An older payload: the path itself.
    }
    return (payload.startsWith('/') ? payload : null, const {});
  }

  /// A stable id per notification, so a reminder replaces it instead of piling up.
  static int idFor(Map<String, dynamic> data) =>
      Object.hash(data['type'], data['url'] ?? data['link'], data['title']) & 0x7fffffff;

  /// The app's language (Swahili until chosen, as in LocaleController).
  static Future<AppLocalizations> l10n() async {
    var code = 'sw';
    try {
      code = (await SharedPreferences.getInstance()).getString('app_locale') ?? 'sw';
    } catch (_) {}
    return lookupAppLocalizations(Locale(code == 'en' ? 'en' : 'sw'));
  }

  static Future<NotificationDetails> _details(Map<String, dynamic> data) async {
    final l10n = await PushActions.l10n();
    final buttons = buttonsFor(data['type']?.toString(), l10n);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        icon: icon,
        color: const Color(0xFF10B981),
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(data['body']?.toString() ?? ''),
        actions: [
          for (final (id, label) in buttons)
            AndroidNotificationAction(
              id,
              label,
              // "Start now" opens the app; "remind me" is handled without opening it.
              showsUserInterface: id == open,
              cancelNotification: true,
            ),
        ],
      ),
    );
  }

  /// Shows a push the server sent as data. Returns false when there is nothing to show.
  static Future<bool> show(FlutterLocalNotificationsPlugin plugin, Map<String, dynamic> data) async {
    final title = data['title']?.toString();
    final body = data['body']?.toString();
    if ((title ?? '').isEmpty && (body ?? '').isEmpty) return false;
    await plugin.show(idFor(data), title, body, await _details(data), payload: payloadFor(data));
    return true;
  }

  /// "Remind me later": the same notification again after [delay], with its buttons.
  static Future<void> remind(FlutterLocalNotificationsPlugin plugin, Map<String, dynamic> data, Duration delay) async {
    if (data.isEmpty) return;
    final l10n = await PushActions.l10n();
    final title = data['title']?.toString() ?? '';
    await plugin.zonedSchedule(
      idFor(data),
      l10n.pushReminderTitle(title),
      data['body']?.toString(),
      tz.TZDateTime.now(tz.UTC).add(delay),
      await _details(data),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: payloadFor(data),
    );
  }
}
