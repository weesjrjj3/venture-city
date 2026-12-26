import 'package:material_ui/material_ui.dart';

class CitySceneBanner extends StatelessWidget {
  const CitySceneBanner({
    super.key,
    required this.primary,
    required this.secondary,
    required this.child,
    this.borderRadius = 24,
  });

  final Color primary;
  final Color secondary;
  final Widget child;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CitySkylinePainter(primary: primary, secondary: secondary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _CitySkylinePainter extends CustomPainter {
  const _CitySkylinePainter({required this.primary, required this.secondary});
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    // Sky gradient
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [primary, secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    // Soft sunrise orb
    final sunCenter = Offset(size.width * 0.84, size.height * 0.28);
    canvas.drawCircle(
      sunCenter,
      size.height * 0.36,
      Paint()..color = const Color(0xFFFBBF24).withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      sunCenter,
      size.height * 0.18,
      Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.28),
    );

    // Subtle clouds
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.12, size.height * 0.14, 70, 18),
        const Radius.circular(12),
      ),
      cloudPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.52, size.height * 0.18, 54, 14),
        const Radius.circular(12),
      ),
      cloudPaint,
    );

    // Back skyline silhouette
    final backPaint = Paint()..color = Colors.black.withValues(alpha: 0.13);
    final bldSpecs = [
      (0.02, 0.11, 0.56),
      (0.14, 0.09, 0.45),
      (0.25, 0.12, 0.62),
      (0.56, 0.10, 0.48),
      (0.68, 0.13, 0.38),
      (0.83, 0.14, 0.52),
    ];
    for (final s in bldSpecs) {
      final bx = size.width * s.$1;
      final bw = size.width * s.$2;
      final bt = size.height * s.$3;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(bx, bt, bw, size.height - bt),
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        backPaint,
      );
    }

    // Little glowing amber windows on far right towers
    final winPaint = Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.35);
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 2; col++) {
        canvas.drawRect(
          Rect.fromLTWH(
            size.width * 0.70 + col * 14,
            size.height * 0.45 + row * 14,
            7,
            7,
          ),
          winPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CitySkylinePainter old) =>
      old.primary != primary || old.secondary != secondary;
}
