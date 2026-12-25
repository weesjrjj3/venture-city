import 'package:flutter/foundation.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../domain/models/work_task.dart';

enum WorkMallPhase { matchWorkers, bossCheck, complete }

class WorkMallViewModel extends ChangeNotifier {
  WorkMallViewModel({
    required CurriculumRepository curriculumRepository,
    required PlayerRepository playerRepository,
  })  : _curriculumRepo = curriculumRepository,
        _playerRepo = playerRepository;

  final CurriculumRepository _curriculumRepo;
  final PlayerRepository _playerRepo;

  WorkMallMission? _mission;
  WorkMallMission? get mission => _mission;

  bool _loading = true;
  bool get isLoading => _loading;

  WorkMallPhase _phase = WorkMallPhase.matchWorkers;
  WorkMallPhase get phase => _phase;

  final Set<String> matchedIds = {};
  WorkTask? activeTask;
  String? matchFeedback;
  bool matchFeedbackCorrect = false;

  int bossIndex = 0;
  bool? bossPickedYes;
  bool bossAnswerCorrect = false;
  int streak = 0;
  int bonusCoins = 0;

  double get progress {
    final m = _mission;
    if (m == null) return 0;
    final total = m.tasks.length + m.bossChecks.length;
    return switch (_phase) {
      WorkMallPhase.matchWorkers => matchedIds.length / total,
      WorkMallPhase.bossCheck => (m.tasks.length + bossIndex) / total,
      WorkMallPhase.complete => 1.0,
    };
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _mission = await _curriculumRepo.loadUnit8Mission();
    activeTask = _mission!.tasks.first;
    _loading = false;
    notifyListeners();
  }

  void selectWorker(WorkTask task) {
    if (matchedIds.contains(task.id)) return;
    activeTask = task;
    matchFeedback = null;
    notifyListeners();
  }

  void guessJob(String jobId) {
    final current = activeTask;
    if (current == null || matchedIds.contains(current.id)) return;

    if (current.id == jobId) {
      matchedIds.add(current.id);
      matchFeedbackCorrect = true;
      matchFeedback = 'Nice! ${current.workerName} is a ${current.jobEn}. ${current.actionEn}';
      bonusCoins += 5;

      // Auto-select next unmatched worker or advance
      final remaining = _mission!.tasks.where((t) => !matchedIds.contains(t.id)).toList();
      if (remaining.isNotEmpty) {
        activeTask = remaining.first;
      }
    } else {
      matchFeedbackCorrect = false;
      matchFeedback = 'Not quite! Clue: "${current.actionEn}"';
    }
    notifyListeners();
  }

  bool get allWorkersMatched =>
      _mission != null && matchedIds.length == _mission!.tasks.length;

  void startBossCheck() {
    if (!allWorkersMatched) return;
    _phase = WorkMallPhase.bossCheck;
    bossIndex = 0;
    bossPickedYes = null;
    notifyListeners();
  }

  BossCheckQuestion get currentBossQuestion => _mission!.bossChecks[bossIndex];

  void answerBoss(bool yes) {
    if (bossPickedYes != null) return;
    bossPickedYes = yes;
    bossAnswerCorrect = yes == currentBossQuestion.answerYes;
    if (bossAnswerCorrect) {
      streak++;
      bonusCoins += 5 * streak;
    } else {
      streak = 0;
    }
    notifyListeners();
  }

  Future<void> nextBossQuestion() async {
    if (bossIndex + 1 < _mission!.bossChecks.length) {
      bossIndex++;
      bossPickedYes = null;
      notifyListeners();
    } else {
      await _playerRepo.completeUnit8(bonusCoins: bonusCoins);
      _phase = WorkMallPhase.complete;
      notifyListeners();
    }
  }
}
