import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

/// Must be top-level. Runs when a message arrives in the background.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM [background] ${message.messageId}');
}

const _channel = AndroidNotificationChannel(
  'high_importance_channel',
  'Notifications',
  importance: Importance.high,
);

final _local = FlutterLocalNotificationsPlugin();

/// TODO: navigate according to the payload agreed with the backend.
/// May run before runApp, so the navigator can still be null then.
void _handleTap(Map<String, dynamic> data) {
  debugPrint('FCM tapped: $data');
}

void _handlePayload(String? payload) {
  if (payload == null) return;
  _handleTap(jsonDecode(payload) as Map<String, dynamic>);
}

class FcmService {
  FcmService(this._api);
  final ApiClient _api;
  StreamSubscription<String>? _registeredSub;
  String? _fid;

  /// Call once from main(), after Firebase.initializeApp.
  static Future<void> listenForMessages() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) => _handlePayload(r.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // iOS shows foreground notifications itself.
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
            alert: true, badge: true, sound: true);

    // App is open: Android needs a local notification.
    FirebaseMessaging.onMessage.listen((m) async {
      final n = m.notification;
      if (n == null || defaultTargetPlatform != TargetPlatform.android) return;
      await _local.show(
        id: m.messageId.hashCode,
        title: n.title,
        body: n.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: jsonEncode(m.data),
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((m) => _handleTap(m.data));

    // App launched by tapping a notification.
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) _handleTap(initial.data);
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _handlePayload(launch!.notificationResponse?.payload);
    }
  }

  /// Call after login/register, or when a saved session exists.
  Future<void> onLogin() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      // iOS: the APNs token must exist before register().
      if (defaultTargetPlatform == TargetPlatform.iOS &&
          await messaging.getAPNSToken() == null) {
        return;
      }

      // Listen first, then register.
      await _registeredSub?.cancel();
      _registeredSub = messaging.onRegistered.listen(_send);
      await messaging.register();
    } catch (e) {
      debugPrint('FCM onLogin failed: $e');
    }
  }

  Future<void> _send(String fid) async {
    _fid = fid;
    if (kDebugMode) debugPrint('FCM FID: $fid');
    try {
      // TODO: confirm the path and field with the backend team.
      await _api.post<dynamic>('/auth/fcm-token', data: {'fcm_token': fid});
    } catch (e) {
      debugPrint('FCM upload failed: $e');
    }
  }

  /// Call BEFORE the server logout, while still authenticated.
  Future<void> removeFromServer() async {
    if (_fid == null) return;
    try {
      // TODO: confirm the path with the backend team.
      await _api.post<dynamic>('/auth/fcm-token/remove',
          data: {'fcm_token': _fid});
    } catch (e) {
      debugPrint('FCM remove failed: $e');
    }
  }

  /// Local cleanup after logout or an expired session.
  Future<void> onLogout() async {
    await _registeredSub?.cancel();
    _registeredSub = null;
    _fid = null;
    try {
      await FirebaseMessaging.instance.unregister();
    } catch (_) {}
  }
}

final fcmServiceProvider = Provider<FcmService>(
  (ref) => FcmService(ref.read(apiClientProvider)),
);