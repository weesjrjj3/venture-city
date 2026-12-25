import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../domain/models/grammar_rule.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/mission_complete_card.dart';
import '../../../core/widgets/speak_button.dart';

class QuickMixView extends StatefulWidget {
  const QuickMixView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<QuickMixView> createState() => _QuickMixViewState();
}

class _QuickMixViewState extends State<QuickMixView> {
  List<QuickQuestion> _questions = const [];
  int _index = 0;
  int? _picked;
  int _correctCount = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadQuickMixQuestions().then((all) {
      final copy = [...all]..shuffle(Random());
      if (!mounted) return;
      setState(() => _questions = copy.take(5).toList());
    });
  }

  Future<void> _next() async {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _picked = null;
      });
    } else {
      await widget.playerRepository.completeQuickReview(correctCount: _correctCount);
      if (!mounted) return;
      setState(() => _done = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = VentureTheme.paletteById(widget.playerRepository.profile.selectedTheme);
    final showAr = widget.playerRepository.profile.showArabicHelp;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Mix Review', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              label: Text(showAr ? 'ع ✓' : 'EN', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              onPressed: widget.playerRepository.toggleArabicHelp,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [palette.bgTop, palette.bgBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _questions.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: _done
                      ? MissionCompleteView(
                          emoji: '⚡',
                          titleEn: 'Score: $_correctCount / ${_questions.length}',
                          subtitleEn: 'Daily review keeps every unit fresh in your memory!',
                          subtitleAr: 'المراجعة السريعة تثبّت كل الوحدات في ذاكرتك!',
                          xpReward: 25 + (_correctCount * 15),
                          coinReward: 10 + (_correctCount * 8),
                          badgeName: 'Daily Learner',
                          accentColor: palette.primary,
                          showArabic: showAr,
                          onDone: () => Navigator.of(context).pop(),
                        )
                      : _buildQuestion(showAr, palette.primary),
                ),
              ),
      ),
    );
  }

  Widget _buildQuestion(bool showAr, Color accent) {
    final q = _questions[_index];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        LinearProgressIndicator(
          value: (_index + 1) / _questions.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: const Color(0xFFCBD5E1),
          valueColor: AlwaysStoppedAnimation(accent),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: Text(q.unitTag, style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 12)),
            ),
            const Spacer(),
            Text('${_index + 1}/${_questions.length}', style: const TextStyle(fontWeight: FontWeight.w800, color: VentureTheme.inkMuted)),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: VentureTheme.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(q.promptEn, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              if (showAr && q.promptAr.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(q.promptAr, style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
              ],
              const SizedBox(height: 10),
              SpeakButton(text: q.promptEn, speechService: widget.speechService, label: 'Listen', color: accent),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(q.options.length, (i) {
          final isPicked = _picked == i;
          final isRight = i == q.correctIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: !isPicked
                  ? Colors.white
                  : (isRight ? VentureTheme.successSoft : VentureTheme.coralSoft),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _picked != null
                    ? null
                    : () {
                        HapticFeedback.lightImpact();
                        setState(() {
                          _picked = i;
                          if (isRight) _correctCount++;
                        });
                      },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: !isPicked
                          ? VentureTheme.border
                          : (isRight ? VentureTheme.success : VentureTheme.coral),
                      width: isPicked ? 2 : 1,
                    ),
                  ),
                  child: Text(q.options[i], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                ),
              ),
            ),
          );
        }),
        if (_picked != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _picked == q.correctIndex ? VentureTheme.successSoft : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              showAr && q.tipAr.isNotEmpty ? '${q.tipEn} — ${q.tipAr}' : q.tipEn,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _next,
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(_index + 1 < _questions.length ? 'Next' : 'Finish Review'),
          ),
        ],
      ],
    );
  }
}
