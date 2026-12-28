import AVFoundation
import AudioToolbox
import Flutter
import Speech
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let audioEngine = NativeAudioEngine()
  private let reminderEngine = NativeReminderEngine()
  private var speechRecEngine: NativeSpeechRecognizerEngine?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = reminderEngine
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()

    // 1. Native Voice & Sound Effects channel
    let audioChannel = FlutterMethodChannel(
      name: "com.venturecity/audio",
      binaryMessenger: messenger
    )
    audioChannel.setMethodCallHandler { [weak self] call, result in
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

    // 2. Native Local Daily Reminders channel
    let notifyChannel = FlutterMethodChannel(
      name: "com.venturecity/notifications",
      binaryMessenger: messenger
    )
    notifyChannel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(false)
        return
      }
      switch call.method {
      case "requestPermission":
        self.reminderEngine.requestPermission { granted in
          result(granted)
        }
      case "scheduleDaily":
        let args = call.arguments as? [String: Any]
        let hour = args?["hour"] as? Int ?? 20
        let minute = args?["minute"] as? Int ?? 0
        let title = args?["title"] as? String ?? "Venture City"
        let body = args?["body"] as? String ?? "3 minutes keeps your English streak alive!"
        self.reminderEngine.scheduleDaily(hour: hour, minute: minute, title: title, body: body) { ok in
          result(ok)
        }
      case "sendTest":
        let args = call.arguments as? [String: Any]
        let title = args?["title"] as? String ?? "Venture City"
        let body = args?["body"] as? String ?? "Your daily English reminder is working!"
        self.reminderEngine.sendTest(title: title, body: body) { ok in
          result(ok)
        }
      case "cancel":
        self.reminderEngine.cancelDaily()
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    // 3. Native Microphone Speech Recognition channel (Speaking Coach!)
    let recChannel = FlutterMethodChannel(
      name: "com.venturecity/speech_rec",
      binaryMessenger: messenger
    )
    let recEngine = NativeSpeechRecognizerEngine(channel: recChannel)
    self.speechRecEngine = recEngine
    recChannel.setMethodCallHandler { [weak self, weak recEngine] call, result in
      guard let recEngine = recEngine else {
        result(false)
        return
      }
      switch call.method {
      case "requestPermission":
        recEngine.requestPermissions { granted in
          result(granted)
        }
      case "startListening":
        self?.audioEngine.stop()
        recEngine.startListening { started in
          result(started)
        }
      case "stopListening":
        recEngine.stopListening()
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

private final class NativeAudioEngine: NSObject, AVSpeechSynthesizerDelegate {
  private let synthesizer = AVSpeechSynthesizer()

  override init() {
    super.init()
    synthesizer.delegate = self
  }

  private func configurePlaybackSession() {
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers, .mixWithOthers])
      try session.setActive(true)
    } catch {
      // Ignore gracefully if restricted.
    }
  }

  func speak(text: String, rate: Double, lang: String) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return }

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.configurePlaybackSession()
      if self.synthesizer.isSpeaking {
        self.synthesizer.stopSpeaking(at: .immediate)
      }
      let utterance = AVSpeechUtterance(string: trimmed)
      utterance.voice = self.preferredVoice(for: lang)
      utterance.rate = Float(max(0.32, min(0.54, rate * 0.50)))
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
      self?.configurePlaybackSession()
      let soundId: SystemSoundID
      switch type {
      case "success":
        soundId = 1057
      case "coin":
        soundId = 1054
      case "stamp":
        soundId = 1025
      case "chest":
        soundId = 1022
      case "wrong":
        soundId = 1053
      default:
        soundId = 1104
      }
      AudioServicesPlaySystemSound(soundId)
    }
  }
}

private final class NativeSpeechRecognizerEngine {
  private weak var channel: FlutterMethodChannel?
  private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
  private let avEngine = AVAudioEngine()
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var task: SFSpeechRecognitionTask?
  private var isListening = false

  init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  func requestPermissions(completion: @escaping (Bool) -> Void) {
    SFSpeechRecognizer.requestAuthorization { authStatus in
      guard authStatus == .authorized else {
        DispatchQueue.main.async { completion(false) }
        return
      }
      AVAudioSession.sharedInstance().requestRecordPermission { micGranted in
        DispatchQueue.main.async {
          completion(micGranted)
        }
      }
    }
  }

  func startListening(completion: @escaping (Bool) -> Void) {
    requestPermissions { [weak self] granted in
      guard let self = self, granted, let recognizer = self.recognizer, recognizer.isAvailable else {
        completion(false)
        return
      }
      self.stopListening()
      do {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        self.request = req

        let inputNode = self.avEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
          req.append(buffer)
        }

        self.avEngine.prepare()
        try self.avEngine.start()
        self.isListening = true

        self.task = recognizer.recognitionTask(with: req) { [weak self] result, error in
          guard let self = self else { return }
          if let result = result {
            let text = result.bestTranscription.formattedString
            DispatchQueue.main.async {
              self.channel?.invokeMethod("onTranscript", arguments: text)
            }
            if result.isFinal {
              self.stopListening()
            }
          } else if error != nil {
            self.stopListening()
          }
        }
        completion(true)
      } catch {
        self.stopListening()
        completion(false)
      }
    }
  }

  func stopListening() {
    if avEngine.isRunning {
      avEngine.stop()
    }
    avEngine.inputNode.removeTap(onBus: 0)
    request?.endAudio()
    request = nil
    task?.cancel()
    task = nil
    if isListening {
      isListening = false
      DispatchQueue.main.async { [weak self] in
        self?.channel?.invokeMethod("onDone", arguments: nil)
      }
    }
  }
}

private final class NativeReminderEngine: NSObject, UNUserNotificationCenterDelegate {
  private let dailyId = "venture_city_daily_reminder"
  private let testId = "venture_city_test_reminder"

  func requestPermission(completion: @escaping (Bool) -> Void) {
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
      DispatchQueue.main.async {
        completion(granted)
      }
    }
  }

  func scheduleDaily(hour: Int, minute: Int, title: String, body: String, completion: @escaping (Bool) -> Void) {
    let center = UNUserNotificationCenter.current()
    center.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, _ in
      guard let self = self, granted else {
        DispatchQueue.main.async { completion(false) }
        return
      }
      center.removePendingNotificationRequests(withIdentifiers: [self.dailyId])
      let content = UNMutableNotificationContent()
      content.title = title
      content.body = body
      content.sound = .default

      var comps = DateComponents()
      comps.hour = max(0, min(23, hour))
      comps.minute = max(0, min(59, minute))
      let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
      let req = UNNotificationRequest(identifier: self.dailyId, content: content, trigger: trigger)
      center.add(req) { error in
        DispatchQueue.main.async { completion(error == nil) }
      }
    }
  }

  func sendTest(title: String, body: String, completion: @escaping (Bool) -> Void) {
    let center = UNUserNotificationCenter.current()
    center.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, _ in
      guard let self = self, granted else {
        DispatchQueue.main.async { completion(false) }
        return
      }
      let content = UNMutableNotificationContent()
      content.title = title
      content.body = body
      content.sound = .default

      let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
      let req = UNNotificationRequest(identifier: self.testId, content: content, trigger: trigger)
      center.add(req) { error in
        DispatchQueue.main.async { completion(error == nil) }
      }
    }
  }

  func cancelDaily() {
    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [dailyId])
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .sound, .list])
    } else {
      completionHandler([.alert, .sound])
    }
  }
}
