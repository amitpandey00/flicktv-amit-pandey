import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/wallet_feature.dart';

class FeatureCard extends StatelessWidget {
  final WalletFeature feature;

  const FeatureCard({super.key, required this.feature});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: '${feature.title}. ${feature.subtitle}',
      container: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.cardBorder.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 58,
                  height: 58,
                  child: CustomPaint(
                    painter: _PhoneIconPainter(type: feature.type),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(feature.title, style: textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(feature.subtitle, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneIconPainter extends CustomPainter {
  final WalletFeatureType type;
  const _PhoneIconPainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Dark rounded tile.
    final tile = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      const Radius.circular(14),
    );
    canvas.drawRRect(tile, Paint()..color = AppColors.cardIconBackground);

    // Centred gold smartphone.
    final pW = w * 0.46;
    final pH = h * 0.74;
    final phoneRect = Rect.fromLTWH((w - pW) / 2, (h - pH) / 2, pW, pH);
    final phoneRRect = RRect.fromRectAndRadius(
      phoneRect,
      Radius.circular(pW * 0.24),
    );

    // Subtle drop shadow under the phone.
    canvas.drawRRect(
      phoneRRect.shift(const Offset(0, 1.5)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    canvas.drawRRect(
      phoneRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.phoneGradientLight, AppColors.phoneGradientDark],
        ).createShader(phoneRect),
    );

    // Speaker notch.
    final notchW = pW * 0.30;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          phoneRect.center.dx - notchW / 2,
          phoneRect.top + pH * 0.075,
          notchW,
          pH * 0.035,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    // Top-left sheen.
    canvas.save();
    canvas.clipRRect(phoneRRect);
    canvas.drawPath(
      Path()
        ..moveTo(phoneRect.left, phoneRect.top)
        ..lineTo(phoneRect.left + pW * 0.6, phoneRect.top)
        ..lineTo(phoneRect.left, phoneRect.top + pH * 0.5)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.white.withValues(alpha: 0.22), Colors.transparent],
        ).createShader(phoneRect),
    );
    canvas.restore();

    // Feature glyph centred on the phone face.
    _drawGlyph(
      canvas,
      Offset(phoneRect.center.dx, phoneRect.center.dy + pH * 0.04),
      pW * 0.30,
    );
  }

  void _drawGlyph(Canvas canvas, Offset c, double r) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white;
    final fill = Paint()..color = Colors.white;

    switch (type) {
      case WalletFeatureType.singleTapPayments:
        // Tap ripple: two arcs + a centre dot.
        stroke.color = Colors.white.withValues(alpha: 0.85);
        canvas.drawCircle(c, r * 0.95, stroke);
        stroke.color = Colors.white.withValues(alpha: 0.45);
        canvas.drawCircle(c, r * 1.35, stroke);
        canvas.drawCircle(c, r * 0.34, fill);

      case WalletFeatureType.zeroFailures:
        // Bold check mark = reliability / zero failures.
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - r * 0.8, c.dy + r * 0.05)
            ..lineTo(c.dx - r * 0.15, c.dy + r * 0.7)
            ..lineTo(c.dx + r * 0.9, c.dy - r * 0.7),
          stroke,
        );

      case WalletFeatureType.realtimeRefunds:
        // Circular refresh arrow = instant / real-time.
        final rect = Rect.fromCircle(center: c, radius: r);
        const start = -math.pi * 0.35;
        const sweep = math.pi * 1.55;
        canvas.drawArc(rect, start, sweep, false, stroke);
        // Arrowhead at the arc's end.
        final end = start + sweep;
        final tip = Offset(c.dx + r * math.cos(end), c.dy + r * math.sin(end));
        final back = end - 0.5;
        canvas.drawPath(
          Path()
            ..moveTo(tip.dx, tip.dy)
            ..lineTo(
              c.dx + r * 1.36 * math.cos(back),
              c.dy + r * 1.36 * math.sin(back),
            )
            ..moveTo(tip.dx, tip.dy)
            ..lineTo(
              c.dx + r * 0.62 * math.cos(back),
              c.dy + r * 0.62 * math.sin(back),
            ),
          stroke,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _PhoneIconPainter old) => old.type != type;
}
