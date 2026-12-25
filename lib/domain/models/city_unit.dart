class SamplePhrase {
  const SamplePhrase({required this.en, required this.ar});

  final String en;
  final String ar;

  factory SamplePhrase.fromJson(Map<String, dynamic> json) {
    return SamplePhrase(
      en: json['en'] as String,
      ar: json['ar'] as String,
    );
  }
}

class CityUnit {
  const CityUnit({
    required this.id,
    required this.code,
    required this.titleEn,
    required this.titleAr,
    required this.locationEn,
    required this.locationAr,
    required this.missionEn,
    required this.missionAr,
    required this.grammarEn,
    required this.grammarAr,
    required this.iconKey,
    required this.colorValue,
    required this.xpReward,
    required this.coinReward,
    required this.isPlayable,
    required this.duration,
    required this.samplePhrases,
  });

  final int id;
  final String code;
  final String titleEn;
  final String titleAr;
  final String locationEn;
  final String locationAr;
  final String missionEn;
  final String missionAr;
  final String grammarEn;
  final String grammarAr;
  final String iconKey;
  final int colorValue;
  final int xpReward;
  final int coinReward;
  final bool isPlayable;
  final String duration;
  final List<SamplePhrase> samplePhrases;

  factory CityUnit.fromJson(Map<String, dynamic> json) {
    final hex = json['colorHex'] as String;
    return CityUnit(
      id: json['id'] as int,
      code: json['code'] as String,
      titleEn: json['titleEn'] as String,
      titleAr: json['titleAr'] as String,
      locationEn: json['locationEn'] as String,
      locationAr: json['locationAr'] as String,
      missionEn: json['missionEn'] as String,
      missionAr: json['missionAr'] as String,
      grammarEn: json['grammarEn'] as String,
      grammarAr: json['grammarAr'] as String,
      iconKey: json['icon'] as String,
      colorValue: int.parse(hex),
      xpReward: json['xpReward'] as int,
      coinReward: json['coinReward'] as int,
      isPlayable: json['status'] == 'playable',
      duration: json['duration'] as String,
      samplePhrases: (json['samplePhrases'] as List<dynamic>)
          .map((e) => SamplePhrase.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
