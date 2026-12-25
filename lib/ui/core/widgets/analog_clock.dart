import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme.dart';

class AnalogClockWidget extends StatelessWidget {
  const AnalogClockWidget({
    super.key,
    required this.hour,
    required this.minute,
    this.size = 170,
    this.accent = const Color(0xFFD97706),
  });

  final int hour;
  final int minute;
  final double size;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClockPainter(hour: hour, minute: minute, accent: accent),
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter({
    required this.hour,
    required this.minute,
    required this.accent,
  });

  final int hour;
  final int minute;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;

    // Face background
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    // Hour ticks
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30 - 90) * math.pi / 180;
      final isMajor = i % 3 == 0;
      final inner = radius - (isMajor ? 18 : 11);
      final outer = radius - 4;
      canvas.drawLine(
        Offset(center.dx + inner * math.cos(angle), center.dy + inner * math.sin(angle)),
        Offset(center.dx + outer * math.cos(angle), center.dy + outer * math.sin(angle)),
        Paint()
          ..color = isMajor ? VentureTheme.ink : const Color(0xFF94A3B8)
          ..strokeWidth = isMajor ? 3.2 : 2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Hour hand
    final hourAngle = (((hour % 12) + minute / 60.0) * 30 - 90) * math.pi / 180;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.48 * math.cos(hourAngle),
        center.dy + radius * 0.48 * math.sin(hourAngle),
      ),
      Paint()
        ..color = VentureTheme.ink
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );

    // Minute hand
    final minuteAngle = (minute * 6 - 90) * math.pi / 180;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.72 * math.cos(minuteAngle),
        center.dy + radius * 0.72 * math.sin(minuteAngle),
      ),
      Paint()
        ..color = accent
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round,
    );

    // Center cap
    canvas.drawCircle(center, 6, Paint()..color = VentureTheme.ink);
    canvas.drawCircle(center, 2.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _ClockPainter old) =>
      old.hour != hour || old.minute != minute || old.accent != accent;
}
