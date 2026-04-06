import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import 'package:zpendr/features/onboarding/presentation/widgets/floating_orb.dart';
import 'package:zpendr/features/onboarding/presentation/widgets/shimmer_button.dart';
import 'package:zpendr/features/onboarding/presentation/widgets/onboarding_background.dart';
import 'package:zpendr/features/onboarding/presentation/widgets/stat_chip.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  late final AnimationController _enterCtrl;

  late final Animation<double> _orbScale;
  late final Animation<double> _chipScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subFade;
  late final Animation<Offset> _subSlide;
  late final Animation<double> _btnFade;
  late final Animation<Offset> _btnSlide;

  @override
  void initState() {
    super.initState();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _orbScale = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
    );
    _chipScale = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.15, 0.55, curve: Curves.easeOutBack),
    );

    final titleCurve = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.30, 0.65, curve: Curves.easeOutCubic),
    );
    _titleFade = titleCurve;
    _titleSlide = Tween(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(titleCurve);

    final subCurve = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.45, 0.80, curve: Curves.easeOutCubic),
    );
    _subFade = subCurve;
    _subSlide = Tween(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(subCurve);

    final btnCurve = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.65, 1.0, curve: Curves.easeOutCubic),
    );
    _btnFade = btnCurve;
    _btnSlide = Tween(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(btnCurve);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _enterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: OnboardingBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Expanded(child: _buildIllustration()),
                _buildText(theme),
                const SizedBox(height: 36),
                _buildCTA(),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            _posOrb(w * 0.22, h * 0.18, 95, Icons.currency_rupee_rounded, 38,
                0.0, 12, [0xFF1B4332, 0xFF0D2818], 0xFF22C55E),
            _posOrb(w * 0.58, h * 0.05, 72, Icons.insights_rounded, 28,
                pi / 3, 10, [0xFF1A2E40, 0xFF0D1B2A], 0xFF3B82F6),
            _posOrb(w * 0.02, h * 0.48, 68, Icons.track_changes_rounded, 26,
                2 * pi / 3, 9, [0xFF2D1B42, 0xFF1A0D2A], 0xFF8B5CF6),
            _posOrb(w * 0.05, h * 0.06, 52,
                Icons.account_balance_wallet_rounded, 20,
                pi, 8, [0xFF3A2D18, 0xFF2A1A0D], 0xFFF59E0B),
            _posOrb(w * 0.72, h * 0.52, 44, Icons.savings_rounded, 18,
                5 * pi / 6, 7, [0xFF1A3A2A, 0xFF0D2A1A], 0xFF059669),

            Positioned(
              left: w * 0.54,
              top: h * 0.30,
              child: _animatedChip(
                const StatChip(label: '₹50', icon: Icons.trending_up),
                pi / 4,
                6,
              ),
            ),
            Positioned(
              left: w * 0.30,
              top: h * 0.64,
              child: _animatedChip(
                const StatChip(label: '93%', icon: Icons.show_chart),
                3 * pi / 4,
                5,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _posOrb(
    double left,
    double top,
    double size,
    IconData icon,
    double iconSize,
    double phase,
    double amp,
    List<int> gradColors,
    int glowHex,
  ) {
    return Positioned(
      left: left,
      top: top,
      child: ScaleTransition(
        scale: _orbScale,
        child: FadeTransition(
          opacity: _orbScale,
          child: FloatingOrb(
            size: size,
            floatAnimation: _floatCtrl,
            phaseOffset: phase,
            amplitude: amp,
            gradient: LinearGradient(
              colors: gradColors.map((c) => Color(c)).toList(),
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Color(glowHex).withOpacity(0.2),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
            child: Icon(
              icon,
              color: Colors.white.withOpacity(0.7),
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }

  Widget _animatedChip(Widget chip, double phase, double amp) {
    return ScaleTransition(
      scale: _chipScale,
      child: FadeTransition(
        opacity: _chipScale,
        child: AnimatedBuilder(
          animation: _floatCtrl,
          builder: (context, child) {
            final y = sin(_floatCtrl.value * 2 * pi + phase) * amp;
            return Transform.translate(offset: Offset(0, y), child: child);
          },
          child: chip,
        ),
      ),
    );
  }

  Widget _buildText(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SlideTransition(
          position: _titleSlide,
          child: FadeTransition(
            opacity: _titleFade,
            child: Text(
              'Track your\nspending\neffortlessly',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 36,
                height: 1.15,
                letterSpacing: -1.2,
                color: AppColors.ofTextPrimary(context),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SlideTransition(
          position: _subSlide,
          child: FadeTransition(
            opacity: _subFade,
            child: Text(
              'Log income & expenses, visualize patterns, '
              'and hit your savings goals — all in one place.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.ofTextSecondary(context),
                fontSize: 15,
                height: 1.55,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCTA() {
    return SlideTransition(
      position: _btnSlide,
      child: FadeTransition(
        opacity: _btnFade,
        child: ShimmerButton(
          label: 'Get Started',
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: () => context.push('/user-details'),
        ),
      ),
    );
  }
}
