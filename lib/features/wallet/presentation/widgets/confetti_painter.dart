import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A single confetti scrap. The reference fires two emitters — one at the
/// centre-left blasting up-and-inward, one at the centre-right mirroring it —
/// in a single burst that arcs up then falls under gravity. Replicated here
/// with a plain painter (no `confetti` package) and a seeded RNG so every
/// replay is identical.
class ConfettiParticle {
  final Color color;

  /// 0 = left emitter (blasts up-right), 1 = right emitter (blasts up-left).
  final int side;
  final double angle;
  final double velocity;
  final double width;
  final double height;
  final double spin;

  const ConfettiParticle({
    required this.color,
    required this.side,
    required this.angle,
    required this.velocity,
    required this.width,
    required this.height,
    required this.spin,
  });

  static const _palette = [
    Color(0xFF00E5FF), // cyan
    Color(0xFFFF4081), // pink
    Color(0xFFFFEB3B), // yellow
    Color(0xFF76FF03), // lime
    Color(0xFFE040FB), // magenta
    Color(0xFFFFA726), // orange
  ];

  // -pi/2 is straight up; ±0.42 rad (~24°) tilts each emitter inward.
  static const double _blastLeft = -math.pi / 2 + 0.42;
  static const double _blastRight = -math.pi / 2 - 0.42;

  /// [perSide] particles from each of the two emitters.
  static List<ConfettiParticle> generate({int perSide = 18}) {
    return List.generate(perSide * 2, (i) {
      final rng = math.Random(i * 11 + 7);
      final side = i < perSide ? 0 : 1;
      final base = side == 0 ? _blastLeft : _blastRight;
      return ConfettiParticle(
        color: _palette[rng.nextInt(_palette.length)],
        side: side,
        angle: base + (rng.nextDouble() - 0.5) * 0.7, // ±0.35 rad spread
        velocity: rng.nextDouble() * 470 + 580,
        width: rng.nextDouble() * 5 + 4,
        height: rng.nextDouble() * 8 + 6,
        spin: rng.nextDouble() * 12 - 6,
      );
    });
  }
}

class ConfettiPainter extends CustomPainter {
  final double progress;
  final List<ConfettiParticle> particles;

  const ConfettiPainter({required this.progress, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final paint = Paint()..style = PaintingStyle.fill;
    // Emitters at the vertical centre, just inside the left/right edges.
    final leftOrigin = Offset(size.width * 0.02, size.height * 0.50);
    final rightOrigin = Offset(size.width * 0.98, size.height * 0.50);
    final gravity = 1450.0 * progress * progress;

    // Hold opacity through the throw, fade over the last 40%.
    final opacity = (1.0 - (progress - 0.6) / 0.4).clamp(0.0, 1.0);

    for (final p in particles) {
      final origin = p.side == 0 ? leftOrigin : rightOrigin;
      final dist = p.velocity * progress;
      final x = origin.dx + math.cos(p.angle) * dist;
      final y = origin.dy + math.sin(p.angle) * dist + gravity;

      paint.color = p.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * p.spin);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.width, height: p.height),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter old) => old.progress != progress;
}
