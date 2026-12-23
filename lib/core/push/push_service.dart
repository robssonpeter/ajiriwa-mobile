import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../navigation/app_router.dart';
import '../network/api_client.dart';
import '../utils/app_logger.dart';

/// Push notifications (FCM): device registration with the Ajiriwa API, foreground display
/// and tap-to-open routing.
///
/// The backend mirrors every in-app notification to registered devices, so nothing here is
/// specific to a notification type. Permission is requested after login, not at launch.
class PushService {
  /// Android channel id; must match `default_notification_channel_id` in AndroidManifest.xml.
  static const String channelId = 'ajiriwa_default';

  final ApiClient _apiClient;
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  FirebaseMessaging? _messaging;
  void Function(String path)? _onOpenPath;
  String? _pendingPath;
  String? _registeredToken;
  bool _authenticated = false;

  /// Creates the service.
  PushService({required ApiClient apiClient}) : _apiClient = apiClient;

  bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Initialise Firebase and the notification listeners. Never throws: push is optional and
  /// must not block app start.
  Future<void> init({required void Function(String path) onOpenPath}) async {
    if (!_supported) return;
    _onOpenPath = onOpenPath;

    try {
      await Firebase.initializeApp();
      final messaging = _messaging = FirebaseMessaging.instance;

      await _local.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) => _open(response.payload),
      );

      await _local
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(const AndroidNotificationChannel(
            channelId,
            'Ajiriwa notifications',
            description: 'Applications, interviews and job alerts',
            importance: Importance.high,
          ));

      // iOS shows foreground pushes itself; Android needs a local notification (see below).
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(_destination(m.data)));
      messaging.onTokenRefresh.listen((token) {
        if (_authenticated) _sendToken(token);
      });

      // App launched by tapping a notification while terminated.
      final initial = await messaging.getInitialMessage();
      if (initial != null) _pendingPath = _destination(initial.data);
    } catch (e, st) {
      _messaging = null;
      appLogger.w('Push init failed — push disabled', error: e, stackTrace: st);
    }
  }

  /// Ask for permission (first time only) and register this device with the API. Call once
  /// the user is authenticated.
  Future<void> registerDevice() async {
    final messaging = _messaging;
    if (messaging == null) return;
    _authenticated = true;

    try {
      // Register even if the user declines: the token is harmless without permission, and
      // pushes start showing as soon as they enable notifications in system settings.
      await messaging.requestPermission();

      final token = await messaging.getToken();
      if (token != null) await _sendToken(token);
    } catch (e) {
      appLogger.w('Push device registration failed', error: e);
    }
  }

  /// Remove this device from the user's account. Call before logging out, while the API
  /// token is still valid.
  Future<void> unregisterDevice() async {
    _authenticated = false;
    final token = _registeredToken;
    _registeredToken = null;
    if (_messaging == null || token == null) return;

    try {
      await _apiClient.delete('/devices', data: {'token': token});
    } catch (e) {
      appLogger.w('Push device unregistration failed', error: e);
    }
  }

  /// Open a notification tap that arrived before the user was signed in.
  void openPending() {
    final path = _pendingPath;
    _pendingPath = null;
    if (path != null) _open(path);
  }

  Future<void> _sendToken(String token) async {
    if (token == _registeredToken) return;
    await _apiClient.post('/devices', data: {
      'token': token,
      'platform': Platform.isIOS ? 'ios' : 'android',
    });
    _registeredToken = token;
  }

  Future<void> _showForeground(RemoteMessage message) async {
    if (!Platform.isAndroid) return;
    final title = message.notification?.title ?? message.data['title'] as String?;
    final body = message.notification?.body ?? message.data['body'] as String?;
    if (title == null && body == null) return;

    await _local.show(
      message.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Ajiriwa notifications',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: _destination(message.data),
    );
  }

  /// Where a tapped push should land: its specific screen, else the notifications list.
  String _destination(Map<String, dynamic> data) => pathFor(data) ?? AppRouter.notificationsPath;

  void _open(String? path) {
    if (path == null || path.isEmpty) return;
    final open = _onOpenPath;
    if (open == null || !_authenticated) {
      _pendingPath = path;
      return;
    }
    open(path);
  }

  /// Map a push payload's web URL (e.g. `/view-job/{slug}`) to an in-app route, or null to
  /// just open the app.
  static String? pathFor(Map<String, dynamic> data) {
    final raw = (data['url'] ?? data['link']) as String?;
    final uri = raw == null ? null : Uri.tryParse(raw);
    if (uri == null) return null;

    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final jobIndex = segments.indexOf('view-job');
    if (jobIndex != -1 && jobIndex + 1 < segments.length) {
      return '/job/${segments[jobIndex + 1]}';
    }
    // An assessment invitation: the website's /assessment/<token> page is /assessments/<token> here
    final assessmentIndex = segments.indexOf('assessment');
    if (assessmentIndex != -1 && assessmentIndex + 1 < segments.length) {
      return '/assessments/${segments[assessmentIndex + 1]}';
    }
    // A coming interview: the website's /my-interviews is the app's My Interviews, where attendance
    // is confirmed (checked before the generic 'application' match below)
    if (segments.contains('my-interviews')) return AppRouter.interviewsPath;
    // An employer's offer of several times (the website's /interview/schedule/<token> page)
    if (segments.contains('interview') && segments.contains('schedule')) return AppRouter.interviewsPath;
    if (segments.contains('auto-apply')) return AppRouter.autoApplyPath;
    if (segments.any((s) => s.contains('job-alert'))) return AppRouter.jobAlertsPath;
    if (segments.any((s) => s.contains('application'))) return AppRouter.applicationsPath;
    return null;
  }
}
