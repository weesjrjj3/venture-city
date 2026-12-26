import 'speech_service_stub.dart'
    if (dart.library.js_interop) 'speech_service_web.dart'
    if (dart.library.io) 'speech_service_io.dart';

abstract class SpeechService {
  Future<void> speak(String text, {double rate = 0.92});
  Future<void> playSfx(String type);
  void stop();

  factory SpeechService() => createSpeechService();
}
