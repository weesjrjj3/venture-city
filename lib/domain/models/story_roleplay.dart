class StoryOption {
  const StoryOption({
    required this.en,
    required this.ar,
    required this.ok,
    required this.whyAr,
  });

  final String en;
  final String ar;
  final bool ok;
  final String whyAr;

  factory StoryOption.fromJson(Map<String, dynamic> json) {
    return StoryOption(
      en: json['en'] as String,
      ar: json['ar'] as String,
      ok: json['ok'] as bool,
      whyAr: json['whyAr'] as String,
    );
  }
}

class StoryTurn {
  const StoryTurn({
    required this.npcEn,
    required this.npcAr,
    required this.options,
  });

  final String npcEn;
  final String npcAr;
  final List<StoryOption> options;

  factory StoryTurn.fromJson(Map<String, dynamic> json) {
    return StoryTurn(
      npcEn: json['npcEn'] as String,
      npcAr: json['npcAr'] as String,
      options: (json['options'] as List<dynamic>)
          .map((e) => StoryOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class StoryRoleplay {
  const StoryRoleplay({
    required this.unitId,
    required this.titleEn,
    required this.titleAr,
    required this.npcName,
    required this.npcIcon,
    required this.speakPrompt,
    required this.speakPromptAr,
    required this.turns,
  });

  final int unitId;
  final String titleEn;
  final String titleAr;
  final String npcName;
  final String npcIcon;
  final String speakPrompt;
  final String speakPromptAr;
  final List<StoryTurn> turns;

  factory StoryRoleplay.fromJson(Map<String, dynamic> json) {
    return StoryRoleplay(
      unitId: json['unitId'] as int,
      titleEn: json['titleEn'] as String,
      titleAr: json['titleAr'] as String,
      npcName: json['npcName'] as String,
      npcIcon: json['npcIcon'] as String,
      speakPrompt: json['speakPrompt'] as String,
      speakPromptAr: json['speakPromptAr'] as String,
      turns: (json['turns'] as List<dynamic>)
          .map((e) => StoryTurn.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
