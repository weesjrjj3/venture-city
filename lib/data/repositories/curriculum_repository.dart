import '../../domain/models/city_unit.dart';
import '../../domain/models/dialogue_mission.dart';
import '../../domain/models/grammar_master_lesson.dart';
import '../../domain/models/grammar_rule.dart';
import '../../domain/models/story_roleplay.dart';
import '../../domain/models/work_task.dart';
import '../services/curriculum_service.dart';

class CurriculumRepository {
  CurriculumRepository({CurriculumService? service})
      : _service = service ?? CurriculumService();

  final CurriculumService _service;

  List<CityUnit>? _cachedUnits;
  IdOfficeMission? _cachedUnit1;
  WorkMallMission? _cachedUnit8;
  Map<String, dynamic>? _cachedAllUnits;
  List<GrammarRule>? _cachedGrammar;
  List<GrammarMasterLesson>? _cachedMasterLessons;
  List<StoryRoleplay>? _cachedStories;

  Future<List<CityUnit>> loadCityUnits() async {
    if (_cachedUnits != null) return _cachedUnits!;
    final json = await _service.loadJsonAsset('assets/curriculum/city_units.json');
    _cachedUnits = (json['units'] as List<dynamic>)
        .map((e) => CityUnit.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedUnits!;
  }

  Future<IdOfficeMission> loadUnit1Mission() async {
    if (_cachedUnit1 != null) return _cachedUnit1!;
    final json = await _service.loadJsonAsset('assets/curriculum/unit1_id_office.json');
    _cachedUnit1 = IdOfficeMission.fromJson(json);
    return _cachedUnit1!;
  }

  Future<WorkMallMission> loadUnit8Mission() async {
    if (_cachedUnit8 != null) return _cachedUnit8!;
    final json = await _service.loadJsonAsset('assets/curriculum/unit8_work_mall.json');
    _cachedUnit8 = WorkMallMission.fromJson(json);
    return _cachedUnit8!;
  }

  Future<Map<String, dynamic>> loadAllUnitsMissions() async {
    if (_cachedAllUnits != null) return _cachedAllUnits!;
    _cachedAllUnits = await _service.loadJsonAsset('assets/curriculum/all_units_missions.json');
    return _cachedAllUnits!;
  }

  Future<List<GrammarRule>> loadGrammarGuide() async {
    if (_cachedGrammar != null) return _cachedGrammar!;
    final json = await _service.loadJsonAsset('assets/curriculum/grammar_guide.json');
    _cachedGrammar = (json['rules'] as List<dynamic>)
        .map((e) => GrammarRule.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedGrammar!;
  }

  Future<List<GrammarMasterLesson>> loadGrammarMasterLessons() async {
    if (_cachedMasterLessons != null) return _cachedMasterLessons!;
    final json = await _service.loadJsonAsset('assets/curriculum/grammar_masterclass.json');
    _cachedMasterLessons = (json['lessons'] as List<dynamic>)
        .map((e) => GrammarMasterLesson.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedMasterLessons!;
  }

  Future<GrammarMasterLesson?> loadGrammarLessonForUnit(int unitId) async {
    final all = await loadGrammarMasterLessons();
    for (final l in all) {
      if (l.unitId == unitId) return l;
    }
    return null;
  }

  Future<List<StoryRoleplay>> loadStories() async {
    if (_cachedStories != null) return _cachedStories!;
    final json = await _service.loadJsonAsset('assets/curriculum/story_roleplays.json');
    _cachedStories = (json['stories'] as List<dynamic>)
        .map((e) => StoryRoleplay.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedStories!;
  }

  Future<StoryRoleplay?> loadStoryForUnit(int unitId) async {
    final all = await loadStories();
    for (final s in all) {
      if (s.unitId == unitId) return s;
    }
    return null;
  }

  Future<List<VocabCard>> loadAllVocab() async {
    final u1 = await loadUnit1Mission();
    final u8 = await loadUnit8Mission();
    final all = await loadAllUnitsMissions();

    final result = <VocabCard>[...u1.vocab];
    for (final num in [2, 3, 4, 5, 6, 7]) {
      final section = all['unit$num'] as Map<String, dynamic>;
      final list = section['vocab'] as List<dynamic>;
      result.addAll(
        list.map((e) => VocabCard.fromJson(e as Map<String, dynamic>, unitTag: 'Unit $num')),
      );
    }
    result.addAll(u8.vocab);
    for (final num in [9, 10]) {
      final section = all['unit$num'] as Map<String, dynamic>;
      final list = section['vocab'] as List<dynamic>;
      result.addAll(
        list.map((e) => VocabCard.fromJson(e as Map<String, dynamic>, unitTag: 'Unit $num')),
      );
    }
    return result;
  }

  Future<List<QuickQuestion>> loadQuickMixQuestions() async {
    final all = await loadAllUnitsMissions();
    final questions = <QuickQuestion>[];
    for (final id in [2, 3, 9, 10]) {
      final section = all['unit$id'] as Map<String, dynamic>;
      final qs = section['questions'] as List<dynamic>;
      questions.addAll(
        qs.map((e) => QuickQuestion.fromJson(e as Map<String, dynamic>, unitTag: 'Unit $id')),
      );
    }
    final u4Cases = (all['unit4'] as Map<String, dynamic>)['cases'] as List<dynamic>;
    for (final raw in u4Cases) {
      final c = raw as Map<String, dynamic>;
      questions.add(
        QuickQuestion(
          promptEn: c['grammarPrompt'] as String,
          promptAr: c['symptomAr'] as String,
          options: (c['grammarOptions'] as List<dynamic>).map((e) => e as String).toList(),
          correctIndex: c['grammarCorrect'] as int,
          tipEn: 'Use "have" with I/you/we/they and "has" with he/she/it.',
          tipAr: 'نستخدم have مع I/you/we/they و has مع he/she/it.',
          unitTag: 'Unit 4',
        ),
      );
    }
    final u6 = (all['unit6'] as Map<String, dynamic>)['challenges'] as List<dynamic>;
    for (final raw in u6) {
      final c = raw as Map<String, dynamic>;
      questions.add(
        QuickQuestion(
          promptEn: c['promptEn'] as String,
          promptAr: c['promptAr'] as String,
          options: (c['options'] as List<dynamic>).map((e) => e as String).toList(),
          correctIndex: c['correctIndex'] as int,
          tipEn: 'Use "on" for days and "at" for exact clock times.',
          tipAr: 'نستخدم on للأيام و at للساعات.',
          unitTag: 'Unit 6',
        ),
      );
    }
    return questions;
  }
}
