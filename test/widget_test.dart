import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venture_city/data/repositories/curriculum_repository.dart';
import 'package:venture_city/data/repositories/player_repository.dart';
import 'package:venture_city/data/services/notification_service.dart';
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

class _FakeNotificationService implements NotificationService {
  int testCalls = 0;
  bool scheduled = false;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> scheduleDaily({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    scheduled = true;
    return true;
  }

  @override
  Future<bool> sendTest({required String title, required String body}) async {
    testCalls++;
    return true;
  }

  @override
  Future<void> cancelDaily() async {
    scheduled = false;
  }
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
    await player.load();
  });
  return (curriculum: curriculum, player: player);
}

void main() {
  testWidgets('Unit Hub opens Grammar Lab and Unit 1 simulation',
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
    ));
    await tester.pumpAndSettle();

    expect(find.text('10 Playable'), findsOneWidget);
    expect(find.text('مهام اليوم وصندوق الكنز'), findsOneWidget);

    // Tap Unit 1 card -> opens Unit Mission Hub sheet
    await tester.tap(find.text('Citizen ID Office'));
    await tester.pumpAndSettle();
    expect(find.textContaining('مختبر القواعد'), findsOneWidget);

    // Enter Grammar Lab for Unit 1
    await tester.tap(find.textContaining('مختبر القواعد'));
    await tester.pumpAndSettle();
    expect(find.text('Grammar Lab • Unit 1'), findsOneWidget);
    expect(find.textContaining('فخ شائع'), findsOneWidget);

    // Move to Word-Tile Sentence Builder stage
    await tester.tap(find.text('فهمت! انتقل لتركيب الجمل ←'));
    await tester.pumpAndSettle();
    expect(find.text('تحقق من الجملة'), findsNWidgets(2));
  });

  testWidgets('Citizen Wallet shows Reminders and Audio controls',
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
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الهوية'));
    await tester.pumpAndSettle();

    expect(find.text('نظام التذكير اليومي (iOS Reminders)'), findsOneWidget);
    await tester.tap(find.text('تجربة (3ث)'));
    await tester.pumpAndSettle();
    expect(notify.testCalls, 1);

    await tester.tap(find.text('جرّب الصوت والنطق الآن'));
    await tester.pumpAndSettle();
    expect(speech.speakCalls, 1);
    expect(speech.sfxPlayed, contains('success'));
  });

  test('PlayerRepository tracks Grammar Stars, Daily Quests, Chest & SRS weak spots', () async {
    final repo = PlayerRepository(storage: _InMemoryStorage());
    await repo.load();

    await repo.markWeakUnit(4);
    expect(repo.profile.weakUnitIds, contains(4));

    // Finish grammar lab for unit 4 + 2 sentences + 1 mission -> unlocks Daily Chest!
    await repo.recordSentenceBuilt();
    await repo.recordSentenceBuilt();
    await repo.completeGrammarLesson(4);
    await repo.completeUnit8(bonusCoins: 10);

    expect(repo.profile.weakUnitIds, isNot(contains(4)));
    expect(repo.profile.masteredGrammarUnitIds, contains(4));
    expect(repo.profile.totalStars, 2);
    expect(repo.profile.allDailyQuestsDone, isTrue);

    expect(await repo.claimDailyChest(), isTrue);
    expect(repo.profile.badges, containsAll(['Grammar Explorer', 'Pro Worker', 'Streak Hero']));
    // Cannot claim twice
    expect(await repo.claimDailyChest(), isFalse);
  });
}
