import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../domain/models/grammar_rule.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/confetti_overlay.dart';
import '../../../core/widgets/speak_button.dart';

class BossArenaView extends StatefulWidget {
  const BossArenaView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<BossArenaView> createState() => _BossArenaViewState();
}

class _BossArenaViewState extends State<BossArenaView> {
  List<QuickQuestion> _questions = const [];
  int _index = 0;
  int _hearts = 3;
  int _combo = 0;
  int _score = 0;
  int _timeLeft = 15;
  int? _picked;
  bool _finished = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadQuickMixQuestions().then((all) {
      final list = [...all]..shuffle(Random());
      if (!mounted) return;
      setState(() => _questions = list);
      _startTimer();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 15;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _finished || _picked != null) return;
      if (_timeLeft <= 1) {
        _handleWrong(timeout: true);
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _handleWrong({bool timeout = false}) {
    HapticFeedback.heavyImpact();
    if (widget.playerRepository.profile.soundEffectsEnabled) {
      widget.speechService.playSfx('wrong');
    }
    setState(() {
      _picked = timeout ? -1 : _picked;
      _hearts--;
      _combo = 0;
    });
    Future.delayed(const Duration(milliseconds: 950), _advance);
  }

  void _pick(int i) {
    if (_picked != null) return;
    final q = _questions[_index];
    final right = i == q.correctIndex;
    setState(() => _picked = i);

    if (right) {
      HapticFeedback.mediumImpact();
      if (widget.playerRepository.profile.soundEffectsEnabled) {
        widget.speechService.playSfx('success');
      }
      _combo++;
      final pts = 10 + (_combo * 3) + _timeLeft;
      setState(() => _score += pts);
      Future.delayed(const Duration(milliseconds: 700), _advance);
    } else {
      _handleWrong();
    }
  }

  Future<void> _advance() async {
    if (!mounted) return;
    if (_hearts <= 0 || _index + 1 >= _questions.length) {
      _timer?.cancel();
      await widget.playerRepository.recordArenaResult(score: _score);
      if (widget.playerRepository.profile.soundEffectsEnabled) {
        await widget.speechService.playSfx('chest');
      }
      if (!mounted) return;
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _picked = null;
      _timeLeft = 15;
    });
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFE11D48);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speed Boss Arena', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${'❤️' * _hearts}${'🖤' * (3 - _hearts)}',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFF1F2), VentureTheme.bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: _questions.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: _finished ? _buildResult(accent) : _buildRound(accent),
                    ),
                  ),
          ),
          if (_finished && _score >= 40) const ConfettiOverlay(),
        ],
      ),
    );
  }

  Widget _buildRound(Color accent) {
    final q = _questions[_index];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Row(
          children: [
            Chip(
              avatar: const Icon(Icons.bolt_rounded, color: Color(0xFFB45309), size: 18),
              label: Text('$_score pts', style: const TextStyle(fontWeight: FontWeight.w900)),
              backgroundColor: VentureTheme.amberSoft,
            ),
            const SizedBox(width: 8),
            Chip(
              avatar: Icon(Icons.local_fire_department_rounded, color: accent, size: 18),
              label: Text('x$_combo', style: TextStyle(fontWeight: FontWeight.w900, color: accent)),
            ),
            const Spacer(),
            Text(
              '$_timeLeft s',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _timeLeft <= 5 ? accent : VentureTheme.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _timeLeft / 15.0,
            minHeight: 8,
            backgroundColor: const Color(0xFFFECDD3),
            valueColor: AlwaysStoppedAnimation(_timeLeft <= 5 ? accent : VentureTheme.amber),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(q.unitTag, style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 12)),
              const SizedBox(height: 6),
              Text(q.promptEn, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
              if (q.promptAr.isNotEmpty) Text(q.promptAr, style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
              const SizedBox(height: 10),
              SpeakButton(text: q.promptEn, speechService: widget.speechService, label: 'Listen', color: accent),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(q.options.length, (i) {
          final isPicked = _picked == i;
          final isRight = i == q.correctIndex;
          final reveal = _picked != null && isRight;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: reveal
                  ? VentureTheme.successSoft
                  : (isPicked ? VentureTheme.coralSoft : Colors.white),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _pick(i),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: reveal
                          ? VentureTheme.success
                          : (isPicked ? VentureTheme.coral : VentureTheme.border),
                      width: reveal || isPicked ? 2 : 1,
                    ),
                  ),
                  child: Text(q.options[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildResult(Color accent) {
    final best = widget.playerRepository.profile.bestArenaScore;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
      children: [
        Center(child: Text(_score >= 40 ? '👑' : '⚔️', style: const TextStyle(fontSize: 64))),
        const SizedBox(height: 10),
        Text(
          'Final Score: $_score',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          'Best Record: $best  •  +${_score ~/ 2} Coins  •  +$_score XP',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: VentureTheme.inkMuted, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.map_rounded),
            label: const Text('العودة للخريطة'),
          ),
        ),
      ],
    );
  }
}
