import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A reusable tap target that scales down briefly while pressed and (by
/// default) emits a light selection haptic on tap.
///
/// Centralising this here keeps every interactive surface — primary CTA,
/// list tiles, icon buttons — feeling identical, and removes the repeated
/// `HapticFeedback` + `GestureDetector` boilerplate at each call site.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  /// Scale applied while the press is held.
  final double pressedScale;

  /// Emit [HapticFeedback.selectionClick] on tap.
  final bool enableHaptics;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.enableHaptics = true,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _handleTap() {
    if (widget.enableHaptics) HapticFeedback.selectionClick();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: _handleTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
