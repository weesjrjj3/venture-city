import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/character_avatar.dart';
import '../../../core/widgets/speak_button.dart';
import '../view_models/work_mall_view_model.dart';

class WorkMallView extends StatefulWidget {
  const WorkMallView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<WorkMallView> createState() => _WorkMallViewState();
}

class _WorkMallViewState extends State<WorkMallView> {
  late final WorkMallViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = WorkMallViewModel(
      curriculumRepository: widget.curriculumRepository,
      playerRepository: widget.playerRepository,
    );
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    widget.speechService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_vm, widget.playerRepository]),
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Shop Smart Plaza',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Text(
                  showAr ? 'الوحدة 8 • محاكاة العمل والوظائف' : 'Unit 8 • Work Shift Simulation',
                  style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ActionChip(
                  label: Text(
                    showAr ? 'ع ✓' : 'EN',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                  onPressed: widget.playerRepository.toggleArabicHelp,
                ),
              ),
            ],
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFF7ED), VentureTheme.bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: _vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _vm.progress,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFFED7AA),
                            valueColor: const AlwaysStoppedAnimation(Color(0xFFEA580C)),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 640),
                            child: switch (_vm.phase) {
                              WorkMallPhase.matchWorkers => _buildMatchShift(showAr),
                              WorkMallPhase.bossCheck => _buildBossCheck(showAr),
                              WorkMallPhase.complete => _buildComplete(showAr),
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildMatchShift(bool showAr) {
    final mission = _vm.mission!;
    final current = _vm.activeTask!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Text(
          showAr
              ? 'الوردية 1: طابق كل موظف بوظيفته'
              : 'Shift 1: Match Each Worker to Their Job',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: VentureTheme.ink,
          ),
        ),
        const SizedBox(height: 12),
        // Active Worker Clue Card
        if (!_vm.allWorkersMatched)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Color(current.colorValue).withValues(alpha: 0.45),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                CharacterAvatar(
                  name: current.workerName,
                  icon: resolveCityIcon(current.iconKey),
                  color: Color(current.colorValue),
                  mood: AvatarMood.happy,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${current.workerName} • ${current.placeEn}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(current.colorValue),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        current.actionEn,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: VentureTheme.ink,
                        ),
                      ),
                      if (showAr)
                        Text(
                          current.actionAr,
                          style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted),
                        ),
                      const SizedBox(height: 8),
                      SpeakButton(
                        text: '${current.workerName}. ${current.actionEn}',
                        speechService: widget.speechService,
                        label: 'Listen',
                        color: Color(current.colorValue),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (_vm.matchFeedback != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _vm.matchFeedbackCorrect
                  ? VentureTheme.successSoft
                  : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _vm.matchFeedback!,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: _vm.matchFeedbackCorrect
                    ? const Color(0xFF166534)
                    : const Color(0xFF92400E),
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        // Worker tabs row
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: mission.tasks.map((t) {
            final done = _vm.matchedIds.contains(t.id);
            final selected = !_vm.allWorkersMatched && current.id == t.id;
            return ChoiceChip(
              avatar: Icon(
                done ? Icons.check_circle_rounded : resolveCityIcon(t.iconKey),
                size: 18,
                color: done ? VentureTheme.success : Color(t.colorValue),
              ),
              label: Text(t.workerName),
              selected: selected,
              onSelected: done ? null : (_) => _vm.selectWorker(t),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (!_vm.allWorkersMatched) ...[
          Text(
            showAr ? 'ما هي وظيفته/وظيفتها؟' : 'Pick the matching job title:',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: VentureTheme.inkMuted,
            ),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.3,
            children: mission.tasks.map((job) {
              final used = _vm.matchedIds.contains(job.id);
              return Material(
                color: used ? const Color(0xFFF1F5F9) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: used
                      ? null
                      : () {
                          final prevCount = _vm.matchedIds.length;
                          _vm.guessJob(job.id);
                          if (widget.playerRepository.profile.soundEffectsEnabled) {
                            widget.speechService.playSfx(
                              _vm.matchedIds.length > prevCount ? 'success' : 'wrong',
                            );
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: VentureTheme.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          job.jobEn,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: used ? const Color(0xFF94A3B8) : VentureTheme.ink,
                          ),
                        ),
                        if (showAr)
                          Text(
                            job.jobAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: VentureTheme.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: VentureTheme.successSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: VentureTheme.success),
            ),
            child: Column(
              children: [
                const Text(
                  'All 6 Workers Matched! 🎉',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF166534),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _vm.startBossCheck,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEA580C),
                    ),
                    icon: const Icon(Icons.flash_on_rounded),
                    label: Text(
                      showAr
                          ? 'ابدأ اختبار المدير السريع!'
                          : 'Start Manager Rapid Check!',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBossCheck(bool showAr) {
    final q = _vm.currentBossQuestion;
    final picked = _vm.bossPickedYes;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Row(
          children: [
            StatPill(
              icon: Icons.local_fire_department_rounded,
              value: 'Combo x${_vm.streak}',
              color: const Color(0xFFEA580C),
            ),
            const Spacer(),
            Text(
              'Question ${_vm.bossIndex + 1}/${_vm.mission!.bossChecks.length}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: VentureTheme.inkMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: VentureTheme.border),
          ),
          child: Column(
            children: [
              const CharacterAvatar(
                name: 'Sam',
                icon: Icons.work_rounded,
                color: Color(0xFFEA580C),
                size: 64,
              ),
              const SizedBox(height: 10),
              Text(
                '${_vm.mission!.npcName} asks:',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFEA580C),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                q.questionEn,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: VentureTheme.ink,
                ),
              ),
              if (showAr)
                Text(
                  q.questionAr,
                  style: const TextStyle(fontSize: 14, color: VentureTheme.inkMuted),
                ),
              const SizedBox(height: 12),
              SpeakButton(
                text: q.questionEn,
                speechService: widget.speechService,
                label: 'Listen',
                color: const Color(0xFFEA580C),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: picked == null
                    ? null
                    : () {
                        _vm.answerBoss(true);
                        if (widget.playerRepository.profile.soundEffectsEnabled) {
                          widget.speechService.playSfx(_vm.bossAnswerCorrect ? 'success' : 'wrong');
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: VentureTheme.success,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text(q.answerYes ? q.correctReply : q.wrongReply),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: picked == null
                    ? null
                    : () {
                        _vm.answerBoss(false);
                        if (widget.playerRepository.profile.soundEffectsEnabled) {
                          widget.speechService.playSfx(_vm.bossAnswerCorrect ? 'success' : 'wrong');
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: VentureTheme.coral,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text(q.answerYes ? q.wrongReply : q.correctReply),
              ),
            ),
          ],
        ),
        if (picked != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _vm.bossAnswerCorrect
                  ? VentureTheme.successSoft
                  : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _vm.bossAnswerCorrect
                      ? 'Spot on! "${q.correctReply}"'
                      : 'Good try! Correct answer: "${q.correctReply}"',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(showAr ? '${q.hintEn} — ${q.hintAr}' : q.hintEn),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _vm.nextBossQuestion,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                _vm.bossIndex + 1 < _vm.mission!.bossChecks.length
                    ? 'Next Question'
                    : 'Finish Shift',
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildComplete(bool showAr) {
    final name = widget.playerRepository.profile.displayName;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
      children: [
        const Center(child: Text('🏆', style: TextStyle(fontSize: 56))),
        const SizedBox(height: 8),
        Text(
          'Shift Complete, $name!',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            color: VentureTheme.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          showAr
              ? 'حصلت على شارة Pro Worker ومكافأة إضافية قدرها ${_vm.bonusCoins} عملة!'
              : 'You earned the Pro Worker badge + ${_vm.bonusCoins} bonus coins!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: VentureTheme.inkMuted),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.map_rounded),
            label: Text(showAr ? 'العودة إلى خريطة المدينة' : 'Back to Venture City'),
          ),
        ),
      ],
    );
  }
}
