import 'package:flutter/services.dart';
import 'speech_recognition_service.dart';

class _NativeSpeechRecognitionService implements SpeechRecognitionService {
  _NativeSpeechRecognitionService() {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onTranscript':
          final text = call.arguments as String? ?? '';
          _onTranscript?.call(text);
          break;
        case 'onDone':
          _onDone?.call();
          break;
      }
      return null;
    });
  }

  static const _channel = MethodChannel('com.venturecity/speech_rec');
  void Function(String text)? _onTranscript;
  void Function()? _onDone;

  @override
  bool get isSupported => true;

  @override
  void setCallbacks({
    void Function(String text)? onTranscript,
    void Function()? onDone,
  }) {
    _onTranscript = onTranscript;
    _onDone = onDone;
  }

  @override
  Future<bool> startListening() async {
    try {
      return await _channel.invokeMethod<bool>('startListening') ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stopListening() async {
    try {
      await _channel.invokeMethod<bool>('stopListening');
    } catch (_) {}
  }
}

SpeechRecognitionService createSpeechRecognitionService() =>
    _NativeSpeechRecognitionService();
