import 'notification_service_stub.dart'
    if (dart.library.js_interop) 'notification_service_web.dart'
    if (dart.library.io) 'notification_service_io.dart';

abstract class NotificationService {
  Future<bool> requestPermission();
  Future<bool> scheduleDaily({
    required int hour,
    required int minute,
    required String title,
    required String body,
  });
  Future<bool> sendTest({required String title, required String body});
  Future<void> cancelDaily();

  factory NotificationService() => createNotificationService();
}
