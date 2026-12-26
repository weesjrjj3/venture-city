import 'package:flutter/services.dart';
import 'speech_service.dart';

class _NativeSpeechService implements SpeechService {
  static const _channel = MethodChannel('com.venturecity/audio');

  @override
  Future<void> speak(String text, {double rate = 0.92}) async {
    try {
      await _channel.invokeMethod<bool>('speak', {
        'text': text,
        'rate': rate,
        'lang': 'en-US',
      });
    } on MissingPluginException {
      // Desktop/unit tests without native channel handler fall back gracefully.
    } catch (_) {
      // Never crash UI on audio channel errors.
    }
  }

  @override
  Future<void> playSfx(String type) async {
    try {
      await _channel.invokeMethod<bool>('playSfx', {'type': type});
    } on MissingPluginException {
      // Ignore on unsupported desktop hosts.
    } catch (_) {}
  }

  @override
  void stop() {
    _channel.invokeMethod<bool>('stop').catchError((_) => null);
  }
}

SpeechService createSpeechService() => _NativeSpeechService();
