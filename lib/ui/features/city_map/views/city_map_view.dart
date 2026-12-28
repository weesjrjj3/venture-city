import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../domain/models/city_unit.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/character_avatar.dart';
import '../../../core/widgets/city_scene_banner.dart';
import '../../../core/widgets/confetti_overlay.dart';

class CityMapView extends StatefulWidget {
  const CityMapView({
    super.key,
    required this.units,
    required this.playerRepo,
    required this.speechService,
    required this.onOpenUnit,
    required this.onOpenGrammarLab,
    required this.onOpenStoryRoleplay,
    required this.onOpenBossArena,
    required this.onOpenQuickMix,
  });

  final List<CityUnit> units;
  final PlayerRepository playerRepo;
  final SpeechService speechService;
  final void Function(CityUnit unit) onOpenUnit;
  final void Function(CityUnit unit) onOpenGrammarLab;
  final void Function(CityUnit unit) onOpenStoryRoleplay;
  final VoidCallback onOpenBossArena;
  final VoidCallback onOpenQuickMix;

  @override
  State<CityMapView> createState() => _CityMapViewState();
}

class _CityMapViewState extends State<CityMapView> {
  bool _showChestConfetti = false;

  void _openUnitHub(BuildContext context, CityUnit unit) {
    final p = widget.playerRepo.profile;
    final accent = Color(unit.colorValue);
    final grammarDone = p.masteredGrammarUnitIds.contains(unit.id);
    final simDone = p.completedUnitIds.contains(unit.id);
    final storyDone = p.masteredStoryUnitIds.contains(unit.id);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: VentureTheme.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.72)]),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(resolveCityIcon(unit.iconKey), color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'UNIT ${unit.id} • ${unit.locationEn}',
                            style: TextStyle(color: accent, fontSize: 11.5, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            '${unit.titleEn} — ${unit.titleAr}',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            unit.grammarAr,
                            style: const TextStyle(fontSize: 12.5, color: VentureTheme.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Button 1: Grammar Masterclass Lab
                Material(
                  color: grammarDone ? VentureTheme.successSoft : accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      widget.onOpenGrammarLab(unit);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: grammarDone ? VentureTheme.success : accent.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            grammarDone ? Icons.star_rounded : Icons.lightbulb_rounded,
                            color: grammarDone ? VentureTheme.success : accent,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  grammarDone
                                      ? '1. مختبر القواعد (مُتقَن ⭐)'
                                      : '1. ابدأ بمختبر القواعد (شرح بصري + تركيب جمل)',
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                                ),
                                Text(
                                  unit.grammarEn,
                                  style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Button 2: Live Simulation
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      widget.onOpenUnit(unit);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: accent),
                    icon: Icon(simDone ? Icons.replay_rounded : Icons.sports_esports_rounded),
                    label: Text(
                      simDone
                          ? '2. أعد لعب المحاكاة (مكتمل 🏆)'
                          : '2. العب المحاكاة التفاعلية (+${unit.xpReward} XP)',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Button 3: Story Roleplay + Mic Coach
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      widget.onOpenStoryRoleplay(unit);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accent,
                      side: BorderSide(color: storyDone ? VentureTheme.success : accent, width: 1.6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    icon: Icon(storyDone ? Icons.verified_rounded : Icons.mic_rounded),
                    label: Text(
                      storyDone
                          ? '3. قصة وحوار + المايك (مُتقَن 📖)'
                          : '3. قصة وحوار + مدرّب النطق 🎙️',
                      style: const TextStyle(fontWeight: FontWeight.w800),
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

  @override
  Widget build(BuildContext context) {
    final profile = widget.playerRepo.profile;
    final showAr = profile.showArabicHelp;
    final palette = VentureTheme.paletteById(profile.selectedTheme);
    final weakUnits = widget.units.where((u) => profile.weakUnitIds.contains(u.id)).toList();

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // Atmospheric Skyline Hero Banner
            CitySceneBanner(
              primary: palette.primary,
              secondary: palette.secondary,
              child: Row(
                children: [
                  CharacterAvatar(
                    name: 'Guide',
                    icon: profile.allUnitsCompleted
                        ? Icons.emoji_events_rounded
                        : Icons.explore_rounded,
                    color: VentureTheme.amber,
                    size: 56,
                    mood: profile.hasIdCard ? AvatarMood.excited : AvatarMood.happy,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.hasIdCard
                              ? 'Welcome back, ${profile.displayName}!'
                              : 'Welcome to Venture City!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '⭐ ${profile.totalStars}/30 stars  •  🔥 ${profile.streakDays}d streak  •  Lv.${profile.level}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.94),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 9),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: profile.totalStars / 30.0,
                            minHeight: 7,
                            backgroundColor: Colors.white.withValues(alpha: 0.25),
                            valueColor: const AlwaysStoppedAnimation(VentureTheme.amber),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Weak-Spot Smart Review Alert (SRS)
            if (weakUnits.isNotEmpty) ...[
              Material(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => widget.onOpenGrammarLab(weakUnits.first),
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: VentureTheme.coral.withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      children: [
                        const Text('🎯', style: TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'مراجعة ذكية لنقطة ضعف!',
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: Color(0xFF9F1239)),
                              ),
                              Text(
                                'راجع قاعدة الوحدة ${weakUnits.first.id}: ${weakUnits.first.titleAr}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF881337)),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF9F1239)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Daily Quests & Treasure Chest Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: VentureTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(
                        showAr ? 'مهام اليوم وصندوق الكنز' : 'Daily Quests',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                      ),
                      const Spacer(),
                      Text(
                        '${profile.streakDays}d Streak',
                        style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _QuestBar(
                    label: showAr ? 'أكمل درس قواعد واحد' : 'Finish 1 Grammar Lab',
                    current: profile.dailyGrammarDone.clamp(0, 1),
                    goal: 1,
                    color: const Color(0xFF2563EB),
                  ),
                  const SizedBox(height: 7),
                  _QuestBar(
                    label: showAr ? 'كوّن جملتين بالتركيب' : 'Build 2 Sentences',
                    current: profile.dailySentencesBuilt.clamp(0, 2),
                    goal: 2,
                    color: const Color(0xFF9333EA),
                  ),
                  const SizedBox(height: 7),
                  _QuestBar(
                    label: showAr ? 'العب محاكاة أو مراجعة سريعة' : 'Play 1 Mission or Review',
                    current: profile.dailyMissionsDone.clamp(0, 1),
                    goal: 1,
                    color: const Color(0xFF16A34A),
                  ),
                  if (profile.allDailyQuestsDone && !profile.dailyChestClaimed) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final ok = await widget.playerRepo.claimDailyChest();
                          if (ok) {
                            if (profile.soundEffectsEnabled) {
                              await widget.speechService.playSfx('chest');
                            }
                            if (!mounted) return;
                            setState(() => _showChestConfetti = true);
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: VentureTheme.amber),
                        icon: const Icon(Icons.card_giftcard_rounded),
                        label: const Text('افتح صندوق الكنز اليومي (+100 XP • +80 عملة)!'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Quick Mix Card
            Material(
              color: VentureTheme.amberSoft,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: widget.onOpenQuickMix,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: VentureTheme.amber.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.flash_on_rounded, color: Color(0xFFB45309), size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          showAr
                              ? 'تحدي سريع (Quick Mix): 5 أسئلة عشوائية لمكافأة فورية'
                              : 'Quick Mix: 5 random questions for instant XP',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF78350F)),
                        ),
                      ),
                      const Icon(Icons.play_arrow_rounded, color: Color(0xFF92400E)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Speed Boss Arena Card (3 Hearts + Countdown!)
            Material(
              color: const Color(0xFFFFF1F2),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: widget.onOpenBossArena,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE11D48).withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      const Text('⚔️', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          showAr
                              ? 'حلبة السرعة والقلوب (3 ❤️) — أعلى رقم: ${profile.bestArenaScore}'
                              : 'Speed Boss Arena (3 ❤️) — Best: ${profile.bestArenaScore}',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: Color(0xFF9F1239)),
                        ),
                      ),
                      const Icon(Icons.play_arrow_rounded, color: Color(0xFF9F1239)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      const Text('City Map', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                      if (showAr)
                        const Text('خريطة المدينة', style: TextStyle(fontSize: 13, color: VentureTheme.inkMuted)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: VentureTheme.successSoft, borderRadius: BorderRadius.circular(14)),
                  child: Text(
                    '${widget.units.length} Playable',
                    style: const TextStyle(color: VentureTheme.success, fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _CityRoadPainter(count: widget.units.length))),
                Column(
                  children: List.generate(widget.units.length, (i) {
                    final unit = widget.units[i];
                    final grammarStar = profile.masteredGrammarUnitIds.contains(unit.id);
                    final simStar = profile.completedUnitIds.contains(unit.id);
                    final storyStar = profile.masteredStoryUnitIds.contains(unit.id);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Align(
                        alignment: i.isOdd ? Alignment.centerRight : Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: 0.91,
                          child: _UnitMapCard(
                            unit: unit,
                            grammarStar: grammarStar,
                            simStar: simStar,
                            storyStar: storyStar,
                            showArabic: showAr,
                            onTap: () => _openUnitHub(context, unit),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ],
        ),
        if (_showChestConfetti) const ConfettiOverlay(),
      ],
    );
  }
}

class _QuestBar extends StatelessWidget {
  const _QuestBar({
    required this.label,
    required this.current,
    required this.goal,
    required this.color,
  });

  final String label;
  final int current;
  final int goal;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final done = current >= goal;
    return Row(
      children: [
        Icon(
          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: done ? VentureTheme.success : const Color(0xFF94A3B8),
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ),
                  Text('$current/$goal', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: done ? VentureTheme.success : color)),
                ],
              ),
              const SizedBox(height: 3),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (current / goal).clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: AlwaysStoppedAnimation(done ? VentureTheme.success : color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UnitMapCard extends StatelessWidget {
  const _UnitMapCard({
    required this.unit,
    required this.grammarStar,
    required this.simStar,
    required this.storyStar,
    required this.showArabic,
    required this.onTap,
  });

  final CityUnit unit;
  final bool grammarStar;
  final bool simStar;
  final bool storyStar;
  final bool showArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Color(unit.colorValue);
    final allDone = grammarStar && simStar && storyStar;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 3,
      shadowColor: accent.withValues(alpha: 0.18),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: allDone ? VentureTheme.success : accent.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: allDone
                        ? [VentureTheme.success, const Color(0xFF22C55E)]
                        : [accent, accent.withValues(alpha: 0.72)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  allDone ? Icons.verified_rounded : resolveCityIcon(unit.iconKey),
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'UNIT ${unit.id}',
                          style: TextStyle(color: allDone ? VentureTheme.success : accent, fontSize: 11, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.star_rounded, size: 15, color: grammarStar ? VentureTheme.amber : const Color(0xFFCBD5E1)),
                        Icon(Icons.emoji_events_rounded, size: 15, color: simStar ? VentureTheme.success : const Color(0xFFCBD5E1)),
                        Icon(Icons.mic_rounded, size: 14, color: storyStar ? const Color(0xFF7C3AED) : const Color(0xFFCBD5E1)),
                      ],
                    ),
                    Text(
                      unit.locationEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      showArabic ? '${unit.titleEn} • ${unit.titleAr}' : unit.titleEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: VentureTheme.inkMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_circle_fill_rounded, color: allDone ? VentureTheme.success : accent, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _CityRoadPainter extends CustomPainter {
  const _CityRoadPainter({required this.count});
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;
    final paint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final step = size.height / count;
    final path = Path();
    for (int i = 0; i < count; i++) {
      final x = i.isOdd ? size.width * 0.6 : size.width * 0.4;
      final y = step * i + step * 0.5;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevX = (i - 1).isOdd ? size.width * 0.6 : size.width * 0.4;
        final prevY = step * (i - 1) + step * 0.5;
        final midY = (prevY + y) / 2;
        path.cubicTo(prevX, midY, x, midY, x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CityRoadPainter oldDelegate) =>
      oldDelegate.count != count;
}
