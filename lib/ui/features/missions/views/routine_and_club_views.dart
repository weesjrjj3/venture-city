import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/mission_complete_card.dart';
import '../../../core/widgets/speak_button.dart';

class Unit9DailyLivingView extends StatefulWidget {
  const Unit9DailyLivingView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<Unit9DailyLivingView> createState() => _Unit9DailyLivingViewState();
}

class _Unit9DailyLivingViewState extends State<Unit9DailyLivingView> {
  Map<String, dynamic>? _data;
  final List<String> _chosenOrder = [];
  int _phase = 0; // 0=order, 1=quiz, 2=done
  int _qIndex = 0;
  int? _picked;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadAllUnitsMissions().then((all) {
      if (!mounted) return;
      setState(() => _data = all['unit9'] as Map<String, dynamic>);
    });
  }

  void _pickRoutineStep(String id) {
    final steps = (_data!['steps'] as List<dynamic>).cast<Map<String, dynamic>>();
    final expectedId = steps[_chosenOrder.length]['id'] as String;
    HapticFeedback.lightImpact();

    if (id == expectedId) {
      setState(() {
        _chosenOrder.add(id);
        _feedback = 'Great order!';
      });
    } else {
      setState(() {
        _feedback = 'Try what comes earlier in the morning!';
      });
    }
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
        unitId: 9,
        xpReward: 180,
        coinReward: 75,
        badgeName: 'Morning Star',
      );
      if (!mounted) return;
      setState(() => _phase = 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF4F46E5);
    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Sunrise Apartment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                  showAr ? 'الوحدة 9 • الحياة اليومية' : 'Unit 9 • Daily Living',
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
                colors: [Color(0xFFEEF2FF), VentureTheme.bgBottom],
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
                          ? _buildOrder(showAr, accent)
                          : _phase == 1
                              ? _buildQuiz(showAr, accent)
                              : MissionCompleteView(
                                  emoji: '🌅',
                                  titleEn: 'Routine Mastered!',
                                  subtitleEn: 'You organized the morning and nailed present continuous!',
                                  subtitleAr: 'رتبت الروتين الصباحي وأتقنت المضارع المستمر!',
                                  xpReward: 180,
                                  coinReward: 75,
                                  badgeName: 'Morning Star',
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

  Widget _buildOrder(bool showAr, Color accent) {
    final steps = (_data!['steps'] as List<dynamic>).cast<Map<String, dynamic>>();
    final shuffled = [steps[2], steps[0], steps[3], steps[1]];
    final allDone = _chosenOrder.length == steps.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          showAr ? 'رتّب الروتين الصباحي بالترتيب الصحيح (1 → 4):' : 'Tap the morning routine in order (1 → 4):',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        if (_feedback != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: VentureTheme.amberSoft, borderRadius: BorderRadius.circular(14)),
            child: Text(_feedback!, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
        const SizedBox(height: 12),
        ...shuffled.map((s) {
          final id = s['id'] as String;
          final pos = _chosenOrder.indexOf(id);
          final picked = pos != -1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: picked ? VentureTheme.successSoft : Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: picked || allDone ? null : () => _pickRoutineStep(id),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: picked ? VentureTheme.success : VentureTheme.border, width: picked ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: picked ? VentureTheme.success : accent.withValues(alpha: 0.14),
                        child: picked
                            ? Text('${pos + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))
                            : Icon(resolveCityIcon(s['icon'] as String), color: accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s['en'] as String, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                            if (showAr) Text(s['ar'] as String, style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted)),
                          ],
                        ),
                      ),
                      SpeakButton(text: s['en'] as String, speechService: widget.speechService, compact: true, color: accent),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (allDone) ...[
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => setState(() => _phase = 1),
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(showAr ? 'تحدي المضارع المستمر' : 'Live Action Check'),
          ),
        ],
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
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: VentureTheme.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(q['promptEn'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              if (showAr) Text(q['promptAr'] as String, style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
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
                onTap: () => setState(() => _picked = i),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: !isPicked ? VentureTheme.border : (isRight ? VentureTheme.success : VentureTheme.coral), width: isPicked ? 2 : 1),
                  ),
                  child: Text(opts[i], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                ),
              ),
            ),
          );
        }),
        if (_picked == correct) ...[
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _nextQuestion,
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(_qIndex + 1 < qs.length ? 'Next' : 'Finish Routine'),
          ),
        ],
      ],
    );
  }
}

class Unit10ClubView extends StatefulWidget {
  const Unit10ClubView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<Unit10ClubView> createState() => _Unit10ClubViewState();
}

class _Unit10ClubViewState extends State<Unit10ClubView> {
  Map<String, dynamic>? _data;
  String? _selectedClass;
  int _phase = 0; // 0=pick class, 1=quiz, 2=done
  int _qIndex = 0;
  int? _picked;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadAllUnitsMissions().then((all) {
      if (!mounted) return;
      setState(() => _data = all['unit10'] as Map<String, dynamic>);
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
        unitId: 10,
        xpReward: 180,
        coinReward: 80,
        badgeName: 'Club Member',
        selectedHobbyClass: _selectedClass,
      );
      if (!mounted) return;
      setState(() => _phase = 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFDB2777);
    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Community Club', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                  showAr ? 'الوحدة 10 • وقت الفراغ والهوايات' : 'Unit 10 • Free Time',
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
                colors: [Color(0xFFFDF2F8), VentureTheme.bgBottom],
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
                          ? _buildBoard(showAr, accent)
                          : _phase == 1
                              ? _buildQuiz(showAr, accent)
                              : MissionCompleteView(
                                  emoji: '🎸',
                                  titleEn: 'Hobby Pass Ready!',
                                  subtitleEn: 'You joined ${_selectedClass ?? 'a class'} and finished Unit 10!',
                                  subtitleAr: 'سجلت في ${_selectedClass ?? 'النادي'} وأنهيت الوحدة 10!',
                                  xpReward: 180,
                                  coinReward: 80,
                                  badgeName: 'Club Member',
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

  Widget _buildBoard(bool showAr, Color accent) {
    final classes = (_data!['classes'] as List<dynamic>).cast<Map<String, dynamic>>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          showAr ? 'اختر حصة مسائية لهوايتك:' : 'Pick an Evening Class for Your Week:',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        ...classes.map((c) {
          final col = Color(int.parse(c['colorHex'] as String));
          final selected = _selectedClass == c['en'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: selected ? col.withValues(alpha: 0.12) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.speechService.speak('I like to join ${c['en']} on ${c['dayTime']}.');
                  setState(() => _selectedClass = c['en'] as String);
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: selected ? col : VentureTheme.border, width: selected ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: col.withValues(alpha: 0.14),
                        child: Icon(resolveCityIcon(c['icon'] as String), color: col),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c['en'] as String, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            if (showAr) Text(c['ar'] as String, style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted)),
                            Text(c['dayTime'] as String, style: TextStyle(fontSize: 12, color: col, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      if (selected) Icon(Icons.check_circle_rounded, color: col),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _selectedClass == null ? null : () => setState(() => _phase = 1),
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(showAr ? 'متابعة التسجيل' : 'Continue Signup'),
          ),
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
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: VentureTheme.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(q['promptEn'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              if (showAr) Text(q['promptAr'] as String, style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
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
                onTap: () => setState(() => _picked = i),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: !isPicked ? VentureTheme.border : (isRight ? VentureTheme.success : VentureTheme.coral), width: isPicked ? 2 : 1),
                  ),
                  child: Text(opts[i], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                ),
              ),
            ),
          );
        }),
        if (_picked == correct) ...[
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _nextQuestion,
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.verified_rounded),
            label: Text(_qIndex + 1 < qs.length ? 'Next' : 'Claim Hobby Pass'),
          ),
        ],
      ],
    );
  }
}
