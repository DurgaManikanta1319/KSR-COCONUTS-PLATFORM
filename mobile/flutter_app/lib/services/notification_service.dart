import 'dart:ui' show Color;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Top-level background handler so Android delivers FCM alerts even when app is closed.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    await NotificationService.init();
    final title = message.notification?.title ??
        (message.data['title']?.toString() ?? 'KSR Coconuts');
    final body = message.notification?.body ??
        (message.data['body']?.toString() ?? '');
    if (message.notification == null && body.isNotEmpty) {
      await NotificationService.showInstantNotification(
        id: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
        title: title,
        body: body,
        payload: message.data['type']?.toString(),
      );
    }
  } catch (_) {
    // Ignore when Firebase is not configured
  }
}

/// Handles local Android system push notifications & FCM background/foreground alerts.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static bool _fcmInitialized = false;

  static const String _channelId = 'ksr_farm_alerts';
  static const String _channelName = 'KSR Coconuts Farm Alerts';
  static const String _channelDesc =
      'Instant offers, harvest alerts, and order updates from KSR Coconuts.';

  static Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);

      await _plugin.initialize(settings: initSettings);

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      await androidPlugin?.requestNotificationsPermission();
      _initialized = true;
    } catch (_) {
      // Ignore on headless tests or unsupported platforms
    }
  }

  static Future<void> initFcm({
    required Future<void> Function(String token) onToken,
  }) async {
    if (_fcmInitialized || kIsWeb) return;
    try {
      await init();
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await messaging.subscribeToTopic('ksr_all');

      messaging.onRegistered.listen((newToken) {
        if (newToken.isNotEmpty) {
          onToken(newToken);
        }
      });
      await messaging.register();

      FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
        final title = msg.notification?.title ??
            (msg.data['title']?.toString() ?? 'KSR Coconuts');
        final body = msg.notification?.body ??
            (msg.data['body']?.toString() ?? '');
        if (body.isNotEmpty) {
          showInstantNotification(
            id: msg.messageId.hashCode & 0x7fffffff,
            title: title,
            body: body,
            payload: msg.data['type']?.toString(),
          );
        }
      });

      _fcmInitialized = true;
    } catch (_) {
      // Gracefully no-op when google-services.json is not yet added or in tests
    }
  }

  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) return;
    try {
      if (!_initialized) await init();
      final androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        color: const Color(0xFF0E4A24),
        icon: '@mipmap/ic_launcher',
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(
          body,
          contentTitle: title,
          summaryText: '💚 KSR COCONUTS • Freshness You Can Trust!',
        ),
      );
      final details = NotificationDetails(android: androidDetails);
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );
    } catch (_) {
      // Ignore on headless tests or unsupported platforms
    }
  }
}
