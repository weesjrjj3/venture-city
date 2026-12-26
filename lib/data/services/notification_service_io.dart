import 'package:flutter/services.dart';
import 'notification_service.dart';

class _NativeNotificationService implements NotificationService {
  static const _channel = MethodChannel('com.venturecity/notifications');

  @override
  Future<bool> requestPermission() async {
    try {
      return await _channel.invokeMethod<bool>('requestPermission') ?? false;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> scheduleDaily({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    try {
      return await _channel.invokeMethod<bool>('scheduleDaily', {
            'hour': hour,
            'minute': minute,
            'title': title,
            'body': body,
          }) ??
          false;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> sendTest({required String title, required String body}) async {
    try {
      return await _channel.invokeMethod<bool>('sendTest', {
            'title': title,
            'body': body,
          }) ??
          false;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> cancelDaily() async {
    try {
      await _channel.invokeMethod<bool>('cancel');
    } catch (_) {}
  }
}

NotificationService createNotificationService() => _NativeNotificationService();
