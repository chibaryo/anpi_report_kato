import 'dart:convert';
import 'dart:io';

import '../../providers/api/notification_refresh.dart';
import '../../router/app_router.dart';
import '../../router/notification_navigation.dart';
import 'package:auto_route/auto_route.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../config/app_env.dart';
import 'push_message_policy.dart';

//final pushNotifications = PushNotificationService();
final String fcmVapidKey = AppEnv.current.fcmVapidKey;

class PushNotificationService {
  // Singleton instance
  static final PushNotificationService _instance = PushNotificationService._internal();
  factory PushNotificationService() => _instance;

  late final RootStackRouter appRouter; // Use `late` to initialize it in `init()`

  // Private constructor
  PushNotificationService._internal();

  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  final FirebaseMessaging messaging = FirebaseMessaging.instance;

  static final AndroidNotificationChannel channel = AndroidNotificationChannel(
    'fcm_kato_anpi_app_channel',
    'Katosansho Anpi App Notifications',
    description: 'This channel is used for Katosansho Anpi App notifications.',
    importance: Importance.high,
  );

  /// Initialize the service with dependencies (appRouter)
  void init({required RootStackRouter router}) {
    appRouter = router;
  }

  static Future<void> initLocalNotification() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    ); 

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          onDidReceiveBackgroundNotificationResponse,
    );

    if (Platform.isAndroid) {
      await requestAndroidPermissions();
    }
  }

  static void onDidReceiveNotificationResponse(NotificationResponse notificationResponse) {
    debugPrint("***### Notification clicked! ***");
    Map notificationPayload = jsonDecode(notificationResponse.payload!);
    final notiId = notificationPayload["notificationId"];
    debugPrint("notificationId: ${notificationPayload["notificationId"].toString()}");

    NotificationRefreshBus.request();
    if (notificationPayload['type'] == notiDeletedType) return;
    debugPrint("Navigate to PostEnquetePage...");
    navigateToPostEnquete(_instance.appRouter, notiId.toString());
  }

  static void onDidReceiveBackgroundNotificationResponse(NotificationResponse notificationResponse) {
    debugPrint('onDidReceiveBackgroundNotificationResponse: $notificationResponse');
  }

  static Future<void> requestAndroidPermissions() async {
    await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();
  }

  static void initializePushNotifications({
    required Future<void> Function(RemoteMessage) handler,
  }) {
    // Set the background handler
    //FirebaseMessaging.onBackgroundMessage(handler);

/*    // Initialize local notifications
    flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel); */

    FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> handleNotification() async {
    RemoteMessage? initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      NotificationRefreshBus.request();
      if (isNotiDeleted(initialMessage.data)) return;
      navigateToPostEnquete(appRouter, initialMessage.data['notificationId'].toString());
    }

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("### opened a message ###");
      NotificationRefreshBus.request();
      if (isNotiDeleted(message.data)) return;
      final receivedNotiId = message.data['notificationId'];
      navigateToPostEnquete(appRouter, receivedNotiId.toString());
    });

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      final android = message.notification?.android;
      final messageData = message.data;

      handleForegroundData(
        messageData,
        showable: notification != null && android != null,
        refresh: NotificationRefreshBus.request,
        show: () {
          flutterLocalNotificationsPlugin.show(
            id: notification.hashCode,
            title: notification!.title,
            body: notification.body,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                channel.id,
                channel.name,
                channelDescription: channel.description,
                icon: '@mipmap/ic_launcher',
              ),
            ),
            payload: jsonEncode(messageData),
          );
        },
      );
    });
  }

  Future<void> settingPushNotification() async {
    await _requestPermission();
  }

  Future<void> _requestPermission() async {
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<String?> getFcmToken() async {
    return await messaging.getToken(vapidKey: fcmVapidKey);
  }

  Future<void> subscribeToNoticeAll() async {
    debugPrint("Registered to notice_all");
    return await messaging.subscribeToTopic("notice_all");
  }
}
