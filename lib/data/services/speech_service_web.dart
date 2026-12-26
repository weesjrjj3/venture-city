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
  Future<void> playSfx(String type) async {
    try {
      final ctx = web.AudioContext();
      final osc = ctx.createOscillator();
      final gain = ctx.createGain();
      final (freq, endFreq, dur) = switch (type) {
        'success' => (523.25, 783.99, 0.16),
        'coin' => (880.0, 1318.5, 0.12),
        'stamp' => (392.0, 659.25, 0.24),
        'wrong' => (260.0, 185.0, 0.18),
        _ => (520.0, 560.0, 0.06),
      };
      osc.type = type == 'wrong' ? 'triangle' : 'sine';
      final now = ctx.currentTime;
      osc.frequency.setValueAtTime(freq, now);
      osc.frequency.exponentialRampToValueAtTime(endFreq, now + dur);
      gain.gain.setValueAtTime(0.11, now);
      gain.gain.exponentialRampToValueAtTime(0.001, now + dur);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(now);
      osc.stop(now + dur);
    } catch (_) {
      // Ignore if browser blocks AudioContext before user gesture.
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
