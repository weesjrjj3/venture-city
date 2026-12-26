import AVFoundation
import AudioToolbox
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let audioEngine = NativeAudioEngine()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "com.venturecity/audio",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      switch call.method {
      case "speak":
        let args = call.arguments as? [String: Any]
        let text = args?["text"] as? String ?? ""
        let rate = args?["rate"] as? Double ?? 0.92
        let lang = args?["lang"] as? String ?? "en-US"
        self.audioEngine.speak(text: text, rate: rate, lang: lang)
        result(true)
      case "stop":
        self.audioEngine.stop()
        result(true)
      case "playSfx":
        let args = call.arguments as? [String: Any]
        let type = args?["type"] as? String ?? "tap"
        self.audioEngine.playSfx(type: type)
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

private final class NativeAudioEngine: NSObject, AVSpeechSynthesizerDelegate {
  private let synthesizer = AVSpeechSynthesizer()
  private var sessionConfigured = false

  override init() {
    super.init()
    synthesizer.delegate = self
  }

  private func configureSession() {
    guard !sessionConfigured else { return }
    let session = AVAudioSession.sharedInstance()
    do {
      // .playback plays clear English voice even when the iPhone mute switch is on.
      try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers, .mixWithOthers])
      try session.setActive(true)
      sessionConfigured = true
    } catch {
      // Keep running gracefully if audio session activation fails in simulator/restricted states.
    }
  }

  func speak(text: String, rate: Double, lang: String) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return }

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.configureSession()
      if self.synthesizer.isSpeaking {
        self.synthesizer.stopSpeaking(at: .immediate)
      }
      let utterance = AVSpeechUtterance(string: trimmed)
      utterance.voice = self.preferredVoice(for: lang)
      // Map Dart rate (0.65..1.05) cleanly to Apple's AVSpeechUtterance scale (~0.36..0.52).
      let mappedRate = Float(max(0.32, min(0.54, rate * 0.50)))
      utterance.rate = mappedRate
      utterance.pitchMultiplier = 1.03
      utterance.volume = 1.0
      self.synthesizer.speak(utterance)
    }
  }

  private func preferredVoice(for lang: String) -> AVSpeechSynthesisVoice? {
    let voices = AVSpeechSynthesisVoice.speechVoices().filter {
      $0.language.lowercased() == lang.lowercased()
    }
    if let enhanced = voices.first(where: { $0.quality == .enhanced }) {
      return enhanced
    }
    return AVSpeechSynthesisVoice(language: lang)
  }

  func stop() {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      if self.synthesizer.isSpeaking {
        self.synthesizer.stopSpeaking(at: .immediate)
      }
    }
  }

  func playSfx(type: String) {
    DispatchQueue.main.async { [weak self] in
      self?.configureSession()
      let soundId: SystemSoundID
      switch type {
      case "success":
        soundId = 1057 // crisp positive chime
      case "coin":
        soundId = 1054 // bright ping
      case "stamp":
        soundId = 1025 // celebratory fanfare tone
      case "wrong":
        soundId = 1053 // gentle low boop
      default:
        soundId = 1104 // subtle key tap
      }
      AudioServicesPlaySystemSound(soundId)
    }
  }
}
