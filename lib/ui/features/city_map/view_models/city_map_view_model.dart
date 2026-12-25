import 'package:flutter/foundation.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../domain/models/city_unit.dart';
import '../../../../domain/models/dialogue_mission.dart';
import '../../../../domain/models/grammar_rule.dart';

class CityMapViewModel extends ChangeNotifier {
  CityMapViewModel({required CurriculumRepository curriculumRepository})
      // ignore: prefer_initializing_formals
      : _curriculumRepository = curriculumRepository;

  final CurriculumRepository _curriculumRepository;

  List<CityUnit> _units = const [];
  List<CityUnit> get units => _units;

  List<VocabCard> _vocab = const [];
  List<VocabCard> get vocab => _vocab;

  List<GrammarRule> _grammarRules = const [];
  List<GrammarRule> get grammarRules => _grammarRules;

  bool _loading = true;
  bool get isLoading => _loading;

  String? _error;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _units = await _curriculumRepository.loadCityUnits();
      _vocab = await _curriculumRepository.loadAllVocab();
      _grammarRules = await _curriculumRepository.loadGrammarGuide();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
