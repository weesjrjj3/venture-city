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
    this.showArabicHelp = true,
    this.soundEffectsEnabled = true,
    this.slowSpeech = false,
    this.selectedTheme = 'ocean',
    this.unlockedThemes = const ['ocean'],
    this.completedUnitIds = const [],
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
  final bool showArabicHelp;
  final bool soundEffectsEnabled;
  final bool slowSpeech;
  final String selectedTheme;
  final List<String> unlockedThemes;
  final List<int> completedUnitIds;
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
    bool? showArabicHelp,
    bool? soundEffectsEnabled,
    bool? slowSpeech,
    String? selectedTheme,
    List<String>? unlockedThemes,
    List<int>? completedUnitIds,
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
      showArabicHelp: showArabicHelp ?? this.showArabicHelp,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      slowSpeech: slowSpeech ?? this.slowSpeech,
      selectedTheme: selectedTheme ?? this.selectedTheme,
      unlockedThemes: unlockedThemes ?? this.unlockedThemes,
      completedUnitIds: completedUnitIds ?? this.completedUnitIds,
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
        'showArabicHelp': showArabicHelp,
        'soundEffectsEnabled': soundEffectsEnabled,
        'slowSpeech': slowSpeech,
        'selectedTheme': selectedTheme,
        'unlockedThemes': unlockedThemes,
        'completedUnitIds': completedUnitIds,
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
      showArabicHelp: (json['showArabicHelp'] as bool?) ?? true,
      soundEffectsEnabled: (json['soundEffectsEnabled'] as bool?) ?? true,
      slowSpeech: (json['slowSpeech'] as bool?) ?? false,
      selectedTheme: (json['selectedTheme'] as String?) ?? 'ocean',
      unlockedThemes: (json['unlockedThemes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const ['ocean'],
      completedUnitIds: (json['completedUnitIds'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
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
