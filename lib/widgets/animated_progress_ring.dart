import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Circular progress ring whose value animates smoothly whenever the
/// underlying progress changes (implicit animation via TweenAnimationBuilder
/// + a CustomPainter).
class AnimatedProgressRing extends StatelessWidget {
  final double progress; // 0.0 – 1.0
  final double size;
  final Color color;
  final Color trackColor;
  final String centerLabel;
  final String centerSubLabel;
  final TextStyle? centerStyle;
  final TextStyle? subStyle;

  const AnimatedProgressRing({
    super.key,
    required this.progress,
    required this.size,
    required this.color,
    required this.trackColor,
    required this.centerLabel,
    required this.centerSubLabel,
    this.centerStyle,
    this.subStyle,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(
                  progress: value,
                  color: color,
                  trackColor: trackColor,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(centerLabel, style: centerStyle),
                  if (centerSubLabel.isNotEmpty)
                    Text(centerSubLabel, style: subStyle),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 9.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    if (progress <= 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
