import 'dialogue_mission.dart';

class WorkTask {
  const WorkTask({
    required this.id,
    required this.workerName,
    required this.jobEn,
    required this.jobAr,
    required this.actionEn,
    required this.actionAr,
    required this.placeEn,
    required this.placeAr,
    required this.iconKey,
    required this.colorValue,
  });

  final String id;
  final String workerName;
  final String jobEn;
  final String jobAr;
  final String actionEn;
  final String actionAr;
  final String placeEn;
  final String placeAr;
  final String iconKey;
  final int colorValue;

  factory WorkTask.fromJson(Map<String, dynamic> json) {
    return WorkTask(
      id: json['id'] as String,
      workerName: json['workerName'] as String,
      jobEn: json['jobEn'] as String,
      jobAr: json['jobAr'] as String,
      actionEn: json['actionEn'] as String,
      actionAr: json['actionAr'] as String,
      placeEn: json['placeEn'] as String,
      placeAr: json['placeAr'] as String,
      iconKey: json['icon'] as String,
      colorValue: int.parse(json['colorHex'] as String),
    );
  }
}

class BossCheckQuestion {
  const BossCheckQuestion({
    required this.questionEn,
    required this.questionAr,
    required this.answerYes,
    required this.correctReply,
    required this.wrongReply,
    required this.hintEn,
    required this.hintAr,
  });

  final String questionEn;
  final String questionAr;
  final bool answerYes;
  final String correctReply;
  final String wrongReply;
  final String hintEn;
  final String hintAr;

  factory BossCheckQuestion.fromJson(Map<String, dynamic> json) {
    return BossCheckQuestion(
      questionEn: json['questionEn'] as String,
      questionAr: json['questionAr'] as String,
      answerYes: json['answerYes'] as bool,
      correctReply: json['correctReply'] as String,
      wrongReply: json['wrongReply'] as String,
      hintEn: json['hintEn'] as String,
      hintAr: json['hintAr'] as String,
    );
  }
}

class WorkMallMission {
  const WorkMallMission({
    required this.unitId,
    required this.titleEn,
    required this.titleAr,
    required this.npcName,
    required this.tasks,
    required this.bossChecks,
    required this.vocab,
  });

  final int unitId;
  final String titleEn;
  final String titleAr;
  final String npcName;
  final List<WorkTask> tasks;
  final List<BossCheckQuestion> bossChecks;
  final List<VocabCard> vocab;

  factory WorkMallMission.fromJson(Map<String, dynamic> json) {
    return WorkMallMission(
      unitId: json['unitId'] as int,
      titleEn: json['titleEn'] as String,
      titleAr: json['titleAr'] as String,
      npcName: json['npcName'] as String,
      tasks: (json['tasks'] as List<dynamic>)
          .map((e) => WorkTask.fromJson(e as Map<String, dynamic>))
          .toList(),
      bossChecks: (json['bossChecks'] as List<dynamic>)
          .map((e) => BossCheckQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      vocab: (json['vocab'] as List<dynamic>)
          .map((e) => VocabCard.fromJson(e as Map<String, dynamic>, unitTag: 'Unit 8'))
          .toList(),
    );
  }
}
