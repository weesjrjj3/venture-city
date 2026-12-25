class DialogueOption {
  const DialogueOption({
    required this.textEn,
    required this.textAr,
    required this.isCorrect,
    required this.reactionEn,
    required this.reactionAr,
  });

  final String textEn;
  final String textAr;
  final bool isCorrect;
  final String reactionEn;
  final String reactionAr;

  factory DialogueOption.fromJson(Map<String, dynamic> json) {
    return DialogueOption(
      textEn: json['textEn'] as String,
      textAr: json['textAr'] as String,
      isCorrect: json['isCorrect'] as bool,
      reactionEn: json['reactionEn'] as String,
      reactionAr: json['reactionAr'] as String,
    );
  }
}

class DialogueStep {
  const DialogueStep({
    required this.id,
    required this.type,
    required this.promptEn,
    required this.promptAr,
    this.audioText,
    required this.options,
  });

  final String id;
  final String type;
  final String promptEn;
  final String promptAr;
  final String? audioText;
  final List<DialogueOption> options;

  bool get isListening => type == 'listening';

  factory DialogueStep.fromJson(Map<String, dynamic> json) {
    return DialogueStep(
      id: json['id'] as String,
      type: json['type'] as String,
      promptEn: json['promptEn'] as String,
      promptAr: json['promptAr'] as String,
      audioText: json['audioText'] as String?,
      options: (json['options'] as List<dynamic>)
          .map((e) => DialogueOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CountryChoice {
  const CountryChoice({
    required this.nameEn,
    required this.nameAr,
    required this.flag,
  });

  final String nameEn;
  final String nameAr;
  final String flag;

  factory CountryChoice.fromJson(Map<String, dynamic> json) {
    return CountryChoice(
      nameEn: json['nameEn'] as String,
      nameAr: json['nameAr'] as String,
      flag: json['flag'] as String,
    );
  }
}

class VocabCard {
  const VocabCard({
    required this.en,
    required this.ar,
    required this.example,
    required this.exampleAr,
    this.unitTag = '',
  });

  final String en;
  final String ar;
  final String example;
  final String exampleAr;
  final String unitTag;

  factory VocabCard.fromJson(Map<String, dynamic> json, {String unitTag = ''}) {
    return VocabCard(
      en: json['en'] as String,
      ar: json['ar'] as String,
      example: json['example'] as String,
      exampleAr: json['exampleAr'] as String,
      unitTag: unitTag,
    );
  }
}

class IdOfficeMission {
  const IdOfficeMission({
    required this.unitId,
    required this.titleEn,
    required this.titleAr,
    required this.npcName,
    required this.npcRole,
    required this.steps,
    required this.countries,
    required this.vocab,
  });

  final int unitId;
  final String titleEn;
  final String titleAr;
  final String npcName;
  final String npcRole;
  final List<DialogueStep> steps;
  final List<CountryChoice> countries;
  final List<VocabCard> vocab;

  factory IdOfficeMission.fromJson(Map<String, dynamic> json) {
    return IdOfficeMission(
      unitId: json['unitId'] as int,
      titleEn: json['titleEn'] as String,
      titleAr: json['titleAr'] as String,
      npcName: json['npcName'] as String,
      npcRole: json['npcRole'] as String,
      steps: (json['steps'] as List<dynamic>)
          .map((e) => DialogueStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      countries: (json['countries'] as List<dynamic>)
          .map((e) => CountryChoice.fromJson(e as Map<String, dynamic>))
          .toList(),
      vocab: (json['vocab'] as List<dynamic>)
          .map((e) => VocabCard.fromJson(e as Map<String, dynamic>, unitTag: 'Unit 1'))
          .toList(),
    );
  }
}
