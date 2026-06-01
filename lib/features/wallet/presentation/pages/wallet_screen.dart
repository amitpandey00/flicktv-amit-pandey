import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/animated_slide_fade.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../domain/entities/wallet_feature.dart';
import '../bloc/wallet_bloc.dart';
import '../bloc/wallet_event.dart';
import '../bloc/wallet_state.dart';
import '../widgets/confetti_painter.dart';
import '../widgets/feature_card.dart';
import '../widgets/halftone_painter.dart';
import '../widgets/wallet_logo_3d.dart';

/// Static wallet tilt (radians), matching the reference's fixed pose.
const double _kWalletTilt = 0.20;
const double _kHeroHeight = 220.0;

class WalletScreen extends StatefulWidget {
  final WalletBloc bloc;

  const WalletScreen({super.key, required this.bloc});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with TickerProviderStateMixin {
  /// The single controller that drives the entire intro timeline.
  late final AnimationController _intro;

  /// Confetti runs on its own short controller, fired off the intro timeline.
  late final AnimationController _confetti;
  late final Animation<double> _confettiProgress;

  // Interval slices of the intro timeline (built once).
  late final Animation<double> _walletAppear;
  late final Animation<double> _brand;
  late final Animation<double> _money;
  late final Animation<double> _settings;
  late final List<Animation<double>> _cardAnims;
  late final Animation<double> _addMoney;
  late final Animation<double> _giftCard;
  late final Animation<double> _footer;

  final List<ConfettiParticle> _particles = ConfettiParticle.generate();
  bool _confettiFired = false;

  bool get _reduceMotion => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(duration: AppDurations.intro, vsync: this);
    _confetti = AnimationController(
      duration: AppDurations.confetti,
      vsync: this,
    );
    _confettiProgress = CurvedAnimation(
      parent: _confetti,
      curve: Curves.linear,
    );

    _walletAppear = CurvedAnimation(parent: _intro, curve: IntroStops.wallet);
    _brand = CurvedAnimation(parent: _intro, curve: IntroStops.brand);
    _money = CurvedAnimation(parent: _intro, curve: IntroStops.money);
    _settings = CurvedAnimation(parent: _intro, curve: IntroStops.settings);
    _cardAnims = [
      CurvedAnimation(parent: _intro, curve: IntroStops.card0),
      CurvedAnimation(parent: _intro, curve: IntroStops.card1),
      CurvedAnimation(parent: _intro, curve: IntroStops.card2),
    ];
    _addMoney = CurvedAnimation(parent: _intro, curve: IntroStops.addMoney);
    _giftCard = CurvedAnimation(parent: _intro, curve: IntroStops.giftCard);
    _footer = CurvedAnimation(parent: _intro, curve: IntroStops.footer);

    _intro.addListener(_maybeFireConfetti);
    widget.bloc.add(const LoadWallet());

    if (_reduceMotion) {
      _intro.value = 1.0; // land on the composed end state
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(AppDurations.launchDelay, () {
          if (mounted) _intro.forward();
        });
      });
    }
  }

  void _maybeFireConfetti() {
    if (_confettiFired || _reduceMotion) return;
    if (_intro.value >= AppDurations.confettiTriggerAt) {
      _confettiFired = true;
      HapticFeedback.lightImpact();
      _confetti.forward(from: 0);
    }
  }

  /// Double-tap anywhere to replay the whole intro.
  void _replay() {
    if (_reduceMotion) return;
    HapticFeedback.mediumImpact();
    _confettiFired = false;
    _confetti.reset();
    _intro.forward(from: 0);
  }

  @override
  void dispose() {
    _intro.removeListener(_maybeFireConfetti);
    _intro.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onDoubleTap: _replay,
        child: Stack(
          children: [
            const _Background(),
            // Confetti behind the content, masked to fade by mid-screen.
            Positioned.fill(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.44, 0.62],
                      colors: [Colors.white, Colors.white, Colors.transparent],
                    ).createShader(rect),
                    child: AnimatedBuilder(
                      animation: _confettiProgress,
                      builder: (_, _) => CustomPaint(
                        size: Size.infinite,
                        painter: ConfettiPainter(
                          progress: _confettiProgress.value,
                          particles: _particles,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _TopBar(settings: _settings),
                  Expanded(child: _buildBody()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    return StreamBuilder<WalletState>(
      stream: widget.bloc.stream,
      initialData: widget.bloc.state,
      builder: (_, snap) {
        final state = snap.data ?? const WalletInitial();
        final features = state is WalletLoaded ? state.features : null;

        return LayoutBuilder(
          builder: (_, constraints) {
            // Gap above the hero that centres the wallet initially, then
            // shrinks to lift it to the top — reproduced INSIDE one scroll
            // view so the whole page scrolls together.
            final centeredGap = ((constraints.maxHeight - _kHeroHeight) / 2)
                .clamp(8.0, constraints.maxHeight);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Animated lead gap = the hero "lift" (centre → top).
                  AnimatedBuilder(
                    animation: _intro,
                    builder: (_, _) {
                      final heroT = IntroStops.heroLift.transform(
                        _intro.value.clamp(0.0, 1.0),
                      );
                      return SizedBox(
                        height: centeredGap + (8.0 - centeredGap) * heroT,
                      );
                    },
                  ),
                  _HeroBlock(
                    walletAppear: _walletAppear,
                    brand: _brand,
                    money: _money,
                  ),
                  const SizedBox(height: 28),
                  _ContentColumn(
                    features: features,
                    cardAnims: _cardAnims,
                    addMoney: _addMoney,
                    giftCard: _giftCard,
                    footer: _footer,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Background
// ─────────────────────────────────────────────────────────────────────────

class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.18, 0.45, 1.0],
              colors: [
                AppColors.bgGradientTop,
                AppColors.bgGradientMid,
                AppColors.bgGradientBottom,
                AppColors.background,
              ],
            ),
          ),
          child: SizedBox.expand(),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).size.height * 0.32,
          child: const RepaintBoundary(
            child: Opacity(
              opacity: 0.5,
              child: CustomPaint(painter: HalftonePainter()),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Hero block
// ─────────────────────────────────────────────────────────────────────────

class _HeroBlock extends StatelessWidget {
  final Animation<double> walletAppear;
  final Animation<double> brand;
  final Animation<double> money;

  const _HeroBlock({
    required this.walletAppear,
    required this.brand,
    required this.money,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Wallet: fade + scale 1.15 → 1.0 (easeOutBack pop).
        AnimatedBuilder(
          animation: walletAppear,
          builder: (_, child) {
            final t = walletAppear.value.clamp(0.0, 1.0);
            return Opacity(
              opacity: t,
              child: Transform.scale(scale: 1.15 - 0.15 * t, child: child),
            );
          },
          child: Transform.rotate(
            angle: _kWalletTilt,
            child: const WalletLogo3D(),
          ),
        ),
        const SizedBox(height: 18),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSlideFade(
              animation: brand,
              slideOffset: const Offset(0, 0.08),
              scaleFrom: 0.96,
              child: Text('blinkit', style: textTheme.titleSmall),
            ),
            const SizedBox(height: 4),
            AnimatedSlideFade(
              animation: money,
              slideOffset: const Offset(0, 0.14),
              scaleFrom: 0.88,
              child: Text('MONEY', style: textTheme.displaySmall),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Content column (cards + buttons + footer)
// ─────────────────────────────────────────────────────────────────────────

class _ContentColumn extends StatelessWidget {
  final List<WalletFeature>? features;
  final List<Animation<double>> cardAnims;
  final Animation<double> addMoney;
  final Animation<double> giftCard;
  final Animation<double> footer;

  const _ContentColumn({
    required this.features,
    required this.cardAnims,
    required this.addMoney,
    required this.giftCard,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final f = features;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (f != null)
          for (int i = 0; i < f.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnimatedSlideFade(
                animation: cardAnims[i.clamp(0, cardAnims.length - 1)],
                child: FeatureCard(feature: f[i]),
              ),
            ),
        const SizedBox(height: 4),
        AnimatedSlideFade(animation: addMoney, child: const _AddMoneyButton()),
        const SizedBox(height: 10),
        AnimatedSlideFade(animation: giftCard, child: const _ClaimGiftTile()),
        const SizedBox(height: 14),
        AnimatedSlideFade(
          animation: footer,
          slideOffset: const Offset(0, 0.10),
          scaleFrom: 1.0,
          child: const _FooterWatermark(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Top bar
// ─────────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final Animation<double> settings;
  const _TopBar({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const _CircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            iconSize: 18,
            semanticLabel: 'Back',
          ),
          FadeTransition(
            opacity: settings,
            child: const _CircleButton(
              icon: Icons.settings_outlined,
              iconSize: 20,
              semanticLabel: 'Settings',
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final String semanticLabel;
  const _CircleButton({
    required this.icon,
    required this.iconSize,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: PressableScale(
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: AppColors.circleButton,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: iconSize, color: Colors.white),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Bottom actions
// ─────────────────────────────────────────────────────────────────────────

class _AddMoneyButton extends StatelessWidget {
  const _AddMoneyButton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add Money',
      child: PressableScale(
        child: Container(
          width: double.infinity,
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.greenPrimary, AppColors.greenPrimaryDark],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Add Money',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ClaimGiftTile extends StatelessWidget {
  const _ClaimGiftTile();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Claim Gift Card. Enter gift card details to claim your gift card',
      child: PressableScale(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.tileBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.cardBorder.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.giftGradientStart,
                      AppColors.giftGradientEnd,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Claim Gift Card',
                      style: textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter gift card details to claim your gift card',
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterWatermark extends StatelessWidget {
  const _FooterWatermark();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        'Enjoy seamless\none tap payments',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: AppColors.watermark,
          height: 1.1,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
