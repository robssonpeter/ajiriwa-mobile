import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../navigation/app_router.dart';
import '../navigation/web_links.dart';
import 'push_actions.dart';
import 'push_background.dart';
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

  /// Notification taps read by MainActivity from the tap's launch intent. The Firebase plugin's own
  /// onMessageOpenedApp did not fire for taps with the app in the background (seen on Android 17),
  /// so the activity hands the push data over itself.
  static const _tapChannel = MethodChannel('net.ajiriwa.app/push_tap');

  FirebaseMessaging? _messaging;
  void Function(String path)? _onOpenPath;
  String? _registeredToken;
  bool _authenticated = false;

  /// Taps already handled (a tap can arrive both from MainActivity and from the plugin).
  final _handledMessages = <String>{};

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

      // The status-bar icon (res/drawable/ic_notification.xml). It was '@mipmap/ic_launcher' until the
      // app icon became 'launcher_icon': the missing resource threw here and switched all of push off,
      // so taps opened only the dashboard. A failure here now only loses foreground banners.
      await _initLocalNotifications();

      // iOS shows foreground pushes itself; Android needs a local notification (see below).
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _openTap(m.messageId, m.data));
      if (Platform.isAndroid) {
        _tapChannel.setMethodCallHandler((call) async {
          if (call.method == 'tap' && call.arguments is Map) {
            final data = Map<String, dynamic>.from(call.arguments as Map);
            _openTap(data['message_id'] as String?, data);
          }
        });
      }
      messaging.onTokenRefresh.listen((token) {
        if (_authenticated) _sendToken(token);
      });

      // App launched by tapping a notification while terminated.
      final initial = await messaging.getInitialMessage();
      if (initial != null) _openTap(initial.messageId, initial.data);
      if (Platform.isAndroid) {
        final launchTap = await _tapChannel.invokeMapMethod<String, dynamic>('initialTap');
        if (launchTap != null) _openTap(launchTap['message_id'] as String?, launchTap);
      }
    } catch (e, st) {
      _messaging = null;
      appLogger.w('Push init failed — push disabled', error: e, stackTrace: st);
    }
  }

  static const _notificationIcon = '@drawable/ic_notification';

  /// Local notifications: the banner for pushes that arrive while the app is open (Android), and its
  /// tap. Never throws, so a problem here cannot stop taps on the system's notifications.
  Future<void> _initLocalNotifications() async {
    try {
      await _local.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings(_notificationIcon),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _onLocalResponse,
        onDidReceiveBackgroundNotificationResponse: onNotificationActionInBackground,
      );

      await _local
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(const AndroidNotificationChannel(
            channelId,
            'Ajiriwa notifications',
            description: 'Applications, interviews and job alerts',
            importance: Importance.high,
          ));

      // The app opened from one of its own notifications (a push it showed with buttons).
      final launch = await _local.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp == true && response != null) _onLocalResponse(response);
    } catch (e, st) {
      appLogger.w('Local notifications unavailable', error: e, stackTrace: st);
    }
  }

  /// A tap on one of the app's own notifications, or one of its buttons.
  void _onLocalResponse(NotificationResponse response) {
    final (path, data) = PushActions.readPayload(response.payload);
    final delay = PushActions.delayFor(response.actionId);
    if (delay != null) {
      PushActions.remind(_local, data, delay);
      return;
    }
    _open(path ?? (data.isEmpty ? null : _destination(data)));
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

  Future<void> _sendToken(String token) async {
    if (token == _registeredToken) return;
    await _apiClient.post('/devices', data: {
      'token': token,
      'platform': Platform.isIOS ? 'ios' : 'android',
      // This app shows pushes itself, with buttons, so the server sends them as data (Android).
      if (Platform.isAndroid) 'features': ['actions'],
    });
    _registeredToken = token;
  }

  Future<void> _showForeground(RemoteMessage message) async {
    if (!Platform.isAndroid) return;
    // Sent as data (this app shows it itself): with its buttons.
    if (message.notification == null) {
      await PushActions.show(_local, message.data);
      return;
    }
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
          icon: _notificationIcon,
          color: Color(0xFF10B981),
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: PushActions.payloadFor(message.data),
    );
  }

  /// Where a tapped push should land: its specific screen, else the notifications list.
  String _destination(Map<String, dynamic> data) => pathFor(data) ?? AppRouter.notificationsPath;

  void _openTap(String? messageId, Map<String, dynamic> data) {
    if (messageId != null && !_handledMessages.add(messageId)) return;
    _open(_destination(data));
  }

  void _open(String? path) {
    if (path == null || path.isEmpty) return;
    final open = _onOpenPath;
    if (open == null || !_authenticated) {
      // Before sign-in is confirmed (a tap that started the app): the router opens it once the user
      // is signed in, instead of racing start-up's own trip through login to the dashboard.
      AppRouter.deferredLocation = path;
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

    final screen = WebLinks.appLocationFor(uri);
    if (screen != null) return screen;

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
