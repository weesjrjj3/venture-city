import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_recognition_service.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../domain/models/story_roleplay.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/character_avatar.dart';
import '../../../core/widgets/confetti_overlay.dart';
import '../../../core/widgets/speak_button.dart';

class StoryRoleplayView extends StatefulWidget {
  const StoryRoleplayView({
    super.key,
    required this.story,
    required this.accentColor,
    required this.playerRepository,
    required this.speechService,
    required this.speechRecService,
  });

  final StoryRoleplay story;
  final Color accentColor;
  final PlayerRepository playerRepository;
  final SpeechService speechService;
  final SpeechRecognitionService speechRecService;

  @override
  State<StoryRoleplayView> createState() => _StoryRoleplayViewState();
}

class _StoryRoleplayViewState extends State<StoryRoleplayView> {
  final List<_ChatMsg> _history = [];
  int _turnIndex = 0;
  StoryOption? _picked;
  int _phase = 0; // 0=chat, 1=mic coach, 2=complete

  // Mic coach state
  bool _listening = false;
  String _transcript = '';
  String? _micError;
  bool _usedMicSuccess = false;

  @override
  void initState() {
    super.initState();
    final first = widget.story.turns.first;
    _history.add(_ChatMsg(fromNpc: true, en: first.npcEn, ar: first.npcAr));
    widget.speechRecService.setCallbacks(
      onTranscript: (text) {
        if (!mounted) return;
        setState(() => _transcript = text);
      },
      onDone: () {
        if (!mounted) return;
        setState(() => _listening = false);
      },
    );
  }

  @override
  void dispose() {
    widget.speechRecService.stopListening();
    widget.speechService.stop();
    super.dispose();
  }

  void _pickReply(StoryOption opt) {
    HapticFeedback.lightImpact();
    setState(() => _picked = opt);
    if (widget.playerRepository.profile.soundEffectsEnabled) {
      widget.speechService.playSfx(opt.ok ? 'success' : 'wrong');
    }
    if (opt.ok) {
      widget.speechService.speak(opt.en);
    }
  }

  void _advanceTurn() {
    final opt = _picked;
    if (opt == null || !opt.ok) return;
    setState(() {
      _history.add(_ChatMsg(fromNpc: false, en: opt.en, ar: opt.ar));
      _picked = null;
      if (_turnIndex + 1 < widget.story.turns.length) {
        _turnIndex++;
        final next = widget.story.turns[_turnIndex];
        _history.add(_ChatMsg(fromNpc: true, en: next.npcEn, ar: next.npcAr));
        widget.speechService.speak(next.npcEn);
      } else {
        _phase = 1;
      }
    });
  }

  List<String> _tokenize(String s) {
    return s
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
  }

  double _computeAccuracy() {
    final target = _tokenize(widget.story.speakPrompt);
    final spoken = _tokenize(_transcript).toSet();
    if (target.isEmpty || spoken.isEmpty) return 0;
    final hits = target.where(spoken.contains).length;
    return hits / target.length;
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await widget.speechRecService.stopListening();
      if (!mounted) return;
      setState(() {
        _listening = false;
        if (_computeAccuracy() >= 0.5) {
          _usedMicSuccess = true;
        }
      });
      return;
    }
    setState(() {
      _micError = null;
      _transcript = '';
    });
    final ok = await widget.speechRecService.startListening();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _listening = false;
        _micError = 'المايكروفون متاح على جهاز iPhone بعد منح صلاحية الصوت والتعرّف على الكلام. يمكنك القراءة بصوت عالٍ ثم الضغط على «أكملت القصة».';
      });
      return;
    }
    setState(() => _listening = true);
  }

  Future<void> _finishStory() async {
    await widget.speechRecService.stopListening();
    final acc = _computeAccuracy();
    final micPassed = _usedMicSuccess || acc >= 0.5;
    await widget.playerRepository.completeStoryRoleplay(
      unitId: widget.story.unitId,
      usedMic: micPassed,
    );
    if (widget.playerRepository.profile.soundEffectsEnabled) {
      await widget.speechService.playSfx('stamp');
    }
    if (!mounted) return;
    setState(() {
      _usedMicSuccess = micPassed;
      _phase = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.story.titleEn, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text(widget.story.titleAr, style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted)),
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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: switch (_phase) {
                  0 => _buildChat(accent),
                  1 => _buildMicCoach(accent),
                  _ => _buildComplete(accent),
                },
              ),
            ),
          ),
          if (_phase == 2) const ConfettiOverlay(),
        ],
      ),
    );
  }

  Widget _buildChat(Color accent) {
    final currentTurn = widget.story.turns[_turnIndex];
    final showAr = widget.playerRepository.profile.showArabicHelp;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        // Progress indicator
        LinearProgressIndicator(
          value: (_turnIndex + 0.5) / (widget.story.turns.length + 1),
          minHeight: 7,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: const Color(0xFFCBD5E1),
          valueColor: AlwaysStoppedAnimation(accent),
        ),
        const SizedBox(height: 14),
        // Chat bubbles
        ..._history.map((m) {
          return Align(
            alignment: m.fromNpc ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              constraints: const BoxConstraints(maxWidth: 360),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: m.fromNpc ? Colors.white : accent,
                borderRadius: BorderRadius.circular(20),
                border: m.fromNpc ? Border.all(color: VentureTheme.border) : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (m.fromNpc)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        widget.story.npcName,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: accent),
                      ),
                    ),
                  Text(
                    m.en,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: m.fromNpc ? VentureTheme.ink : Colors.white,
                    ),
                  ),
                  if (showAr)
                    Text(
                      m.ar,
                      style: TextStyle(
                        fontSize: 12,
                        color: m.fromNpc ? VentureTheme.inkMuted : Colors.white70,
                      ),
                    ),
                  if (m.fromNpc) ...[
                    const SizedBox(height: 8),
                    SpeakButton(
                      text: m.en,
                      speechService: widget.speechService,
                      label: 'Listen',
                      color: accent,
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        Text(
          showAr ? 'اختر ردّك في الحوار:' : 'Choose your reply:',
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: VentureTheme.inkMuted),
        ),
        const SizedBox(height: 8),
        ...currentTurn.options.map((opt) {
          final isPicked = _picked == opt;
          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Material(
              color: !isPicked
                  ? Colors.white
                  : (opt.ok ? VentureTheme.successSoft : VentureTheme.coralSoft),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _pickReply(opt),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: !isPicked ? VentureTheme.border : (opt.ok ? VentureTheme.success : VentureTheme.coral),
                      width: isPicked ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(opt.en, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      if (showAr) Text(opt.ar, style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted)),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (_picked != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _picked!.ok ? VentureTheme.successSoft : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _picked!.whyAr,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
          ),
          if (_picked!.ok) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _advanceTurn,
                style: ElevatedButton.styleFrom(backgroundColor: accent),
                icon: Icon(_turnIndex + 1 < widget.story.turns.length ? Icons.arrow_forward_rounded : Icons.mic_rounded),
                label: Text(
                  _turnIndex + 1 < widget.story.turns.length
                      ? 'متابعة الحوار'
                      : 'الآن تحدّث بصوتك مع المايك! 🎙️',
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildMicCoach(Color accent) {
    final targetWords = widget.story.speakPrompt.split(' ');
    final spokenSet = _tokenize(_transcript).toSet();
    final accuracy = (_computeAccuracy() * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Center(
          child: CharacterAvatar(
            name: 'Coach',
            icon: Icons.mic_rounded,
            color: _listening ? VentureTheme.coral : accent,
            size: 76,
            mood: accuracy >= 60 ? AvatarMood.excited : AvatarMood.happy,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          widget.story.speakPromptAr,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: VentureTheme.inkMuted),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Column(
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: targetWords.map((w) {
                  final clean = w.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
                  final hit = spokenSet.contains(clean);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: hit ? VentureTheme.successSoft : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      w,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: hit ? const Color(0xFF166534) : VentureTheme.ink,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              SpeakButton(
                text: widget.story.speakPrompt,
                speechService: widget.speechService,
                label: 'Hear Model Voice',
                color: accent,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 58,
          child: ElevatedButton.icon(
            onPressed: _toggleMic,
            style: ElevatedButton.styleFrom(
              backgroundColor: _listening ? VentureTheme.coral : accent,
            ),
            icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, size: 26),
            label: Text(
              _listening ? 'جارٍ الاستماع... اضغط للتوقف' : 'اضغط وتحدّث بالمايكروفون 🎙️',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        if (_transcript.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: accuracy >= 50 ? VentureTheme.successSoft : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  'دقّة النطق: $accuracy%',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text('سمعتك تقول: "$_transcript"', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5)),
              ],
            ),
          ),
        ],
        if (_micError != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: VentureTheme.amberSoft, borderRadius: BorderRadius.circular(14)),
            child: Text(_micError!, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _finishStory,
            icon: const Icon(Icons.verified_rounded),
            label: Text(accuracy >= 50 ? 'استلم نجمة القصة + شارة الصوت!' : 'أكملت القصة — استلم النجمة 📖'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComplete(Color accent) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
      children: [
        Center(child: Text(_usedMicSuccess ? '🎙️' : '📖', style: const TextStyle(fontSize: 64))),
        const SizedBox(height: 10),
        Text(
          _usedMicSuccess ? 'Story + Voice Star!' : 'Story Star Earned!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: accent),
        ),
        const SizedBox(height: 6),
        Text(
          _usedMicSuccess
              ? 'أداء صوتي رائع! حصلت على شارة Voice Star و Storyteller.'
              : 'أتممت المحادثة التفاعلية للوحدة ${widget.story.unitId} بنجاح!',
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 14, color: VentureTheme.inkMuted),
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

class _ChatMsg {
  const _ChatMsg({required this.fromNpc, required this.en, required this.ar});
  final bool fromNpc;
  final String en;
  final String ar;
}
