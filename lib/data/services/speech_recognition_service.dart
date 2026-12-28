import 'speech_recognition_service_stub.dart'
    if (dart.library.js_interop) 'speech_recognition_service_web.dart'
    if (dart.library.io) 'speech_recognition_service_io.dart';

abstract class SpeechRecognitionService {
  bool get isSupported;
  void setCallbacks({
    void Function(String text)? onTranscript,
    void Function()? onDone,
  });
  Future<bool> startListening();
  Future<void> stopListening();

  factory SpeechRecognitionService() => createSpeechRecognitionService();
}
