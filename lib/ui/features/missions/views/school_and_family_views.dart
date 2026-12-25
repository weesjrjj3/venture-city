import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/character_avatar.dart';
import '../../../core/widgets/mission_complete_card.dart';
import '../../../core/widgets/speak_button.dart';

class Unit2SchoolView extends StatefulWidget {
  const Unit2SchoolView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<Unit2SchoolView> createState() => _Unit2SchoolViewState();
}

class _Unit2SchoolViewState extends State<Unit2SchoolView> {
  Map<String, dynamic>? _data;
  final Set<String> _packed = {};
  int _phase = 0; // 0=pack, 1=quiz, 2=done
  int _qIndex = 0;
  int? _picked;
  String? _packFeedback;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadAllUnitsMissions().then((all) {
      if (!mounted) return;
      setState(() => _data = all['unit2'] as Map<String, dynamic>);
    });
  }

  void _toggleItem(Map<String, dynamic> item) {
    final id = item['id'] as String;
    final requiredIds = (_data!['requiredItems'] as List<dynamic>).cast<String>();
    HapticFeedback.lightImpact();
    setState(() {
      if (requiredIds.contains(id)) {
        _packed.add(id);
        _packFeedback = 'Packed ${item['en']}! Keep going.';
      } else {
        _packFeedback = 'Oops! You don\'t need ${item['en']} for English class 😄';
      }
    });
  }

  Future<void> _nextQuestion() async {
    final qs = _data!['questions'] as List<dynamic>;
    if (_qIndex + 1 < qs.length) {
      setState(() {
        _qIndex++;
        _picked = null;
      });
    } else {
      await widget.playerRepository.completeUnitGeneric(
        unitId: 2,
        xpReward: 150,
        coinReward: 60,
        badgeName: 'Honor Student',
      );
      if (!mounted) return;
      setState(() => _phase = 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF2563EB);
    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Bright Academy', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                  showAr ? 'الوحدة 2 • في المدرسة' : 'Unit 2 • At School',
                  style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                ),
              ],
            ),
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
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFEFF6FF), VentureTheme.bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: _data == null
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: _phase == 0
                          ? _buildPack(showAr, accent)
                          : _phase == 1
                              ? _buildQuiz(showAr, accent)
                              : MissionCompleteView(
                                  emoji: '🎓',
                                  titleEn: 'Ready for Class!',
                                  subtitleEn: 'You packed your bag and aced classroom English!',
                                  subtitleAr: 'جهزت حقيبتك وأتقنت لغة الصف الدراسي!',
                                  xpReward: 150,
                                  coinReward: 60,
                                  badgeName: 'Honor Student',
                                  accentColor: accent,
                                  showArabic: showAr,
                                  onDone: () => Navigator.of(context).pop(),
                                ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildPack(bool showAr, Color accent) {
    final items = (_data!['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    final requiredIds = (_data!['requiredItems'] as List<dynamic>).cast<String>();
    final allPacked = requiredIds.every(_packed.contains);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: VentureTheme.border),
          ),
          child: Row(
            children: [
              const CharacterAvatar(name: 'Nadia', icon: Icons.school_rounded, color: Color(0xFF2563EB)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      showAr
                          ? 'جهّز حقيبة الصف: كتاب، دفتر، قلم رصاص، وقاموس!'
                          : 'Pack 4 items: Textbook, Notebook, Pencil & Dictionary!',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_packed.length}/${requiredIds.length} packed',
                      style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_packFeedback != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(_packFeedback!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ],
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.5,
          children: items.map((item) {
            final id = item['id'] as String;
            final packed = _packed.contains(id);
            return Material(
              color: packed ? VentureTheme.successSoft : Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: packed ? null : () => _toggleItem(item),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: packed ? VentureTheme.success : VentureTheme.border,
                      width: packed ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        packed ? Icons.check_circle_rounded : resolveCityIcon(item['icon'] as String),
                        color: packed ? VentureTheme.success : accent,
                        size: 30,
                      ),
                      const SizedBox(height: 6),
                      Text(item['en'] as String, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      if (showAr)
                        Text(item['ar'] as String, style: const TextStyle(fontSize: 11, color: VentureTheme.inkMuted)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        if (allPacked)
          ElevatedButton.icon(
            onPressed: () => setState(() => _phase = 1),
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(showAr ? 'الدخول إلى الفصل!' : 'Enter Classroom'),
          ),
      ],
    );
  }

  Widget _buildQuiz(bool showAr, Color accent) {
    final qs = (_data!['questions'] as List<dynamic>).cast<Map<String, dynamic>>();
    final q = qs[_qIndex];
    final opts = (q['options'] as List<dynamic>).cast<String>();
    final correct = q['correctIndex'] as int;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text('Question ${_qIndex + 1}/${qs.length}', style: TextStyle(color: accent, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: VentureTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(q['promptEn'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              if (showAr) ...[
                const SizedBox(height: 4),
                Text(q['promptAr'] as String, style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
              ],
              const SizedBox(height: 10),
              SpeakButton(text: q['promptEn'] as String, speechService: widget.speechService, label: 'Listen', color: accent),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(opts.length, (i) {
          final isPicked = _picked == i;
          final isRight = i == correct;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: !isPicked ? Colors.white : (isRight ? VentureTheme.successSoft : VentureTheme.coralSoft),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _picked = i);
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: !isPicked ? VentureTheme.border : (isRight ? VentureTheme.success : VentureTheme.coral),
                      width: isPicked ? 2 : 1,
                    ),
                  ),
                  child: Text(opts[i], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                ),
              ),
            ),
          );
        }),
        if (_picked != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _picked == correct ? VentureTheme.successSoft : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(showAr ? '${q['tipEn']} — ${q['tipAr']}' : q['tipEn'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          if (_picked == correct) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _nextQuestion,
              style: ElevatedButton.styleFrom(backgroundColor: accent),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(_qIndex + 1 < qs.length ? 'Next' : 'Finish Mission'),
            ),
          ],
        ],
      ],
    );
  }
}

class Unit3FamilyView extends StatefulWidget {
  const Unit3FamilyView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<Unit3FamilyView> createState() => _Unit3FamilyViewState();
}

class _Unit3FamilyViewState extends State<Unit3FamilyView> {
  Map<String, dynamic>? _data;
  int _qIndex = 0;
  int? _picked;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadAllUnitsMissions().then((all) {
      if (!mounted) return;
      setState(() => _data = all['unit3'] as Map<String, dynamic>);
    });
  }

  Future<void> _next() async {
    final qs = _data!['questions'] as List<dynamic>;
    if (_qIndex + 1 < qs.length) {
      setState(() {
        _qIndex++;
        _picked = null;
      });
    } else {
      await widget.playerRepository.completeUnitGeneric(
        unitId: 3,
        xpReward: 160,
        coinReward: 65,
        badgeName: 'Family Host',
      );
      if (!mounted) return;
      setState(() => _done = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF9333EA);
    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Oakwood Park', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                  showAr ? 'الوحدة 3 • الأصدقاء والعائلة' : 'Unit 3 • Friends & Family',
                  style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                ),
              ],
            ),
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
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFAF5FF), VentureTheme.bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: _data == null
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: _done
                          ? MissionCompleteView(
                              emoji: '👨‍👩‍👧‍👦',
                              titleEn: 'Album Complete!',
                              subtitleEn: 'You mastered my, his, her, our, and their!',
                              subtitleAr: 'أتممت ألبوم العائلة وأتقنت صفات الملكية!',
                              xpReward: 160,
                              coinReward: 65,
                              badgeName: 'Family Host',
                              accentColor: accent,
                              showArabic: showAr,
                              onDone: () => Navigator.of(context).pop(),
                            )
                          : _buildAlbumStep(showAr, accent),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildAlbumStep(bool showAr, Color accent) {
    final qs = (_data!['questions'] as List<dynamic>).cast<Map<String, dynamic>>();
    final q = qs[_qIndex];
    final opts = (q['options'] as List<dynamic>).cast<String>();
    final correct = q['correctIndex'] as int;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        LinearProgressIndicator(
          value: (_qIndex + 1) / qs.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: const Color(0xFFE9D5FF),
          valueColor: AlwaysStoppedAnimation(accent),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accent.withValues(alpha: 0.35), width: 2),
          ),
          child: Column(
            children: [
              CharacterAvatar(name: 'Layla', icon: Icons.groups_rounded, color: accent, size: 64),
              const SizedBox(height: 10),
              Text(
                'Photo ${_qIndex + 1} of ${qs.length}',
                style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                q['promptEn'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              if (showAr) ...[
                const SizedBox(height: 4),
                Text(q['promptAr'] as String, textAlign: TextAlign.center, style: const TextStyle(color: VentureTheme.inkMuted)),
              ],
              const SizedBox(height: 12),
              SpeakButton(text: q['promptEn'] as String, speechService: widget.speechService, label: 'Listen', color: accent),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: List.generate(opts.length, (i) {
            final isPicked = _picked == i;
            final isRight = i == correct;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < opts.length - 1 ? 8 : 0),
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    setState(() => _picked = i);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !isPicked ? Colors.white : (isRight ? VentureTheme.success : VentureTheme.coral),
                    foregroundColor: !isPicked ? VentureTheme.ink : Colors.white,
                    side: BorderSide(color: !isPicked ? VentureTheme.border : Colors.transparent),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(opts[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                ),
              ),
            );
          }),
        ),
        if (_picked != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _picked == correct ? VentureTheme.successSoft : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              showAr ? '${q['tipEn']} — ${q['tipAr']}' : q['tipEn'] as String,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          if (_picked == correct) ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _next,
              style: ElevatedButton.styleFrom(backgroundColor: accent),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(_qIndex + 1 < qs.length ? 'Next Photo' : 'Finish Album'),
            ),
          ],
        ],
      ],
    );
  }
}
