import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venture_city/data/repositories/curriculum_repository.dart';
import 'package:venture_city/data/repositories/player_repository.dart';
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
    await player.load();
  });
  return (curriculum: curriculum, player: player);
}

void main() {
  testWidgets('All 10 units are playable and Unit 1 ID Office works',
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
    ));
    await tester.pumpAndSettle();

    expect(find.text('Venture City'), findsOneWidget);
    expect(find.text('10 Playable'), findsOneWidget);
    expect(find.text('Quick Mix Daily Review'), findsOneWidget);
    expect(find.text('Citizen ID Office'), findsOneWidget);

    await tester.tap(find.text('Citizen ID Office'));
    await tester.pumpAndSettle();
    expect(find.text('Officer Maya'), findsOneWidget);

    await tester.tap(find.text("Hi! I'm great, thank you."));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('Study Hub switches between flashcards and 10-unit grammar guide',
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
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدراسة'));
    await tester.pumpAndSettle();
    expect(find.text('Study Hub'), findsOneWidget);

    await tester.tap(find.text('القواعد (10)'));
    await tester.pumpAndSettle();
    expect(find.text('Verb Be (Present)'), findsOneWidget);
  });

  testWidgets('Arabic helper toggle switches chip label cleanly',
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
    ));
    await tester.pumpAndSettle();

    expect(find.text('ع ✓'), findsOneWidget);
    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    expect(find.text('EN'), findsOneWidget);
  });

  test('PlayerRepository tracks theme purchases and badges accurately', () async {
    final repo = PlayerRepository(storage: _InMemoryStorage());
    await repo.load();

    // Not enough coins for Sunset Harbor (120) initially
    expect(await repo.buyOrSelectTheme('sunset', 120), isFalse);

    // Complete Unit 1 & Unit 8 -> grants coins, XP, badges
    await repo.completeUnit1(
      firstName: 'Tariq',
      lastName: 'Ali',
      countryEn: 'Saudi Arabia',
      countryFlag: '🇸🇦',
      phone: '555-0101',
      avatarColorValue: 0xFF0F766E,
    );
    await repo.completeUnit8(bonusCoins: 10);

    expect(repo.profile.hasIdCard, isTrue);
    expect(repo.profile.badges, containsAll(['City Citizen', 'Pro Worker']));
    expect(repo.profile.coins, greaterThanOrEqualTo(120));
    expect(await repo.buyOrSelectTheme('sunset', 120), isTrue);
    expect(repo.profile.selectedTheme, 'sunset');
  });

  testWidgets('Citizen Wallet shows Audio & Voice settings and test button works',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final speech = _FakeSpeechService();
    final repos = await _setupRepos(tester);
    await tester.pumpWidget(VentureCityApp(
      curriculumRepository: repos.curriculum,
      playerRepository: repos.player,
      speechService: speech,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الهوية'));
    await tester.pumpAndSettle();

    expect(find.text('جرّب الصوت والنطق الآن'), findsOneWidget);
    await tester.tap(find.text('جرّب الصوت والنطق الآن'));
    await tester.pumpAndSettle();

    expect(speech.speakCalls, 1);
    expect(speech.sfxPlayed, contains('success'));
  });
}
