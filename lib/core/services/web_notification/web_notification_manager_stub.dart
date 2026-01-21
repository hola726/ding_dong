import 'web_notification_manager.dart';

WebNotificationManager createManager() => WebNotificationManagerStub();

class WebNotificationManagerStub implements WebNotificationManager {
  @override
  Future<bool> requestPermissions() async => false;

  @override
  void showNotification(String title, String body) {
    // No-op on non-web platforms
  }
}
