import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../domain/models/grammar_master_lesson.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/confetti_overlay.dart';
import '../../../core/widgets/speak_button.dart';
import '../../../core/widgets/word_tile_builder.dart';

class GrammarLabView extends StatefulWidget {
  const GrammarLabView({
    super.key,
    required this.lesson,
    required this.accentColor,
    required this.playerRepository,
    required this.speechService,
    this.onStartSimulation,
  });

  final GrammarMasterLesson lesson;
  final Color accentColor;
  final PlayerRepository playerRepository;
  final SpeechService speechService;
  final VoidCallback? onStartSimulation;

  @override
  State<GrammarLabView> createState() => _GrammarLabViewState();
}

class _GrammarLabViewState extends State<GrammarLabView> {
  int _stage = 0; // 0=Learn, 1=Build Sentences, 2=Mistake Spotter, 3=Complete
  final Set<int> _solvedBuilders = {};
  int? _pickedSpotter;

  Future<void> _finishLab() async {
    await widget.playerRepository.completeGrammarLesson(widget.lesson.unitId);
    if (widget.playerRepository.profile.soundEffectsEnabled) {
      await widget.speechService.playSfx('stamp');
    }
    if (!mounted) return;
    setState(() => _stage = 3);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lesson;
    final accent = widget.accentColor;

    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final soundOn = widget.playerRepository.profile.soundEffectsEnabled;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Grammar Lab • Unit ${l.unitId}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                Text(
                  l.titleEn,
                  style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                ),
              ],
            ),
          ),
          body: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent.withValues(alpha: 0.08), VentureTheme.bgBottom],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(
                        children: [
                          _StagePill(label: '1. افهم', active: _stage == 0, done: _stage > 0, color: accent),
                          const SizedBox(width: 6),
                          _StagePill(label: '2. ركّب', active: _stage == 1, done: _stage > 1, color: accent),
                          const SizedBox(width: 6),
                          _StagePill(label: '3. اصطد الخطأ', active: _stage == 2, done: _stage > 2, color: accent),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: switch (_stage) {
                            0 => _buildLearnStage(l, accent),
                            1 => _buildBuilderStage(l, accent, soundOn),
                            2 => _buildSpotterStage(l, accent, soundOn),
                            _ => _buildCompleteStage(l, accent),
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_stage == 3) const ConfettiOverlay(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLearnStage(GrammarMasterLesson l, Color accent) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        // Why it matters (Arabic-first deep clarity)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      l.titleAr,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: accent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.lightbulb_rounded, color: VentureTheme.amber),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l.whyAr,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 14.5, height: 1.55, color: VentureTheme.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'معادلة الجملة البصرية (Visual Pattern)',
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: VentureTheme.inkMuted),
        ),
        const SizedBox(height: 8),
        Row(
          children: l.pattern.map((b) {
            final col = Color(b.colorValue);
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                decoration: BoxDecoration(
                  color: col.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: col.withValues(alpha: 0.45)),
                ),
                child: Column(
                  children: [
                    Text(
                      b.role,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: col),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      b.example,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: VentureTheme.ink),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        // Conjugation / Rules table
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: VentureTheme.border),
          ),
          child: Column(
            children: l.rows.map((r) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(r.left, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        r.mid,
                        style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: Text(r.right, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ),
                    SpeakButton(
                      text: r.right,
                      speechService: widget.speechService,
                      compact: true,
                      color: accent,
                      showSlowOption: false,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        // Common Mistake Trap
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: VentureTheme.coral.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                '⚠️ فخ شائع — احذر أن تقع فيه!',
                textDirection: TextDirection.rtl,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF9F1239)),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('❌  ${l.trapWrong}', style: const TextStyle(color: Color(0xFFBE123C), fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('✅  ${l.trapRight}', style: const TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l.trapWhyAr,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 13, height: 1.45, color: Color(0xFF881337), fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => setState(() => _stage = 1),
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.extension_rounded),
            label: const Text('فهمت! انتقل لتركيب الجمل ←'),
          ),
        ),
      ],
    );
  }

  Widget _buildBuilderStage(GrammarMasterLesson l, Color accent, bool soundOn) {
    final allSolved = _solvedBuilders.length >= l.builders.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        const Text(
          'كوّن الجمل الإنجليزية بنفسك (+15 XP لكل جملة)',
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        ...List.generate(l.builders.length, (i) {
          final b = l.builders[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: WordTileBuilderWidget(
              promptAr: b.promptAr,
              targetWords: b.target,
              distractors: b.distractors,
              accentColor: accent,
              speechService: widget.speechService,
              soundEnabled: soundOn,
              onSolved: () {
                if (!_solvedBuilders.contains(i)) {
                  setState(() => _solvedBuilders.add(i));
                  widget.playerRepository.recordSentenceBuilt();
                }
              },
            ),
          );
        }),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: allSolved ? () => setState(() => _stage = 2) : null,
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('ممتاز! تحدي اصطياد الخطأ ←'),
          ),
        ),
      ],
    );
  }

  Widget _buildSpotterStage(GrammarMasterLesson l, Color accent, bool soundOn) {
    final sp = l.spotter;
    final rightPicked = _pickedSpotter == sp.correctIndex;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('🔍 التحدي الأخير: اصطد الجملة الصحيحة', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: VentureTheme.amber)),
              const SizedBox(height: 6),
              Text(sp.promptAr, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(sp.options.length, (i) {
          final picked = _pickedSpotter == i;
          final isRight = i == sp.correctIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: !picked ? Colors.white : (isRight ? VentureTheme.successSoft : VentureTheme.coralSoft),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _pickedSpotter = i);
                  if (soundOn) {
                    widget.speechService.playSfx(isRight ? 'success' : 'wrong');
                  }
                  if (!isRight) {
                    widget.playerRepository.markWeakUnit(l.unitId);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: !picked ? VentureTheme.border : (isRight ? VentureTheme.success : VentureTheme.coral),
                      width: picked ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(sp.options[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      ),
                      SpeakButton(
                        text: sp.options[i],
                        speechService: widget.speechService,
                        compact: true,
                        color: accent,
                        showSlowOption: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (_pickedSpotter != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: rightPicked ? VentureTheme.successSoft : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              sp.explainAr,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
          ),
          if (rightPicked) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _finishLab,
                style: ElevatedButton.styleFrom(backgroundColor: VentureTheme.success),
                icon: const Icon(Icons.star_rounded),
                label: const Text('استلم نجمة القواعد (+90 XP)!'),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildCompleteStage(GrammarMasterLesson l, Color accent) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
      children: [
        const Center(child: Text('⭐', style: TextStyle(fontSize: 64))),
        const SizedBox(height: 10),
        Text(
          'Grammar Star Earned!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: accent),
        ),
        const SizedBox(height: 6),
        Text(
          'أتقنت قاعدة الوحدة ${l.unitId}: ${l.titleEn}\n(+90 XP • +40 عملة)',
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 14, color: VentureTheme.inkMuted, height: 1.5),
        ),
        const SizedBox(height: 24),
        if (widget.onStartSimulation != null) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onStartSimulation!();
              },
              style: ElevatedButton.styleFrom(backgroundColor: accent),
              icon: const Icon(Icons.sports_esports_rounded),
              label: const Text('الآن طبّقها داخل لعبة المحاكاة!'),
            ),
          ),
          const SizedBox(height: 10),
        ],
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.map_rounded),
          label: const Text('العودة للخريطة'),
        ),
      ],
    );
  }
}

class _StagePill extends StatelessWidget {
  const _StagePill({
    required this.label,
    required this.active,
    required this.done,
    required this.color,
  });

  final String label;
  final bool active;
  final bool done;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: done
              ? VentureTheme.successSoft
              : active
                  ? color
                  : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: done
                ? VentureTheme.success
                : active
                    ? color
                    : VentureTheme.border,
          ),
        ),
        child: Text(
          done ? '✓ $label' : label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: done
                ? VentureTheme.success
                : active
                    ? Colors.white
                    : VentureTheme.inkMuted,
          ),
        ),
      ),
    );
  }
}
