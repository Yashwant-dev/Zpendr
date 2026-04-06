import 'dart:math';
import 'package:flutter/material.dart';

class CircularRevealOverlay extends StatefulWidget {
  final Offset center;
  final Color color;
  final VoidCallback onComplete;
  final Duration duration;

  const CircularRevealOverlay({
    super.key,
    required this.center,
    required this.onComplete,
    this.color = const Color(0xFF22C55E),
    this.duration = const Duration(milliseconds: 800),
  });

  @override
  State<CircularRevealOverlay> createState() => _CircularRevealOverlayState();
}

class _CircularRevealOverlayState extends State<CircularRevealOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final maxRadius = _maxRadius(screen, widget.center);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(_controller.value);
        return ClipPath(
          clipper: _CircleClipper(center: widget.center, radius: t * maxRadius),
          child: SizedBox.expand(child: ColoredBox(color: widget.color)),
        );
      },
    );
  }

  static double _maxRadius(Size size, Offset center) {
    final dx = max(center.dx, size.width - center.dx);
    final dy = max(center.dy, size.height - center.dy);
    return sqrt(dx * dx + dy * dy);
  }
}

class _CircleClipper extends CustomClipper<Path> {
  final Offset center;
  final double radius;
  _CircleClipper({required this.center, required this.radius});

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));

  @override
  bool shouldReclip(covariant _CircleClipper old) =>
      old.radius != radius || old.center != center;
}
