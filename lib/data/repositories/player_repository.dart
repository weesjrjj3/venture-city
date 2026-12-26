import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../domain/models/player_profile.dart';
import '../services/storage_service.dart';

class PlayerRepository extends ChangeNotifier {
  PlayerRepository({StorageService? storage})
      : _storage = storage ?? StorageService();

  static const _storageKey = 'venture_city_player_v2';
  final StorageService _storage;

  PlayerProfile _profile = const PlayerProfile();
  PlayerProfile get profile => _profile;

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    final raw = await _storage.read(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _profile = PlayerProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _profile = const PlayerProfile();
      }
    }
    _loaded = true;
    notifyListeners();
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
    final alreadyDone = _profile.completedUnitIds.contains(unitId);
    final updatedUnits = alreadyDone
        ? _profile.completedUnitIds
        : [..._profile.completedUnitIds, unitId];
    var updatedBadges = _addBadge(_profile.badges, badgeName);
    if (updatedUnits.length >= 5) {
      updatedBadges = _addBadge(updatedBadges, 'Halfway Hero');
    }
    if (updatedUnits.length >= 10) {
      updatedBadges = _addBadge(updatedBadges, 'City Champion');
    }

    _profile = _profile.copyWith(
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
    final xp = 25 + (correctCount * 15);
    final coins = 10 + (correctCount * 8);
    var badges = _profile.badges;
    final reviews = _profile.quickReviewsDone + 1;
    if (reviews >= 1) {
      badges = _addBadge(badges, 'Daily Learner');
    }
    _profile = _profile.copyWith(
      xp: _profile.xp + xp,
      coins: _profile.coins + coins,
      quickReviewsDone: reviews,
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
