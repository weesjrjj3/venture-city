import 'speech_recognition_service.dart';

class _StubSpeechRecognitionService implements SpeechRecognitionService {
  @override
  bool get isSupported => false;

  @override
  void setCallbacks({
    void Function(String text)? onTranscript,
    void Function()? onDone,
  }) {}

  @override
  Future<bool> startListening() async => false;

  @override
  Future<void> stopListening() async {}
}

SpeechRecognitionService createSpeechRecognitionService() =>
    _StubSpeechRecognitionService();
