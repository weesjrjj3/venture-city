import 'package:web/web.dart' as web;
import 'speech_service.dart';

class _WebSpeechService implements SpeechService {
  @override
  Future<void> speak(String text, {double rate = 0.92}) async {
    try {
      final synth = web.window.speechSynthesis;
      synth.cancel();
      final utterance = web.SpeechSynthesisUtterance(text);
      utterance.lang = 'en-US';
      utterance.rate = rate;
      utterance.pitch = 1.02;
      synth.speak(utterance);
    } catch (_) {
      // Gracefully ignore when browser TTS is unavailable.
    }
  }

  @override
  void stop() {
    try {
      web.window.speechSynthesis.cancel();
    } catch (_) {}
  }
}

SpeechService createSpeechService() => _WebSpeechService();
