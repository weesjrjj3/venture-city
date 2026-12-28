import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venture_city/data/repositories/curriculum_repository.dart';
import 'package:venture_city/data/repositories/player_repository.dart';
import 'package:venture_city/data/services/notification_service.dart';
import 'package:venture_city/data/services/speech_recognition_service.dart';
import 'package:venture_city/data/services/speech_service.dart';
import 'package:venture_city/data/services/storage_service.dart';
import 'package:venture_city/main.dart';

class _FakeSpeechService implements SpeechService {
  int speakCalls = 0;
  final List<String> sfxPlayed = [];

  @override
  Future<void> speak(String text, {double rate = 0.92}) async {
    speakCalls++;
  }

  @override
  Future<void> playSfx(String type) async {
    sfxPlayed.add(type);
  }

  @override
  void stop() {}
}

class _FakeSpeechRecService implements SpeechRecognitionService {
  @override
  bool get isSupported => true;

  @override
  void setCallbacks({
    void Function(String text)? onTranscript,
    void Function()? onDone,
  }) {}

  @override
  Future<bool> startListening() async => true;

  @override
  Future<void> stopListening() async {}
}

class _FakeNotificationService implements NotificationService {
  int testCalls = 0;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<bool> scheduleDaily({required int hour, required int minute, required String title, required String body}) async => true;
  @override
  Future<bool> sendTest({required String title, required String body}) async {
    testCalls++;
    return true;
  }
  @override
  Future<void> cancelDaily() async {}
}

class _InMemoryStorage implements StorageService {
  final Map<String, String> _data = {};
  @override
  Future<String?> read(String key) async => _data[key];
  @override
  Future<void> write(String key, String value) async => _data[key] = value;
  @override
  Future<void> remove(String key) async => _data.remove(key);
}

Future<({CurriculumRepository curriculum, PlayerRepository player})> _setupRepos(
  WidgetTester tester,
) async {
  final curriculum = CurriculumRepository();
  final player = PlayerRepository(storage: _InMemoryStorage());
  await tester.runAsync(() async {
    await curriculum.loadCityUnits();
    await curriculum.loadAllVocab();
    await curriculum.loadGrammarGuide();
    await curriculum.loadGrammarMasterLessons();
    await curriculum.loadStories();
    await player.load();
  });
  return (curriculum: curriculum, player: player);
}

void main() {
  testWidgets('Unit Hub opens Story Roleplay and Speed Boss Arena',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repos = await _setupRepos(tester);
    await tester.pumpWidget(VentureCityApp(
      curriculumRepository: repos.curriculum,
      playerRepository: repos.player,
      speechService: _FakeSpeechService(),
      notificationService: _FakeNotificationService(),
      speechRecService: _FakeSpeechRecService(),
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('حلبة السرعة والقلوب'), findsOneWidget);

    await tester.tap(find.text('Citizen ID Office'));
    await tester.pumpAndSettle();
    expect(find.textContaining('قصة وحوار + مدرّب النطق'), findsOneWidget);

    await tester.tap(find.textContaining('قصة وحوار + مدرّب النطق'));
    await tester.pumpAndSettle();
    expect(find.text('Airport Welcome Desk'), findsOneWidget);
    expect(find.text('Hello! My name is Tariq.'), findsOneWidget);
  });

  testWidgets('Citizen Wallet shows 30 stars, Reminders, and Audio test',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final speech = _FakeSpeechService();
    final notify = _FakeNotificationService();
    final repos = await _setupRepos(tester);
    await tester.pumpWidget(VentureCityApp(
      curriculumRepository: repos.curriculum,
      playerRepository: repos.player,
      speechService: speech,
      notificationService: notify,
      speechRecService: _FakeSpeechRecService(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الهوية'));
    await tester.pumpAndSettle();

    expect(find.text('0/30'), findsOneWidget);
    await tester.tap(find.text('تجربة (3ث)'));
    await tester.pumpAndSettle();
    expect(notify.testCalls, 1);

    await tester.tap(find.text('جرّب الصوت والنطق الآن'));
    await tester.pumpAndSettle();
    expect(speech.speakCalls, 1);
  });

  test('PlayerRepository tracks 30 stars, Voice Star, Storyteller, and Arena Champion', () async {
    final repo = PlayerRepository(storage: _InMemoryStorage());
    await repo.load();

    await repo.completeGrammarLesson(1);
    await repo.completeUnit8(bonusCoins: 10);
    await repo.completeStoryRoleplay(unitId: 1, usedMic: true);
    await repo.recordArenaResult(score: 55);

    expect(repo.profile.totalStars, 3);
    expect(repo.profile.bestArenaScore, 55);
    expect(repo.profile.badges, containsAll([
      'Grammar Explorer',
      'Pro Worker',
      'Storyteller',
      'Voice Star',
      'Arena Champion',
    ]));
  });
}
