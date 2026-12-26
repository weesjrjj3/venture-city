import 'dart:math';
import 'package:material_ui/material_ui.dart';

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, this.trigger = true});

  final bool trigger;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = Random(42);
    const colors = [
      Color(0xFFF59E0B),
      Color(0xFF14B8A6),
      Color(0xFFEF4444),
      Color(0xFF3B82F6),
      Color(0xFF8B5CF6),
      Color(0xFF22C55E),
      Color(0xFFEC4899),
    ];
    _particles = List.generate(42, (i) {
      return _Particle(
        x: rng.nextDouble(),
        speed: 0.45 + rng.nextDouble() * 0.7,
        size: 6 + rng.nextDouble() * 6,
        sway: (rng.nextDouble() - 0.5) * 0.14,
        rotSpeed: (rng.nextDouble() - 0.5) * 8,
        delay: rng.nextDouble() * 0.25,
        color: colors[i % colors.length],
      );
    });
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.trigger) {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(progress: _ctrl.value, particles: _particles),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.speed,
    required this.size,
    required this.sway,
    required this.rotSpeed,
    required this.delay,
    required this.color,
  });

  final double x;
  final double speed;
  final double size;
  final double sway;
  final double rotSpeed;
  final double delay;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress, required this.particles});
  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    for (final p in particles) {
      final t = ((progress - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final px = (p.x + sin(t * pi * 3) * p.sway) * size.width;
      final py = -16 + t * (size.height + 40) * p.speed;
      final alpha = (1 - t * 0.85).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(t * p.rotSpeed);
      final paint = Paint()..color = p.color.withValues(alpha: alpha);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size * 1.35, height: p.size * 0.65),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.progress != progress;
}
