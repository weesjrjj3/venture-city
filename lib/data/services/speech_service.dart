import 'speech_service_stub.dart'
    if (dart.library.js_interop) 'speech_service_web.dart';

abstract class SpeechService {
  Future<void> speak(String text, {double rate = 0.92});
  void stop();

  factory SpeechService() => createSpeechService();
}
