import 'package:flutter/foundation.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../domain/models/dialogue_mission.dart';

enum IdOfficePhase { dialogue, idBuilder, approved }

class IdOfficeViewModel extends ChangeNotifier {
  IdOfficeViewModel({
    required CurriculumRepository curriculumRepository,
    required PlayerRepository playerRepository,
  })  : _curriculumRepo = curriculumRepository,
        _playerRepo = playerRepository;

  final CurriculumRepository _curriculumRepo;
  final PlayerRepository _playerRepo;

  IdOfficeMission? _mission;
  IdOfficeMission? get mission => _mission;

  bool _loading = true;
  bool get isLoading => _loading;

  IdOfficePhase _phase = IdOfficePhase.dialogue;
  IdOfficePhase get phase => _phase;

  int _stepIndex = 0;
  int get stepIndex => _stepIndex;

  DialogueOption? _selectedOption;
  DialogueOption? get selectedOption => _selectedOption;

  // Editable ID form fields
  String firstName = '';
  String lastName = '';
  String phone = '(201) 555-0148';
  String countryEn = 'Saudi Arabia';
  String countryFlag = '🇸🇦';
  int avatarColorValue = 0xFF0F766E;

  bool _saving = false;
  bool get isSaving => _saving;

  DialogueStep? get currentStep {
    final m = _mission;
    if (m == null || _stepIndex >= m.steps.length) return null;
    return m.steps[_stepIndex];
  }

  double get progress {
    final total = (_mission?.steps.length ?? 3) + 1;
    return switch (_phase) {
      IdOfficePhase.dialogue => (_stepIndex + 0.5) / total,
      IdOfficePhase.idBuilder => (total - 0.35) / total,
      IdOfficePhase.approved => 1.0,
    };
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _mission = await _curriculumRepo.loadUnit1Mission();
    final p = _playerRepo.profile;
    if (p.firstName.isNotEmpty) firstName = p.firstName;
    if (p.lastName.isNotEmpty) lastName = p.lastName;
    if (p.phone.isNotEmpty) phone = p.phone;
    if (p.countryEn.isNotEmpty) {
      countryEn = p.countryEn;
      countryFlag = p.countryFlag;
    }
    avatarColorValue = p.avatarColorValue;
    _loading = false;
    notifyListeners();
  }

  void pickOption(DialogueOption option) {
    _selectedOption = option;
    notifyListeners();
  }

  void nextDialogueStep() {
    if (_selectedOption == null || !_selectedOption!.isCorrect) return;
    final total = _mission?.steps.length ?? 0;
    _selectedOption = null;
    if (_stepIndex + 1 < total) {
      _stepIndex++;
    } else {
      _phase = IdOfficePhase.idBuilder;
    }
    notifyListeners();
  }

  void updateFirstName(String val) {
    firstName = val;
    notifyListeners();
  }

  void updateLastName(String val) {
    lastName = val;
    notifyListeners();
  }

  void updatePhone(String val) {
    phone = val;
    notifyListeners();
  }

  void selectCountry(CountryChoice c) {
    countryEn = c.nameEn;
    countryFlag = c.flag;
    notifyListeners();
  }

  void selectAvatarColor(int colorValue) {
    avatarColorValue = colorValue;
    notifyListeners();
  }

  bool get canSubmitCard => firstName.trim().isNotEmpty && lastName.trim().isNotEmpty;

  Future<void> issueIdCard() async {
    if (!canSubmitCard || _saving) return;
    _saving = true;
    notifyListeners();
    await _playerRepo.completeUnit1(
      firstName: firstName,
      lastName: lastName,
      countryEn: countryEn,
      countryFlag: countryFlag,
      phone: phone.trim().isEmpty ? '(201) 555-0148' : phone,
      avatarColorValue: avatarColorValue,
    );
    _saving = false;
    _phase = IdOfficePhase.approved;
    notifyListeners();
  }
}
