import 'speech_service.dart';

class _StubSpeechService implements SpeechService {
  @override
  Future<void> speak(String text, {double rate = 0.92}) async {
    // Native platforms can plug in flutter_tts here when online.
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  @override
  void stop() {}
}

SpeechService createSpeechService() => _StubSpeechService();
