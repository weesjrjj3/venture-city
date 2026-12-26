import 'notification_service.dart';

class _StubNotificationService implements NotificationService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> scheduleDaily({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async =>
      true;

  @override
  Future<bool> sendTest({required String title, required String body}) async => true;

  @override
  Future<void> cancelDaily() async {}
}

NotificationService createNotificationService() => _StubNotificationService();
