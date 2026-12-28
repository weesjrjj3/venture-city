import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../domain/models/player_profile.dart';
import '../services/storage_service.dart';

class PlayerRepository extends ChangeNotifier {
  PlayerRepository({StorageService? storage})
      : _storage = storage ?? StorageService();

  static const _storageKey = 'venture_city_player_v3';
  final StorageService _storage;

  PlayerProfile _profile = const PlayerProfile();
  PlayerProfile get profile => _profile;

  bool _loaded = false;
  bool get isLoaded => _loaded;

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> load() async {
    final raw = await _storage.read(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _profile = PlayerProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _profile = const PlayerProfile();
      }
    }
    _syncDailyAndStreak();
    _loaded = true;
    notifyListeners();
  }

  void _syncDailyAndStreak() {
    final today = _todayKey();
    if (_profile.dailyDateKey != today) {
      var streak = _profile.streakDays;
      if (_profile.lastActiveDateKey.isNotEmpty) {
        final prev = DateTime.tryParse(_profile.lastActiveDateKey);
        final now = DateTime.parse(today);
        if (prev != null) {
          final diff = now.difference(prev).inDays;
          if (diff == 1) {
            streak = streak + 1;
          } else if (diff > 1) {
            streak = 1;
          }
        }
      }
      _profile = _profile.copyWith(
        dailyDateKey: today,
        dailyGrammarDone: 0,
        dailySentencesBuilt: 0,
        dailyMissionsDone: 0,
        dailyChestClaimed: false,
        streakDays: streak,
      );
    }
  }

  void _touchActivity() {
    _syncDailyAndStreak();
    _profile = _profile.copyWith(lastActiveDateKey: _todayKey());
  }

  Future<void> _save() async {
    await _storage.write(_storageKey, jsonEncode(_profile.toJson()));
    notifyListeners();
  }

  Future<void> toggleArabicHelp() async {
    _profile = _profile.copyWith(showArabicHelp: !_profile.showArabicHelp);
    await _save();
  }

  Future<void> toggleSoundEffects() async {
    _profile = _profile.copyWith(
      soundEffectsEnabled: !_profile.soundEffectsEnabled,
    );
    await _save();
  }

  Future<void> toggleSlowSpeech() async {
    _profile = _profile.copyWith(slowSpeech: !_profile.slowSpeech);
    await _save();
  }

  Future<void> updateReminderSettings({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    _profile = _profile.copyWith(
      reminderEnabled: enabled,
      reminderHour: hour,
      reminderMinute: minute,
    );
    await _save();
  }

  Future<void> toggleMasteredWord(String word) async {
    final list = [..._profile.masteredWords];
    if (list.contains(word)) {
      list.remove(word);
    } else {
      list.add(word);
    }
    _profile = _profile.copyWith(masteredWords: list);
    await _save();
  }

  Future<void> markWeakUnit(int unitId) async {
    if (_profile.weakUnitIds.contains(unitId)) return;
    _profile = _profile.copyWith(weakUnitIds: [..._profile.weakUnitIds, unitId]);
    await _save();
  }

  Future<void> recordSentenceBuilt() async {
    _touchActivity();
    _profile = _profile.copyWith(
      dailySentencesBuilt: _profile.dailySentencesBuilt + 1,
      xp: _profile.xp + 15,
      coins: _profile.coins + 5,
    );
    await _save();
  }

  Future<void> completeGrammarLesson(int unitId) async {
    _touchActivity();
    final already = _profile.masteredGrammarUnitIds.contains(unitId);
    final updatedGrammar = already
        ? _profile.masteredGrammarUnitIds
        : [..._profile.masteredGrammarUnitIds, unitId];
    final cleanedWeak = _profile.weakUnitIds.where((id) => id != unitId).toList();
    var updatedBadges = _addBadge(_profile.badges, 'Grammar Explorer');
    if (updatedGrammar.length >= 10) {
      updatedBadges = _addBadge(updatedBadges, 'Grammar Master');
    }

    _profile = _profile.copyWith(
      masteredGrammarUnitIds: updatedGrammar,
      weakUnitIds: cleanedWeak,
      dailyGrammarDone: _profile.dailyGrammarDone + 1,
      xp: _profile.xp + (already ? 35 : 90),
      coins: _profile.coins + (already ? 15 : 40),
      badges: updatedBadges,
    );
    await _save();
  }

  Future<bool> claimDailyChest() async {
    if (!_profile.allDailyQuestsDone || _profile.dailyChestClaimed) return false;
    _touchActivity();
    _profile = _profile.copyWith(
      dailyChestClaimed: true,
      xp: _profile.xp + 100,
      coins: _profile.coins + 80,
      badges: _addBadge(_profile.badges, 'Streak Hero'),
    );
    await _save();
    return true;
  }

  Future<bool> buyOrSelectTheme(String themeId, int cost) async {
    if (_profile.unlockedThemes.contains(themeId)) {
      _profile = _profile.copyWith(selectedTheme: themeId);
      await _save();
      return true;
    }
    if (_profile.coins < cost) return false;
    _profile = _profile.copyWith(
      coins: _profile.coins - cost,
      unlockedThemes: [..._profile.unlockedThemes, themeId],
      selectedTheme: themeId,
    );
    await _save();
    return true;
  }

  Future<void> completeUnit1({
    required String firstName,
    required String lastName,
    required String countryEn,
    required String countryFlag,
    required String phone,
    required int avatarColorValue,
    int xpReward = 150,
    int coinReward = 60,
  }) async {
    _touchActivity();
    final alreadyDone = _profile.completedUnitIds.contains(1);
    final updatedUnits = alreadyDone
        ? _profile.completedUnitIds
        : [..._profile.completedUnitIds, 1];
    final updatedBadges = _addBadge(_profile.badges, 'City Citizen');
    final finalBadges = updatedUnits.length >= 10
        ? _addBadge(updatedBadges, 'City Champion')
        : updatedBadges;

    final idNumber = _profile.idNumber.isNotEmpty
        ? _profile.idNumber
        : 'VC-${(1001 + _profile.xp).toString().padLeft(4, '0')}';

    _profile = _profile.copyWith(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      countryEn: countryEn,
      countryFlag: countryFlag,
      phone: phone.trim(),
      avatarColorValue: avatarColorValue,
      idNumber: idNumber,
      dailyMissionsDone: _profile.dailyMissionsDone + 1,
      xp: _profile.xp + (alreadyDone ? 40 : xpReward),
      coins: _profile.coins + (alreadyDone ? 15 : coinReward),
      completedUnitIds: updatedUnits,
      badges: finalBadges,
    );
    await _save();
  }

  Future<void> completeUnitGeneric({
    required int unitId,
    required int xpReward,
    required int coinReward,
    required String badgeName,
    int bonusCoins = 0,
    String? selectedHobbyClass,
  }) async {
    _touchActivity();
    final alreadyDone = _profile.completedUnitIds.contains(unitId);
    final updatedUnits = alreadyDone
        ? _profile.completedUnitIds
        : [..._profile.completedUnitIds, unitId];
    var updatedBadges = _addBadge(_profile.badges, badgeName);
    if (updatedUnits.length >= 10) {
      updatedBadges = _addBadge(updatedBadges, 'City Champion');
    }

    _profile = _profile.copyWith(
      dailyMissionsDone: _profile.dailyMissionsDone + 1,
      xp: _profile.xp + (alreadyDone ? 50 : xpReward),
      coins: _profile.coins + (alreadyDone ? 20 : coinReward) + bonusCoins,
      completedUnitIds: updatedUnits,
      badges: updatedBadges,
      selectedHobbyClass: selectedHobbyClass ?? _profile.selectedHobbyClass,
    );
    await _save();
  }

  Future<void> completeUnit8({
    required int bonusCoins,
    int xpReward = 200,
    int coinReward = 90,
  }) {
    return completeUnitGeneric(
      unitId: 8,
      xpReward: xpReward,
      coinReward: coinReward,
      badgeName: 'Pro Worker',
      bonusCoins: bonusCoins,
    );
  }

  Future<void> completeQuickReview({required int correctCount}) async {
    _touchActivity();
    final xp = 25 + (correctCount * 15);
    final coins = 10 + (correctCount * 8);
    final reviews = _profile.quickReviewsDone + 1;
    _profile = _profile.copyWith(
      dailyMissionsDone: _profile.dailyMissionsDone + 1,
      xp: _profile.xp + xp,
      coins: _profile.coins + coins,
      quickReviewsDone: reviews,
      badges: _addBadge(_profile.badges, 'Daily Learner'),
    );
    await _save();
  }

  Future<void> completeStoryRoleplay({
    required int unitId,
    required bool usedMic,
  }) async {
    _touchActivity();
    final already = _profile.masteredStoryUnitIds.contains(unitId);
    final updatedStories = already
        ? _profile.masteredStoryUnitIds
        : [..._profile.masteredStoryUnitIds, unitId];
    var badges = _addBadge(_profile.badges, 'Storyteller');
    if (usedMic) {
      badges = _addBadge(badges, 'Voice Star');
    }
    _profile = _profile.copyWith(
      masteredStoryUnitIds: updatedStories,
      dailyMissionsDone: _profile.dailyMissionsDone + 1,
      xp: _profile.xp + (already ? 40 : 110) + (usedMic ? 30 : 0),
      coins: _profile.coins + (already ? 15 : 50) + (usedMic ? 20 : 0),
      badges: badges,
    );
    await _save();
  }

  Future<void> recordArenaResult({required int score}) async {
    _touchActivity();
    final best = score > _profile.bestArenaScore ? score : _profile.bestArenaScore;
    var badges = _profile.badges;
    if (score >= 40) {
      badges = _addBadge(badges, 'Arena Champion');
    }
    _profile = _profile.copyWith(
      bestArenaScore: best,
      xp: _profile.xp + score,
      coins: _profile.coins + (score ~/ 2),
      dailyMissionsDone: _profile.dailyMissionsDone + 1,
      badges: badges,
    );
    await _save();
  }

  List<String> _addBadge(List<String> current, String badge) {
    if (current.contains(badge)) return current;
    return [...current, badge];
  }

  Future<void> resetAll() async {
    _profile = const PlayerProfile();
    await _storage.remove(_storageKey);
    notifyListeners();
  }
}
