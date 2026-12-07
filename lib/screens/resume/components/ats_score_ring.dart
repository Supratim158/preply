import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import 'glass_card.dart';

/// Circular indicator showing the ATS score out of 100.
class AtsScoreRing extends StatelessWidget {
  const AtsScoreRing({
    super.key,
    required this.score,
    required this.label,
    this.size = 150,
  });

  final int score;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: value,
              isDark: context.isDark,
              trackColor: context.isDark
                  ? AtsColors.cream.withOpacity(0.09)
                  : Colors.black.withOpacity(0.07),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(value * 100).round()}',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '/ 100',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: context.isDark ? AtsColors.gold.withOpacity(0.9) : const Color(0xFFB45309),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.isDark,
  });
  final double progress;
  final Color trackColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 11.0;
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = (size.shortestSide - stroke) / 2;
    final arcRect = Rect.fromCircle(center: center, radius: radius);

    // Track.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = trackColor,
    );

    if (progress <= 0) return;

    final sweep = math.pi * 2 * progress;

    final gradientColors = isDark
        ? const [
            AtsColors.gold,
            AtsColors.goldSoft,
            AtsColors.cream,
            AtsColors.gold,
          ]
        : const [
            Color(0xFFD97706),
            Color(0xFFB45309),
            Color(0xFFF59E0B),
            Color(0xFFD97706),
          ];

    final gradient = SweepGradient(
      startAngle: 0,
      endAngle: math.pi * 2,
      colors: gradientColors,
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(arcRect);

    // Soft glow under the arc.
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + 6
        ..strokeCap = StrokeCap.round
        ..color = (isDark ? AtsColors.gold : const Color(0xFFD97706)).withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Progress arc.
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = gradient,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.isDark != isDark;
}
