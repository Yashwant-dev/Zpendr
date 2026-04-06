import 'dart:math';
import 'package:flutter/material.dart';

class FloatingOrb extends StatelessWidget {
  final double size;
  final Widget child;
  final Animation<double> floatAnimation;
  final double phaseOffset;
  final double amplitude;
  final Gradient gradient;
  final List<BoxShadow>? boxShadow;

  const FloatingOrb({
    super.key,
    required this.size,
    required this.child,
    required this.floatAnimation,
    this.phaseOffset = 0.0,
    this.amplitude = 10.0,
    this.gradient = const LinearGradient(
      colors: [Color(0xFF1B4332), Color(0xFF0D2818)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: floatAnimation,
      builder: (context, child) {
        final y = sin(floatAnimation.value * 2 * pi + phaseOffset) * amplitude;
        return Transform.translate(offset: Offset(0, y), child: child);
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          boxShadow: boxShadow,
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
