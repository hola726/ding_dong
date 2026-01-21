import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'package:flutter_timezone/flutter_timezone.dart' as ft;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'web_notification/web_notification_manager.dart';

/// 로컬 알림 관리 서비스
///
/// [flutter_local_notifications] 패키지를 사용하여 알림을 초기화하고 스케줄링합니다.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// 웹에서 스케줄된 알림을 관리하기 위한 타이머 맵
  final Map<int, Timer> _webTimers = {};

  /// 알림 서비스 초기화
  Future<void> init() async {
    // 1. Timezone 초기화
    tz.initializeTimeZones();
    try {
      // 2초 타임아웃 설정 (실기기 hang 방지)
      final String timeZoneName = await ft.FlutterTimezone.getLocalTimezone()
          .then((v) => v.toString())
          .timeout(
            const Duration(seconds: 2),
            onTimeout: () => 'UTC', // 타임아웃 시 UTC 폴백
          );
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      debugPrint('NotificationService: Timezone loaded: $timeZoneName');
    } catch (e) {
      debugPrint(
        'NotificationService: Timezone detection failed, fallback to UTC: $e',
      );
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // 2. Android 초기화 설정
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. iOS 초기화 설정 (v19.x 기준 속성 사용)
    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
          // 포그라운드 알림 노출 옵션
          defaultPresentAlert: true,
          defaultPresentBadge: true,
          defaultPresentSound: true,
          defaultPresentBanner: true,
          defaultPresentList: true,
          notificationCategories: [
            DarwinNotificationCategory(
              'todo_category',
              actions: [
                DarwinNotificationAction.plain(
                  'reshow_action',
                  '다시 알림 (즉시)',
                  options: {DarwinNotificationActionOption.foreground},
                ),
                DarwinNotificationAction.plain(
                  'snooze_5min_action',
                  '5분 뒤 알림',
                  options: {DarwinNotificationActionOption.foreground},
                ),
              ],
            ),
          ],
        );

    // 4. 통합 초기화 설정
    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // 5. Android 채널 생성 (포그라운드 알림 중요도 설정)
    final androidImplementation = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(
        const AndroidNotificationChannel(
          'ding_dong_channel_id',
          'DingDong Notifications',
          description: 'DingDong Reminder Notifications',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        ),
      );
    }

    debugPrint('NotificationService: Initialized successfully');
  }

  /// 알림 권한 요청 (Android 13+ / iOS / Web)
  Future<bool> requestPermissions() async {
    if (kIsWeb) {
      return await requestWebPermissions();
    }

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

  /// 웹 권한 요청
  Future<bool> requestWebPermissions() async {
    if (!kIsWeb) return false;
    return await WebNotificationManager.instance.requestPermissions();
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
      iOS: DarwinNotificationDetails(
        categoryIdentifier: 'todo_category',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        presentBanner: true,
        presentList: true,
      ),
    );

    if (kIsWeb) {
      WebNotificationManager.instance.showNotification(title, body);
      return;
    }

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

    if (kIsWeb) {
      // 웹에서는 zonedSchedule을 지원하지 않으므로 Timer로 구현
      final duration = scheduledDate.difference(DateTime.now());
      _webTimers[id]?.cancel();
      _webTimers[id] = Timer(duration, () {
        showNotification(id: id, title: title, body: body, payload: payload);
        _webTimers.remove(id);
      });
      debugPrint('NotificationService: Scheduled on Web for $scheduledDate');
      return;
    }

    try {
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
          iOS: DarwinNotificationDetails(
            categoryIdentifier: 'todo_category',
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            presentBanner: true,
            presentList: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      // Android 14+에서 SCHEDULE_EXACT_ALARM 권한이 없는 경우 예외 발생 가능
      debugPrint('Failed to schedule exact notification: $e');
      // 권한 문제일 경우 inexact 알람으로 재시도하거나 로그만 남김
      try {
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
            iOS: DarwinNotificationDetails(
              categoryIdentifier: 'todo_category',
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
              presentBanner: true,
              presentList: true,
            ),
          ),
          androidScheduleMode:
              AndroidScheduleMode.inexactAllowWhileIdle, // non-exact fallback
        );
      } catch (e2) {
        debugPrint('Failed to schedule even inexact notification: $e2');
      }
    }
  }

  /// 알림 취소
  Future<void> cancelNotification(int id) async {
    if (kIsWeb) {
      _webTimers[id]?.cancel();
      _webTimers.remove(id);
    }
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  final StreamController<String?> _onNotificationClick =
      StreamController<String?>.broadcast();

  Stream<String?> get onNotificationClick => _onNotificationClick.stream;

  /// 알림 탭 콜백 처리
  void _onNotificationTapped(NotificationResponse response) {
    if (response.actionId == 'reshow_action') {
      // 다시 알림 액션 클릭 시 payload 재발송
      debugPrint('Reshow action clicked for payload: ${response.payload}');
      if (response.payload != null) {
        _onNotificationClick.add('reshow:${response.payload}');
      }
    } else if (response.actionId == 'snooze_5min_action') {
      // 5분 뒤 알림 액션 클릭
      debugPrint('Snooze 5min action clicked for payload: ${response.payload}');
      if (response.payload != null) {
        _onNotificationClick.add('snooze_5min:${response.payload}');
      }
    } else if (response.payload != null) {
      debugPrint('Notification tapped payload: ${response.payload}');
      _onNotificationClick.add(response.payload);
    }
  }

  void dispose() {
    for (final timer in _webTimers.values) {
      timer.cancel();
    }
    _webTimers.clear();
    _onNotificationClick.close();
  }

  Future<void> updateBadgeCount(int count) async {
    if (kIsWeb) return; // 웹에서는 지원되지 않음 (또는 다른 API 필요)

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

  /// 타임존 정보 갱신 (해외 이동 등 대비)
  Future<void> refreshTimezone() async {
    try {
      final String timeZoneName = (await ft.FlutterTimezone.getLocalTimezone())
          .toString();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      debugPrint('Timezone refreshed: $timeZoneName');
    } catch (e) {
      debugPrint('Failed to refresh timezone: $e');
    }
  }
}
