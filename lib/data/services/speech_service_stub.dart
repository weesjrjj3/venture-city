import 'speech_service.dart';

class _StubSpeechService implements SpeechService {
  @override
  Future<void> speak(String text, {double rate = 0.92}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  @override
  Future<void> playSfx(String type) async {}

  @override
  void stop() {}
}

SpeechService createSpeechService() => _StubSpeechService();
