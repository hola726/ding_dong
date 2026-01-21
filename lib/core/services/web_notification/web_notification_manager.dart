import 'web_notification_manager_stub.dart'
    if (dart.library.html) 'web_notification_manager_web.dart';

abstract class WebNotificationManager {
  static WebNotificationManager? _instance;

  static WebNotificationManager get instance {
    _instance ??= createManager();
    return _instance!;
  }

  Future<bool> requestPermissions();
  void showNotification(String title, String body);
}
