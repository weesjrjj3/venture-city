class PlayerProfile {
  const PlayerProfile({
    this.firstName = '',
    this.lastName = '',
    this.countryEn = '',
    this.countryFlag = '🌍',
    this.phone = '',
    this.avatarColorValue = 0xFF0F766E,
    this.idNumber = '',
    this.xp = 0,
    this.coins = 20,
    this.streakDays = 1,
    this.lastActiveDateKey = '',
    this.dailyDateKey = '',
    this.dailyGrammarDone = 0,
    this.dailySentencesBuilt = 0,
    this.dailyMissionsDone = 0,
    this.dailyChestClaimed = false,
    this.showArabicHelp = true,
    this.soundEffectsEnabled = true,
    this.slowSpeech = false,
    this.reminderEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.selectedTheme = 'ocean',
    this.unlockedThemes = const ['ocean'],
    this.completedUnitIds = const [],
    this.masteredGrammarUnitIds = const [],
    this.masteredStoryUnitIds = const [],
    this.weakUnitIds = const [],
    this.bestArenaScore = 0,
    this.badges = const [],
    this.masteredWords = const [],
    this.quickReviewsDone = 0,
    this.selectedHobbyClass = '',
  });

  final String firstName;
  final String lastName;
  final String countryEn;
  final String countryFlag;
  final String phone;
  final int avatarColorValue;
  final String idNumber;
  final int xp;
  final int coins;
  final int streakDays;
  final String lastActiveDateKey;
  final String dailyDateKey;
  final int dailyGrammarDone;
  final int dailySentencesBuilt;
  final int dailyMissionsDone;
  final bool dailyChestClaimed;
  final bool showArabicHelp;
  final bool soundEffectsEnabled;
  final bool slowSpeech;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String selectedTheme;
  final List<String> unlockedThemes;
  final List<int> completedUnitIds;
  final List<int> masteredGrammarUnitIds;
  final List<int> masteredStoryUnitIds;
  final List<int> weakUnitIds;
  final int bestArenaScore;
  final List<String> badges;
  final List<String> masteredWords;
  final int quickReviewsDone;
  final String selectedHobbyClass;

  bool get hasIdCard => idNumber.isNotEmpty && firstName.isNotEmpty;
  String get fullName => '$firstName $lastName'.trim();
  String get displayName => firstName.isNotEmpty ? firstName : 'Traveler';
  int get level => (xp ~/ 150) + 1;
  double get levelProgress => (xp % 150) / 150.0;
  bool get allUnitsCompleted => completedUnitIds.length >= 10;
  int get totalStars =>
      completedUnitIds.length + masteredGrammarUnitIds.length + masteredStoryUnitIds.length;
  bool get allDailyQuestsDone =>
      dailyGrammarDone >= 1 && dailySentencesBuilt >= 2 && dailyMissionsDone >= 1;

  String get formattedReminderTime {
    final h12 = reminderHour % 12 == 0 ? 12 : reminderHour % 12;
    final mm = reminderMinute.toString().padLeft(2, '0');
    final amPm = reminderHour >= 12 ? 'PM' : 'AM';
    return '$h12:$mm $amPm';
  }

  PlayerProfile copyWith({
    String? firstName,
    String? lastName,
    String? countryEn,
    String? countryFlag,
    String? phone,
    int? avatarColorValue,
    String? idNumber,
    int? xp,
    int? coins,
    int? streakDays,
    String? lastActiveDateKey,
    String? dailyDateKey,
    int? dailyGrammarDone,
    int? dailySentencesBuilt,
    int? dailyMissionsDone,
    bool? dailyChestClaimed,
    bool? showArabicHelp,
    bool? soundEffectsEnabled,
    bool? slowSpeech,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    String? selectedTheme,
    List<String>? unlockedThemes,
    List<int>? completedUnitIds,
    List<int>? masteredGrammarUnitIds,
    List<int>? masteredStoryUnitIds,
    List<int>? weakUnitIds,
    int? bestArenaScore,
    List<String>? badges,
    List<String>? masteredWords,
    int? quickReviewsDone,
    String? selectedHobbyClass,
  }) {
    return PlayerProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      countryEn: countryEn ?? this.countryEn,
      countryFlag: countryFlag ?? this.countryFlag,
      phone: phone ?? this.phone,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      idNumber: idNumber ?? this.idNumber,
      xp: xp ?? this.xp,
      coins: coins ?? this.coins,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDateKey: lastActiveDateKey ?? this.lastActiveDateKey,
      dailyDateKey: dailyDateKey ?? this.dailyDateKey,
      dailyGrammarDone: dailyGrammarDone ?? this.dailyGrammarDone,
      dailySentencesBuilt: dailySentencesBuilt ?? this.dailySentencesBuilt,
      dailyMissionsDone: dailyMissionsDone ?? this.dailyMissionsDone,
      dailyChestClaimed: dailyChestClaimed ?? this.dailyChestClaimed,
      showArabicHelp: showArabicHelp ?? this.showArabicHelp,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      slowSpeech: slowSpeech ?? this.slowSpeech,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      selectedTheme: selectedTheme ?? this.selectedTheme,
      unlockedThemes: unlockedThemes ?? this.unlockedThemes,
      completedUnitIds: completedUnitIds ?? this.completedUnitIds,
      masteredGrammarUnitIds: masteredGrammarUnitIds ?? this.masteredGrammarUnitIds,
      masteredStoryUnitIds: masteredStoryUnitIds ?? this.masteredStoryUnitIds,
      weakUnitIds: weakUnitIds ?? this.weakUnitIds,
      bestArenaScore: bestArenaScore ?? this.bestArenaScore,
      badges: badges ?? this.badges,
      masteredWords: masteredWords ?? this.masteredWords,
      quickReviewsDone: quickReviewsDone ?? this.quickReviewsDone,
      selectedHobbyClass: selectedHobbyClass ?? this.selectedHobbyClass,
    );
  }

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'countryEn': countryEn,
        'countryFlag': countryFlag,
        'phone': phone,
        'avatarColorValue': avatarColorValue,
        'idNumber': idNumber,
        'xp': xp,
        'coins': coins,
        'streakDays': streakDays,
        'lastActiveDateKey': lastActiveDateKey,
        'dailyDateKey': dailyDateKey,
        'dailyGrammarDone': dailyGrammarDone,
        'dailySentencesBuilt': dailySentencesBuilt,
        'dailyMissionsDone': dailyMissionsDone,
        'dailyChestClaimed': dailyChestClaimed,
        'showArabicHelp': showArabicHelp,
        'soundEffectsEnabled': soundEffectsEnabled,
        'slowSpeech': slowSpeech,
        'reminderEnabled': reminderEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'selectedTheme': selectedTheme,
        'unlockedThemes': unlockedThemes,
        'completedUnitIds': completedUnitIds,
        'masteredGrammarUnitIds': masteredGrammarUnitIds,
        'masteredStoryUnitIds': masteredStoryUnitIds,
        'weakUnitIds': weakUnitIds,
        'bestArenaScore': bestArenaScore,
        'badges': badges,
        'masteredWords': masteredWords,
        'quickReviewsDone': quickReviewsDone,
        'selectedHobbyClass': selectedHobbyClass,
      };

  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    return PlayerProfile(
      firstName: (json['firstName'] as String?) ?? '',
      lastName: (json['lastName'] as String?) ?? '',
      countryEn: (json['countryEn'] as String?) ?? '',
      countryFlag: (json['countryFlag'] as String?) ?? '🌍',
      phone: (json['phone'] as String?) ?? '',
      avatarColorValue: (json['avatarColorValue'] as int?) ?? 0xFF0F766E,
      idNumber: (json['idNumber'] as String?) ?? '',
      xp: (json['xp'] as int?) ?? 0,
      coins: (json['coins'] as int?) ?? 20,
      streakDays: (json['streakDays'] as int?) ?? 1,
      lastActiveDateKey: (json['lastActiveDateKey'] as String?) ?? '',
      dailyDateKey: (json['dailyDateKey'] as String?) ?? '',
      dailyGrammarDone: (json['dailyGrammarDone'] as int?) ?? 0,
      dailySentencesBuilt: (json['dailySentencesBuilt'] as int?) ?? 0,
      dailyMissionsDone: (json['dailyMissionsDone'] as int?) ?? 0,
      dailyChestClaimed: (json['dailyChestClaimed'] as bool?) ?? false,
      showArabicHelp: (json['showArabicHelp'] as bool?) ?? true,
      soundEffectsEnabled: (json['soundEffectsEnabled'] as bool?) ?? true,
      slowSpeech: (json['slowSpeech'] as bool?) ?? false,
      reminderEnabled: (json['reminderEnabled'] as bool?) ?? false,
      reminderHour: (json['reminderHour'] as int?) ?? 20,
      reminderMinute: (json['reminderMinute'] as int?) ?? 0,
      selectedTheme: (json['selectedTheme'] as String?) ?? 'ocean',
      unlockedThemes: (json['unlockedThemes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const ['ocean'],
      completedUnitIds: (json['completedUnitIds'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
      masteredGrammarUnitIds: (json['masteredGrammarUnitIds'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
      masteredStoryUnitIds: (json['masteredStoryUnitIds'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
      weakUnitIds: (json['weakUnitIds'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
      bestArenaScore: (json['bestArenaScore'] as int?) ?? 0,
      badges: (json['badges'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      masteredWords: (json['masteredWords'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      quickReviewsDone: (json['quickReviewsDone'] as int?) ?? 0,
      selectedHobbyClass: (json['selectedHobbyClass'] as String?) ?? '',
    );
  }
}
