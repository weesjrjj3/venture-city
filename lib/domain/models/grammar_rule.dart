class GrammarRule {
  const GrammarRule({
    required this.unitId,
    required this.titleEn,
    required this.titleAr,
    required this.formula,
    required this.exampleEn,
    required this.exampleAr,
  });

  final int unitId;
  final String titleEn;
  final String titleAr;
  final String formula;
  final String exampleEn;
  final String exampleAr;

  factory GrammarRule.fromJson(Map<String, dynamic> json) {
    return GrammarRule(
      unitId: json['unitId'] as int,
      titleEn: json['titleEn'] as String,
      titleAr: json['titleAr'] as String,
      formula: json['formula'] as String,
      exampleEn: json['exampleEn'] as String,
      exampleAr: json['exampleAr'] as String,
    );
  }
}

class QuickQuestion {
  const QuickQuestion({
    required this.promptEn,
    required this.promptAr,
    required this.options,
    required this.correctIndex,
    this.tipEn = '',
    this.tipAr = '',
    this.unitTag = '',
  });

  final String promptEn;
  final String promptAr;
  final List<String> options;
  final int correctIndex;
  final String tipEn;
  final String tipAr;
  final String unitTag;

  factory QuickQuestion.fromJson(Map<String, dynamic> json, {String unitTag = ''}) {
    return QuickQuestion(
      promptEn: json['promptEn'] as String,
      promptAr: (json['promptAr'] as String?) ?? '',
      options: (json['options'] as List<dynamic>).map((e) => e as String).toList(),
      correctIndex: json['correctIndex'] as int,
      tipEn: (json['tipEn'] as String?) ?? '',
      tipAr: (json['tipAr'] as String?) ?? '',
      unitTag: unitTag,
    );
  }
}
