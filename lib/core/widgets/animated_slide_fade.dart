import 'package:flutter/material.dart';

/// Reusable entrance transition: fades in while sliding from [slideOffset]
/// and scaling up from [scaleFrom] to 1.0, driven by an external [animation]
/// (typically an `Interval` slice of the master intro controller).
///
/// The slide distance is `slideOffset * 36 px` at t=0, easing to zero — the
/// same mapping used across the reference implementation so every element
/// shares one motion language.
class AnimatedSlideFade extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;
  final Offset slideOffset;
  final double scaleFrom;

  static const double _slideDistance = 36.0;

  const AnimatedSlideFade({
    super.key,
    required this.animation,
    required this.child,
    this.slideOffset = const Offset(0, 0.18),
    this.scaleFrom = 0.92,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) {
        final t = animation.value.clamp(0.0, 1.0);
        if (t <= 0) return const SizedBox.shrink();
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(
              slideOffset.dx * (1 - t) * _slideDistance,
              slideOffset.dy * (1 - t) * _slideDistance,
            ),
            child: Transform.scale(
              scale: scaleFrom + ((1 - scaleFrom) * t),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
