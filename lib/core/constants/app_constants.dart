import 'package:flutter/material.dart';

/// Centralised colour palette, sampled from the reference video and aligned
/// with the FlickTV reference implementations. Grouped by surface.
abstract class AppColors {
  // ── Surfaces / background (warm-gold top fading to dark) ─────────────
  static const background = Color(0xFF141318);
  static const bgGradientTop = Color(0xFF2A2008);
  static const bgGradientMid = Color(0xFF1A1810);
  static const bgGradientBottom = Color(0xFF141318);

  /// Warm glow / halftone accent at the top of the screen.
  static const glow = Color(0xFFE8C76A);
  static const halftone = Color(0xFFE8C76A);

  // ── Brand / text ─────────────────────────────────────────────────────
  static const textPrimary = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFF9E9E9E);

  // ── Top bar circle buttons ───────────────────────────────────────────
  static const circleButton = Color(0x33FFFFFF); // white @ 20%

  // ── Feature cards / gift tile (medium neutral grey) ──────────────────
  static const cardBackground = Color(0xFF36353A);
  static const cardBorder = Color(0x142A2A2A); // subtle
  static const cardIconBackground = Color(0xFF1E1E1E);
  static const tileBackground = Color(0xFF2C2B30);

  // ── Primary CTA ──────────────────────────────────────────────────────
  static const greenPrimary = Color(0xFF2E8B3A);
  static const greenPrimaryDark = Color(0xFF24722F);

  // ── Gift-card icon ───────────────────────────────────────────────────
  static const giftGradientStart = Color(0xFFD4A017);
  static const giftGradientEnd = Color(0xFF8B6914);

  // ── Decorative ───────────────────────────────────────────────────────
  static Color get watermark => textMuted.withValues(alpha: 0.30);

  // ── Wallet 3D logo (sampled from the reference video) ────────────────
  static const walletGoldLight = Color(0xFFF0CE3A);
  static const walletGoldMid = Color(0xFFE8B514);
  static const walletGoldDark = Color(0xFF9A7406);
  static const walletGreenLight = Color(0xFF4C7A12);
  static const walletGreenDark = Color(0xFF203D02);

  // ── Phone-in-hand icon ───────────────────────────────────────────────
  static const phoneGradientLight = Color(0xFFE8C53A);
  static const phoneGradientDark = Color(0xFF9A7A00);
  static const phoneScreen = Color(0xFF080807);
}

/// Animation timings. The whole intro is driven by ONE controller and the
/// elements are staggered with [Interval]s on it — mirroring the reference
/// implementation's single-timeline approach.
abstract class AppDurations {
  /// Master intro controller length (matches the reference video runtime).
  static const intro = Duration(milliseconds: 8500);

  /// Buffer after first frame before the intro starts.
  static const launchDelay = Duration(milliseconds: 120);

  /// Confetti burst lifetime once fired.
  static const confetti = Duration(milliseconds: 1500);

  /// Point on the intro timeline (0–1) at which confetti fires.
  static const double confettiTriggerAt = 0.08;
}

/// The intro timeline as [Interval] windows on the single 8500 ms controller,
/// taken from the reference implementation. Centralised so the whole
/// choreography can be read/tuned in one place.
abstract class IntroStops {
  static const wallet = Interval(0.035, 0.085, curve: Curves.easeOutBack);
  static const brand = Interval(0.31, 0.38, curve: Curves.easeOutCubic);
  static const money = Interval(0.37, 0.45, curve: Curves.easeOutCubic);
  static const heroLift = Interval(0.50, 0.60, curve: Curves.easeInOutCubic);
  static const card0 = Interval(0.58, 0.66, curve: Curves.easeOutCubic);
  static const card1 = Interval(0.62, 0.70, curve: Curves.easeOutCubic);
  static const card2 = Interval(0.66, 0.74, curve: Curves.easeOutCubic);
  static const settings = Interval(0.72, 0.80, curve: Curves.easeOut);
  static const addMoney = Interval(0.76, 0.84, curve: Curves.easeOutCubic);
  static const giftCard = Interval(0.81, 0.88, curve: Curves.easeOutCubic);
  static const footer = Interval(0.84, 0.94, curve: Curves.easeOut);
}
