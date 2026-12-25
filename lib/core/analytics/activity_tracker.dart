import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';

/// First-party product analytics (ported from NunuaPro): records what people do in the app so we
/// can see where they drop off and what they reach for. Stored by the server's /events endpoint,
/// totalled daily, pruned after 120 days; Admin > App Activity shows it and can clear it.
///
///     await ActivityTracker.instance.init(api: apiClient);
///     ActivityTracker.instance.track('job_search', props: {'query': q});
///     ActivityTracker.instance.screen('/job/:slug');
///
/// Design rules:
///  * Never hurts the app. [track] is synchronous and cannot throw; sending
///    happens in the background and every failure is swallowed.
///  * Batched. Events queue in memory and go out every 30 s, when 20 pile up,
///    and when the app is backgrounded.
///  * Survives being offline or killed: the queue is saved to disk when the
///    app pauses and after a failed send, and capped so it cannot grow forever.
///  * Works before login. Events carry an install id that stays the same
///    across sign-up, so the backend can join what someone did before they had
///    an account. The auth token (added by [ApiClient]) ties later events to
///    the user.
///  * No personal data. Never put phone numbers, names, addresses or
///    coordinates in `props`; the backend also drops keys that look like them.
class ActivityTracker with WidgetsBindingObserver {
  ActivityTracker._();
  static final ActivityTracker instance = ActivityTracker._();

  static const _installKey = 'activity_install_id';
  static const _queueKey = 'activity_queue';
  static const _maxQueue = 300;
  static const _batchSize = 50;
  static const _flushEvery = Duration(seconds: 30);
  static const _flushAt = 20;
  static const _newSessionAfter = Duration(minutes: 30);

  ApiClient? _api;
  SharedPreferences? _prefs;
  String _installId = '';
  String _sessionId = '';
  String? _version;
  String? _platform;
  Timer? _timer;
  DateTime? _pausedAt;
  String? _lastScreen;
  bool _sending = false;
  final List<Map<String, dynamic>> _queue = [];

  bool get isReady => _api != null;

  /// Call once at startup, after the [ApiClient] exists. Safe to await: it only
  /// reads local storage, never the network.
  Future<void> init({required ApiClient api}) async {
    if (isReady) return;
    try {
      _api = api;
      _prefs = await SharedPreferences.getInstance();
      _installId = _prefs!.getString(_installKey) ?? _newId();
      await _prefs!.setString(_installKey, _installId);
      _sessionId = _newId();
      _platform = kIsWeb ? null : (Platform.isIOS ? 'ios' : (Platform.isAndroid ? 'android' : null));
      // Set at build time (--dart-define=APP_VERSION=1.2.0); none when not given.
      const version = String.fromEnvironment('APP_VERSION');
      _version = version.isEmpty ? null : version;

      _restoreQueue();
      WidgetsBinding.instance.addObserver(this);
      _timer = Timer.periodic(_flushEvery, (_) => flush());
      track('app_opened', props: {'cold_start': true});
    } catch (e) {
      debugPrint('ActivityTracker init failed: $e');
      _api = null;
    }
  }

  /// Record that [name] happened. [name] is snake_case, e.g. `shop_favorited`.
  void track(String name, {String? screen, Map<String, Object?>? props}) {
    if (!isReady) return;
    try {
      final clean = <String, Object>{};
      props?.forEach((k, v) {
        if (v is String || v is num || v is bool) clean[k] = v!;
      });
      _queue.add({
        'name': name,
        if (screen != null) 'screen': screen,
        if (clean.isNotEmpty) 'props': clean,
        'at': DateTime.now().toUtc().toIso8601String(),
      });
      if (_queue.length > _maxQueue) {
        _queue.removeRange(0, _queue.length - _maxQueue);
      }
      if (_queue.length >= _flushAt) unawaited(flush());
    } catch (_) {}
  }

  /// A screen came into view. [route] must be a route template with no ids in
  /// it (`/storefront/:id`), so the same screen groups together. Repeats of
  /// the same screen back-to-back are ignored.
  void screen(String route) {
    if (!isReady || route == _lastScreen) return;
    _lastScreen = route;
    track('screen_view', screen: route);
  }

  /// Send what is queued. Called by the timer and lifecycle; rarely needed
  /// directly.
  Future<void> flush() async {
    final api = _api;
    if (api == null || _sending || _queue.isEmpty) return;
    _sending = true;
    // Taken out of the saved queue before sending: if the app is closed mid-send, a restored queue
    // must not send the same events again (it doubled the counts). A failure puts them back.
    final batch = _queue.take(_batchSize).toList();
    _queue.removeRange(0, batch.length);
    _saveQueue();
    try {
      await api.post('/events', data: {
        'install_id': _installId,
        'session_id': _sessionId,
        if (_platform != null) 'platform': _platform,
        if (_version != null) 'app_version': _version,
        'events': batch,
      });
    } catch (_) {
      // Offline or server trouble: keep the events (first, in order) and try again later.
      _queue.insertAll(0, batch);
      if (_queue.length > _maxQueue) _queue.removeRange(_maxQueue, _queue.length);
      _saveQueue();
    } finally {
      _sending = false;
    }
    if (_queue.length >= _batchSize) unawaited(flush());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!isReady) return;
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
      _saveQueue();
      unawaited(flush());
    } else if (state == AppLifecycleState.resumed && _pausedAt != null) {
      if (DateTime.now().difference(_pausedAt!) > _newSessionAfter) {
        _sessionId = _newId();
        _lastScreen = null; // the screen we return to counts as viewed again
      }
      _pausedAt = null;
      track('app_opened', props: {'cold_start': false});
    }
  }

  void _restoreQueue() {
    try {
      final raw = _prefs?.getString(_queueKey);
      if (raw == null) return;
      for (final e in jsonDecode(raw) as List) {
        _queue.add(Map<String, dynamic>.from(e as Map));
      }
    } catch (_) {
      _prefs?.remove(_queueKey);
    }
  }

  void _saveQueue() {
    try {
      _prefs?.setString(_queueKey, jsonEncode(_queue));
    } catch (_) {}
  }

  static String _newId() {
    final r = Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  @visibleForTesting
  void resetForTest() {
    _timer?.cancel();
    _api = null;
    _queue.clear();
    _lastScreen = null;
    _sending = false;
  }

  @visibleForTesting
  List<Map<String, dynamic>> get queuedForTest => List.unmodifiable(_queue);
}
