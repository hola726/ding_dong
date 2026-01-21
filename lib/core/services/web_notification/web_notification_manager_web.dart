import 'dart:html' as html;
import 'web_notification_manager.dart';

WebNotificationManager createManager() => WebNotificationManagerWeb();

class WebNotificationManagerWeb implements WebNotificationManager {
  @override
  Future<bool> requestPermissions() async {
    final permission = await html.Notification.requestPermission();
    return permission == 'granted';
  }

  @override
  void showNotification(String title, String body) {
    print(
      'WebNotificationManager: showNotification called. Permission: ${html.Notification.permission}',
    );
    if (html.Notification.permission == 'granted') {
      try {
        final notification = html.Notification(title, body: body);
        print('WebNotificationManager: Notification object created.');

        notification.onClick.listen((event) {
          print('WebNotificationManager: Notification clicked!');
        });

        notification.onShow.listen((event) {
          print('WebNotificationManager: Notification displayed (onShow)!');
        });

        notification.onError.listen((event) {
          print('WebNotificationManager: Notification error: $event');
        });
      } catch (e) {
        print('WebNotificationManager: Exception creating notification: $e');
      }
    } else {
      print(
        'WebNotificationManager: Cannot show notification - permission not granted',
      );
    }
  }
}
