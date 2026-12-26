class PatternBlock {
  const PatternBlock({
    required this.role,
    required this.example,
    required this.colorValue,
  });

  final String role;
  final String example;
  final int colorValue;

  factory PatternBlock.fromJson(Map<String, dynamic> json) {
    return PatternBlock(
      role: json['role'] as String,
      example: json['example'] as String,
      colorValue: int.parse(json['colorHex'] as String),
    );
  }
}

class GrammarRow {
  const GrammarRow({
    required this.left,
    required this.mid,
    required this.right,
  });

  final String left;
  final String mid;
  final String right;

  factory GrammarRow.fromJson(Map<String, dynamic> json) {
    return GrammarRow(
      left: json['left'] as String,
      mid: json['mid'] as String,
      right: json['right'] as String,
    );
  }
}

class SentenceBuilderDrill {
  const SentenceBuilderDrill({
    required this.promptAr,
    required this.target,
    required this.distractors,
  });

  final String promptAr;
  final List<String> target;
  final List<String> distractors;

  String get fullSentence => '${target.join(' ')}.';

  factory SentenceBuilderDrill.fromJson(Map<String, dynamic> json) {
    return SentenceBuilderDrill(
      promptAr: json['promptAr'] as String,
      target: (json['target'] as List<dynamic>).cast<String>(),
      distractors: (json['distractors'] as List<dynamic>).cast<String>(),
    );
  }
}

class MistakeSpotter {
  const MistakeSpotter({
    required this.promptAr,
    required this.options,
    required this.correctIndex,
    required this.explainAr,
  });

  final String promptAr;
  final List<String> options;
  final int correctIndex;
  final String explainAr;

  factory MistakeSpotter.fromJson(Map<String, dynamic> json) {
    return MistakeSpotter(
      promptAr: json['promptAr'] as String,
      options: (json['options'] as List<dynamic>).cast<String>(),
      correctIndex: json['correctIndex'] as int,
      explainAr: json['explainAr'] as String,
    );
  }
}

class GrammarMasterLesson {
  const GrammarMasterLesson({
    required this.unitId,
    required this.titleEn,
    required this.titleAr,
    required this.whyAr,
    required this.pattern,
    required this.rows,
    required this.trapWrong,
    required this.trapRight,
    required this.trapWhyAr,
    required this.builders,
    required this.spotter,
  });

  final int unitId;
  final String titleEn;
  final String titleAr;
  final String whyAr;
  final List<PatternBlock> pattern;
  final List<GrammarRow> rows;
  final String trapWrong;
  final String trapRight;
  final String trapWhyAr;
  final List<SentenceBuilderDrill> builders;
  final MistakeSpotter spotter;

  factory GrammarMasterLesson.fromJson(Map<String, dynamic> json) {
    return GrammarMasterLesson(
      unitId: json['unitId'] as int,
      titleEn: json['titleEn'] as String,
      titleAr: json['titleAr'] as String,
      whyAr: json['whyAr'] as String,
      pattern: (json['pattern'] as List<dynamic>)
          .map((e) => PatternBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      rows: (json['rows'] as List<dynamic>)
          .map((e) => GrammarRow.fromJson(e as Map<String, dynamic>))
          .toList(),
      trapWrong: json['trapWrong'] as String,
      trapRight: json['trapRight'] as String,
      trapWhyAr: json['trapWhyAr'] as String,
      builders: (json['builders'] as List<dynamic>)
          .map((e) => SentenceBuilderDrill.fromJson(e as Map<String, dynamic>))
          .toList(),
      spotter: MistakeSpotter.fromJson(json['spotter'] as Map<String, dynamic>),
    );
  }
}
