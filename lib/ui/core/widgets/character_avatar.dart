import 'package:material_ui/material_ui.dart';
import '../theme.dart';

class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({
    super.key,
    required this.name,
    required this.icon,
    required this.color,
    this.size = 56,
    this.mood = AvatarMood.happy,
  });

  final String name;
  final IconData icon;
  final Color color;
  final double size;
  final AvatarMood mood;

  @override
  Widget build(BuildContext context) {
    final ringColor = switch (mood) {
      AvatarMood.happy => color,
      AvatarMood.excited => VentureTheme.amber,
      AvatarMood.thinking => const Color(0xFF64748B),
      AvatarMood.playful => VentureTheme.coral,
    };

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.72)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: ringColor.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: size * 0.52),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            width: size * 0.36,
            height: size * 0.36,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 4,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              switch (mood) {
                AvatarMood.happy => '😊',
                AvatarMood.excited => '🎉',
                AvatarMood.thinking => '🤔',
                AvatarMood.playful => '😄',
              },
              style: TextStyle(fontSize: size * 0.19),
            ),
          ),
        ),
      ],
    );
  }
}

enum AvatarMood { happy, excited, thinking, playful }

class StatPill extends StatelessWidget {
  const StatPill({
    super.key,
    required this.icon,
    required this.value,
    required this.color,
    this.background,
  });

  final IconData icon;
  final String value;
  final Color color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
