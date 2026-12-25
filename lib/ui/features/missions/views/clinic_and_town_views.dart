import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/character_avatar.dart';
import '../../../core/widgets/mission_complete_card.dart';
import '../../../core/widgets/speak_button.dart';

class Unit4ClinicView extends StatefulWidget {
  const Unit4ClinicView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<Unit4ClinicView> createState() => _Unit4ClinicViewState();
}

class _Unit4ClinicViewState extends State<Unit4ClinicView> {
  Map<String, dynamic>? _data;
  int _index = 0;
  int? _pickedRemedy;
  int? _pickedGrammar;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadAllUnitsMissions().then((all) {
      if (!mounted) return;
      setState(() => _data = all['unit4'] as Map<String, dynamic>);
    });
  }

  Future<void> _nextCase() async {
    final cases = _data!['cases'] as List<dynamic>;
    if (_index + 1 < cases.length) {
      setState(() {
        _index++;
        _pickedRemedy = null;
        _pickedGrammar = null;
      });
    } else {
      await widget.playerRepository.completeUnitGeneric(
        unitId: 4,
        xpReward: 170,
        coinReward: 70,
        badgeName: 'Clinic Helper',
      );
      if (!mounted) return;
      setState(() => _done = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFDC2626);
    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('City Clinic', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                  showAr ? 'الوحدة 4 • الصحة والعيادة' : 'Unit 4 • Health',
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
                colors: [Color(0xFFFEF2F2), VentureTheme.bgBottom],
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
                              emoji: '🩺',
                              titleEn: 'All Patients Helped!',
                              subtitleEn: 'You practiced symptoms and have / has!',
                              subtitleAr: 'ساعدت جميع المرضى وأتقنت have / has!',
                              xpReward: 170,
                              coinReward: 70,
                              badgeName: 'Clinic Helper',
                              accentColor: accent,
                              showArabic: showAr,
                              onDone: () => Navigator.of(context).pop(),
                            )
                          : _buildCase(showAr, accent),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildCase(bool showAr, Color accent) {
    final cases = (_data!['cases'] as List<dynamic>).cast<Map<String, dynamic>>();
    final c = cases[_index];
    final remedies = (c['remedies'] as List<dynamic>).cast<String>();
    final gOpts = (c['grammarOptions'] as List<dynamic>).cast<String>();
    final gCorrect = c['grammarCorrect'] as int;
    final remedyOk = _pickedRemedy == (c['correctIndex'] as int);
    final grammarOk = _pickedGrammar == gCorrect;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text('Patient ${_index + 1}/${cases.length}', style: TextStyle(color: accent, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: VentureTheme.border),
          ),
          child: Row(
            children: [
              CharacterAvatar(
                name: c['patient'] as String,
                icon: resolveCityIcon(c['icon'] as String),
                color: accent,
                mood: remedyOk && grammarOk ? AvatarMood.happy : AvatarMood.thinking,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c['patient'] as String, style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 12)),
                    Text(c['symptomEn'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    if (showAr) Text(c['symptomAr'] as String, style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
                    const SizedBox(height: 8),
                    SpeakButton(text: c['symptomEn'] as String, speechService: widget.speechService, label: 'Listen', color: accent),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(showAr ? '1) اختر النصيحة الصحية المناسبة:' : '1) Choose the best care advice:', style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        ...List.generate(remedies.length, (i) {
          final isPicked = _pickedRemedy == i;
          final isRight = i == (c['correctIndex'] as int);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: !isPicked ? Colors.white : (isRight ? VentureTheme.successSoft : VentureTheme.coralSoft),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _pickedRemedy = i);
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: !isPicked ? VentureTheme.border : (isRight ? VentureTheme.success : VentureTheme.coral),
                      width: isPicked ? 2 : 1,
                    ),
                  ),
                  child: Text(remedies[i], style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 14),
        Text('2) ${c['grammarPrompt']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        Row(
          children: List.generate(gOpts.length, (i) {
            final isPicked = _pickedGrammar == i;
            final isRight = i == gCorrect;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < gOpts.length - 1 ? 8 : 0),
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    setState(() => _pickedGrammar = i);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !isPicked ? Colors.white : (isRight ? VentureTheme.success : VentureTheme.coral),
                    foregroundColor: !isPicked ? VentureTheme.ink : Colors.white,
                    side: BorderSide(color: !isPicked ? VentureTheme.border : Colors.transparent),
                  ),
                  child: Text(gOpts[i], style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            );
          }),
        ),
        if (remedyOk && grammarOk) ...[
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _nextCase,
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(_index + 1 < cases.length ? 'Next Patient' : 'Complete Clinic Shift'),
          ),
        ],
      ],
    );
  }
}

class Unit5TownView extends StatefulWidget {
  const Unit5TownView({
    super.key,
    required this.curriculumRepository,
    required this.playerRepository,
    required this.speechService,
  });

  final CurriculumRepository curriculumRepository;
  final PlayerRepository playerRepository;
  final SpeechService speechService;

  @override
  State<Unit5TownView> createState() => _Unit5TownViewState();
}

class _Unit5TownViewState extends State<Unit5TownView> {
  Map<String, dynamic>? _data;
  int _deliveryIndex = 0;
  String? _feedback;
  bool _feedbackOk = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    widget.curriculumRepository.loadAllUnitsMissions().then((all) {
      if (!mounted) return;
      setState(() => _data = all['unit5'] as Map<String, dynamic>);
    });
  }

  Future<void> _tapBuilding(Map<String, dynamic> b) async {
    final deliveries = (_data!['deliveries'] as List<dynamic>).cast<Map<String, dynamic>>();
    final target = deliveries[_deliveryIndex]['targetId'] as String;
    HapticFeedback.lightImpact();

    if (b['id'] == target) {
      if (_deliveryIndex + 1 < deliveries.length) {
        setState(() {
          _feedbackOk = true;
          _feedback = 'Delivered to ${b['en']}! Next package ready.';
          _deliveryIndex++;
        });
      } else {
        await widget.playerRepository.completeUnitGeneric(
          unitId: 5,
          xpReward: 170,
          coinReward: 70,
          badgeName: 'City Courier',
        );
        if (!mounted) return;
        setState(() => _done = true);
      }
    } else {
      setState(() {
        _feedbackOk = false;
        _feedback = 'That\'s the ${b['en']}. Check the direction clue again!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF0284C7);
    return ListenableBuilder(
      listenable: widget.playerRepository,
      builder: (context, _) {
        final showAr = widget.playerRepository.profile.showArabicHelp;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Metro Square', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                  showAr ? 'الوحدة 5 • الاتجاهات في المدينة' : 'Unit 5 • Around Town',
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
                colors: [Color(0xFFF0F9FF), VentureTheme.bgBottom],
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
                              emoji: '📦',
                              titleEn: 'All Packages Delivered!',
                              subtitleEn: 'You navigated Metro Square like a pro!',
                              subtitleAr: 'سلّمت جميع الطرود وأتقنت الاتجاهات!',
                              xpReward: 170,
                              coinReward: 70,
                              badgeName: 'City Courier',
                              accentColor: accent,
                              showArabic: showAr,
                              onDone: () => Navigator.of(context).pop(),
                            )
                          : _buildMap(showAr, accent),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildMap(bool showAr, Color accent) {
    final grid = (_data!['grid'] as List<dynamic>).cast<Map<String, dynamic>>();
    final deliveries = (_data!['deliveries'] as List<dynamic>).cast<Map<String, dynamic>>();
    final clue = deliveries[_deliveryIndex];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.4), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Package ${_deliveryIndex + 1}/${deliveries.length}', style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 12)),
              const SizedBox(height: 4),
              Text(clue['clueEn'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              if (showAr) Text(clue['clueAr'] as String, style: const TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
              const SizedBox(height: 8),
              SpeakButton(text: clue['clueEn'] as String, speechService: widget.speechService, label: 'Hear Directions', color: accent),
            ],
          ),
        ),
        if (_feedback != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _feedbackOk ? VentureTheme.successSoft : VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(_feedback!, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.02,
          children: grid.map((b) {
            final col = Color(int.parse(b['colorHex'] as String));
            final isPlayer = b['id'] == 'square';
            return Material(
              color: isPlayer ? col.withValues(alpha: 0.14) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: isPlayer ? null : () => _tapBuilding(b),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isPlayer ? col : VentureTheme.border,
                      width: isPlayer ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(resolveCityIcon(b['icon'] as String), color: col, size: 30),
                      const SizedBox(height: 5),
                      Text(
                        b['en'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                      if (showAr)
                        Text(
                          b['ar'] as String,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, color: VentureTheme.inkMuted),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
