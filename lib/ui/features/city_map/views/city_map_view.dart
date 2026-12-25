import 'package:material_ui/material_ui.dart';
import '../../../../data/repositories/player_repository.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../domain/models/city_unit.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/character_avatar.dart';

class CityMapView extends StatelessWidget {
  const CityMapView({
    super.key,
    required this.units,
    required this.playerRepo,
    required this.speechService,
    required this.onOpenUnit,
    required this.onOpenQuickMix,
  });

  final List<CityUnit> units;
  final PlayerRepository playerRepo;
  final SpeechService speechService;
  final void Function(CityUnit unit) onOpenUnit;
  final VoidCallback onOpenQuickMix;

  @override
  Widget build(BuildContext context) {
    final profile = playerRepo.profile;
    final showAr = profile.showArabicHelp;
    final palette = VentureTheme.paletteById(profile.selectedTheme);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Hero Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [palette.primary, palette.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: palette.primary.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              CharacterAvatar(
                name: 'Guide',
                icon: profile.allUnitsCompleted
                    ? Icons.emoji_events_rounded
                    : Icons.explore_rounded,
                color: VentureTheme.amber,
                size: 58,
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
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      showAr
                          ? (profile.allUnitsCompleted
                              ? 'أسطوري! أكملت جميع الوحدات الـ 10 في المدينة!'
                              : 'جميع الوحدات الـ 10 جاهزة للعب! اختر أي مبنى وابدأ المهمة.')
                          : (profile.allUnitsCompleted
                              ? 'Legend! You completed all 10 Venture City missions!'
                              : 'All 10 units are playable! Tap any building to begin.'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: units.isEmpty
                            ? 0
                            : profile.completedUnitIds.length / units.length,
                        minHeight: 7,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        valueColor: const AlwaysStoppedAnimation(VentureTheme.amber),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Level ${profile.level} • ${profile.completedUnitIds.length}/${units.length} units • ${profile.badges.length} badges',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Daily Quick Mix Card
        Material(
          color: VentureTheme.amberSoft,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onOpenQuickMix,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: VentureTheme.amber.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: VentureTheme.amber,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.flash_on_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quick Mix Daily Review',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF78350F),
                          ),
                        ),
                        Text(
                          showAr
                              ? '5 أسئلة عشوائية سريعة من كل الوحدات لمكافأة إضافية'
                              : '5 random questions across units for bonus XP & coins',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF92400E)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.play_arrow_rounded, color: Color(0xFF92400E), size: 28),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 2,
                children: [
                  const Text(
                    'City Map',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: VentureTheme.ink,
                    ),
                  ),
                  if (showAr)
                    const Text(
                      'خريطة المدينة',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: VentureTheme.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: VentureTheme.successSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${units.length} Playable',
                style: const TextStyle(
                  color: VentureTheme.success,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _CityRoadPainter(count: units.length),
              ),
            ),
            Column(
              children: List.generate(units.length, (i) {
                final unit = units[i];
                final done = profile.completedUnitIds.contains(unit.id);
                final alignRight = i.isOdd;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Align(
                    alignment: alignRight
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 0.90,
                      child: _UnitMapCard(
                        unit: unit,
                        completed: done,
                        showArabic: showAr,
                        onTap: () => onOpenUnit(unit),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ],
    );
  }
}

class _UnitMapCard extends StatelessWidget {
  const _UnitMapCard({
    required this.unit,
    required this.completed,
    required this.showArabic,
    required this.onTap,
  });

  final CityUnit unit;
  final bool completed;
  final bool showArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Color(unit.colorValue);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 3,
      shadowColor: accent.withValues(alpha: 0.2),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: completed
                  ? VentureTheme.success
                  : accent.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: completed
                        ? [VentureTheme.success, const Color(0xFF22C55E)]
                        : [accent, accent.withValues(alpha: 0.72)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  completed ? Icons.check_rounded : resolveCityIcon(unit.iconKey),
                  color: Colors.white,
                  size: 27,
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
                          style: TextStyle(
                            color: completed ? VentureTheme.success : accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: completed
                                ? VentureTheme.successSoft
                                : accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            completed ? 'DONE' : 'PLAY',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: completed ? VentureTheme.success : accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      unit.locationEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: VentureTheme.ink,
                      ),
                    ),
                    Text(
                      showArabic ? '${unit.titleEn} • ${unit.titleAr}' : unit.titleEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: VentureTheme.inkMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 13, color: VentureTheme.inkMuted),
                        const SizedBox(width: 3),
                        Text(unit.duration, style: const TextStyle(fontSize: 11, color: VentureTheme.inkMuted)),
                        const SizedBox(width: 10),
                        const Icon(Icons.bolt_rounded, size: 14, color: VentureTheme.amber),
                        Text(
                          '+${unit.xpReward} XP',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFB45309),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                completed ? Icons.replay_rounded : Icons.play_circle_fill_rounded,
                color: completed ? VentureTheme.success : accent,
                size: 32,
              ),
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
