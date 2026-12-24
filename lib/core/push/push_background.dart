import 'dart:ui';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'push_actions.dart';

/// The local notifications plugin set up for a background isolate (no tap callback: a tap that
/// opens the app is read by PushService when it starts).
Future<FlutterLocalNotificationsPlugin> _plugin() async {
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    const InitializationSettings(android: AndroidInitializationSettings(PushActions.icon)),
    onDidReceiveBackgroundNotificationResponse: onNotificationActionInBackground,
  );
  return plugin;
}

/// A push arriving while the app is in the background or closed. The server sends pushes as data
/// to app versions that show them themselves (with buttons); nothing else needs handling here.
@pragma('vm:entry-point')
Future<void> onPushInBackground(RemoteMessage message) async {
  if (message.notification != null) return; // Android already shows it
  DartPluginRegistrant.ensureInitialized();
  await PushActions.show(await _plugin(), message.data);
}

/// A button pressed on a notification while the app is not running, one that does not open the
/// app ("Remind me later"): shows the notification again later.
@pragma('vm:entry-point')
Future<void> onNotificationActionInBackground(NotificationResponse response) async {
  final delay = PushActions.delayFor(response.actionId);
  if (delay == null) return;
  DartPluginRegistrant.ensureInitialized();
  final (_, data) = PushActions.readPayload(response.payload);
  await PushActions.remind(await _plugin(), data, delay);
}
