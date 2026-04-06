import 'package:flutter/material.dart';

class ShimmerButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final Color backgroundColor;
  final Color foregroundColor;
  final double height;
  final double borderRadius;

  const ShimmerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.backgroundColor = const Color(0xFF22C55E),
    this.foregroundColor = Colors.white,
    this.height = 62,
    this.borderRadius = 22,
  });

  @override
  State<ShimmerButton> createState() => _ShimmerButtonState();
}

class _ShimmerButtonState extends State<ShimmerButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: widget.backgroundColor.withOpacity(0.35),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (context, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  child: CustomPaint(painter: _ShimmerPainter(_ctrl.value)),
                ),
              ),
            ),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: widget.foregroundColor,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  if (widget.trailingIcon != null) ...[
                    const SizedBox(width: 10),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.trailingIcon,
                        color: widget.foregroundColor,
                        size: 16,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  final double progress;
  _ShimmerPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * 0.4;
    final dx = -w + (size.width + w * 2) * progress;
    final paint = Paint()
      ..shader = LinearGradient(colors: [
        Colors.white.withOpacity(0.0),
        Colors.white.withOpacity(0.09),
        Colors.white.withOpacity(0.0),
      ]).createShader(Rect.fromLTWH(dx, 0, w, size.height));
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _ShimmerPainter old) =>
      old.progress != progress;
}
