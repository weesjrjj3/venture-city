import 'package:material_ui/material_ui.dart';
import '../theme.dart';
import 'confetti_overlay.dart';

class MissionCompleteView extends StatelessWidget {
  const MissionCompleteView({
    super.key,
    required this.emoji,
    required this.titleEn,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.xpReward,
    required this.coinReward,
    required this.badgeName,
    required this.accentColor,
    required this.showArabic,
    required this.onDone,
  });

  final String emoji;
  final String titleEn;
  final String subtitleEn;
  final String subtitleAr;
  final int xpReward;
  final int coinReward;
  final String badgeName;
  final Color accentColor;
  final bool showArabic;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
          children: [
            Center(
              child: Container(
                width: 98,
                height: 98,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withValues(alpha: 0.14),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 48)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              titleEn,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: VentureTheme.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              showArabic ? subtitleAr : subtitleEn,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: VentureTheme.inkMuted),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                _Chip(label: '+$xpReward XP', color: VentureTheme.amber, icon: Icons.bolt_rounded),
                const SizedBox(width: 10),
                _Chip(label: '+$coinReward Coins', color: accentColor, icon: Icons.monetization_on_rounded),
                const SizedBox(width: 10),
                _Chip(label: badgeName, color: VentureTheme.success, icon: Icons.verified_rounded),
              ],
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onDone,
                style: ElevatedButton.styleFrom(backgroundColor: accentColor),
                icon: const Icon(Icons.map_rounded),
                label: Text(showArabic ? 'العودة إلى خريطة المدينة' : 'Back to Venture City'),
              ),
            ),
          ],
        ),
        const ConfettiOverlay(),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
