import AVFoundation
import AudioToolbox
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let audioEngine = NativeAudioEngine()
  private let reminderEngine = NativeReminderEngine()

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
      try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers, .mixWithOthers])
      try session.setActive(true)
      sessionConfigured = true
    } catch {
      // Ignore gracefully if restricted.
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
      self?.configureSession()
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

  // Show notification banner even while the app is open!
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
