import 'package:flutter/material.dart';

class OnboardingBackground extends StatelessWidget {
  final Widget child;
  final Alignment glowPosition;
  final double glowOpacity;

  const OnboardingBackground({
    super.key,
    required this.child,
    this.glowPosition = const Alignment(0.0, -0.4),
    this.glowOpacity = 0.12,
  });

  @override
  Widget build(BuildContext context) {
    final glow = Theme.of(context).colorScheme.primary;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: glowPosition,
                radius: 0.85,
                colors: [
                  glow.withOpacity(glowOpacity),
                  glow.withOpacity(glowOpacity * 0.25),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
