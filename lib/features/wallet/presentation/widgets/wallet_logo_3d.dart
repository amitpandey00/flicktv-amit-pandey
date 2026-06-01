import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

/// The hero wallet: a gold front pocket with a green open back-flap peeking
/// above it and a glowing white ₹ on the face.
///
/// Purely static (no idle loop) — matching the reference, where the wallet
/// holds a fixed pose. Its entrance (fade + scale) and any tilt are applied
/// by the parent.
class WalletLogo3D extends StatelessWidget {
  final Size size;

  const WalletLogo3D({super.key, this.size = const Size(152, 128)});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.width,
      height: size.height,
      child: const CustomPaint(painter: _WalletPainter()),
    );
  }
}

class _WalletPainter extends CustomPainter {
  const _WalletPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── Soft ground shadow ──────────────────────────────────────────────
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.52, h * 0.95),
        width: w * 0.60,
        height: h * 0.16,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // ── Green open back-flap (behind, peeking above the pocket) ─────────
    final greenRect = Rect.fromLTWH(w * 0.24, h * 0.04, w * 0.52, h * 0.42);
    final greenRRect = RRect.fromRectAndRadius(
      greenRect,
      const Radius.circular(18),
    );
    canvas.drawRRect(
      greenRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.walletGreenLight, AppColors.walletGreenDark],
        ).createShader(greenRect),
    );
    canvas.drawRRect(
      greenRRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.35)],
        ).createShader(greenRect),
    );

    // ── Gold front pocket ───────────────────────────────────────────────
    final goldRect = Rect.fromLTWH(w * 0.16, h * 0.22, w * 0.74, h * 0.72);
    final goldRRect = RRect.fromRectAndRadius(
      goldRect,
      const Radius.circular(22),
    );

    // Shadow cast by the pocket onto the flap.
    canvas.drawRRect(
      goldRRect.shift(const Offset(-2, -3)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    canvas.drawRRect(
      goldRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.walletGoldLight,
            AppColors.walletGoldMid,
            AppColors.walletGoldDark,
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(goldRect),
    );

    // Top-left specular sheen.
    canvas.save();
    canvas.clipRRect(goldRRect);
    canvas.drawPath(
      Path()
        ..moveTo(goldRect.left, goldRect.top)
        ..lineTo(goldRect.left + goldRect.width * 0.55, goldRect.top)
        ..lineTo(goldRect.left, goldRect.top + goldRect.height * 0.55)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0.22), Colors.transparent],
        ).createShader(goldRect),
    );
    canvas.restore();

    // ── Glowing white ₹ centred on the pocket ───────────────────────────
    final fontSize = h * 0.42;
    final rupeeOffset = _centredRupee(goldRect, fontSize, h);

    final glow = _rupeePainter(
      fontSize,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    )..layout();
    glow.paint(canvas, rupeeOffset);

    final rupee = TextPainter(
      text: TextSpan(
        text: '₹',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    rupee.paint(canvas, rupeeOffset);
  }

  TextPainter _rupeePainter(double fontSize, Paint fg) => TextPainter(
    text: TextSpan(
      text: '₹',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 1,
        foreground: fg,
      ),
    ),
    textDirection: TextDirection.ltr,
  );

  Offset _centredRupee(Rect goldRect, double fontSize, double h) {
    final tp = _rupeePainter(fontSize, Paint()..color = Colors.white)..layout();
    return Offset(
      goldRect.center.dx - tp.width / 2,
      goldRect.center.dy - tp.height / 2 + h * 0.02,
    );
  }

  @override
  bool shouldRepaint(covariant _WalletPainter oldDelegate) => false;
}
