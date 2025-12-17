import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'package:flutter_timezone/flutter_timezone.dart' as ft;

/// 로컬 알림 관리 서비스
///
/// [flutter_local_notifications] 패키지를 사용하여 알림을 초기화하고 스케줄링합니다.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// 알림 서비스 초기화
  Future<void> init() async {
    // 1. Timezone 초기화
    tz.initializeTimeZones();
    final String timeZoneName = (await ft.FlutterTimezone.getLocalTimezone())
        .toString();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    // 2. Android 초기화 설정
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. iOS 초기화 설정
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestSoundPermission: false, // 초기화 시 권한 요청 안함 (별도 요청)
          requestBadgePermission: false,
          requestAlertPermission: false,
        );

    // 4. 통합 초기화 설정
    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  /// 알림 권한 요청 (Android 13+ / iOS)
  Future<bool> requestPermissions() async {
    bool? isAndroidGranted = false;
    bool? isIOSGranted = false;

    // Android
    final androidImplementation = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      isAndroidGranted = await androidImplementation
          .requestNotificationsPermission();
    }

    // iOS
    final iosImplementation = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    if (iosImplementation != null) {
      isIOSGranted = await iosImplementation.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    return (isAndroidGranted ?? false) || (isIOSGranted ?? false);
  }

  /// 즉시 알림 발송
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'ding_dong_channel_id', // Channel ID
          'DingDong Notifications', // Channel Name
          channelDescription: 'DingDong Reminder Notifications',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  /// 특정 시간에 알림 스케줄링
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    // 과거 시간이면 스케줄링 하지 않음 (또는 즉시 발송)
    if (scheduledDate.isBefore(DateTime.now())) return;

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'ding_dong_channel_id',
          'DingDong Notifications',
          channelDescription: 'DingDong Reminder Notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// 알림 취소
  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  final StreamController<String?> _onNotificationClick =
      StreamController<String?>.broadcast();

  Stream<String?> get onNotificationClick => _onNotificationClick.stream;

  /// 알림 탭 콜백 처리
  void _onNotificationTapped(NotificationResponse response) {
    if (response.payload != null) {
      debugPrint('Notification tapped payload: ${response.payload}');
      _onNotificationClick.add(response.payload);
    }
  }

  void dispose() {
    _onNotificationClick.close();
  }

  Future<void> updateBadgeCount(int count) async {
    final isSupported = await FlutterAppBadger.isAppBadgeSupported();
    if (!isSupported) return;

    if (count > 0) {
      FlutterAppBadger.updateBadgeCount(count);
    } else {
      FlutterAppBadger.removeBadge();
    }
  }

  /// 앱이 종료된 상태에서 알림을 누르고 실행되었는지 확인
  Future<String?> getAppLaunchPayload() async {
    final NotificationAppLaunchDetails? notificationAppLaunchDetails =
        await _flutterLocalNotificationsPlugin
            .getNotificationAppLaunchDetails();

    if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
      return notificationAppLaunchDetails?.notificationResponse?.payload;
    }
    return null;
  }
}
