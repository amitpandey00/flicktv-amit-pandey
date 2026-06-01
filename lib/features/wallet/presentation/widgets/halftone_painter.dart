import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

class HalftonePainter extends CustomPainter {
  const HalftonePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    const spacing = 14.0;
    for (double y = 0; y < size.height; y += spacing) {
      final shiftX = (y / spacing).toInt().isEven ? 0.0 : spacing / 2;
      final t = (1.0 - y / size.height).clamp(0.0, 1.0);
      final radius = 2.2 * t;
      for (double x = shiftX; x < size.width; x += spacing) {
        paint.color = AppColors.halftone.withValues(alpha: 0.09 * t);
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
