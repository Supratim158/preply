import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/theme/app_colors.dart';
import 'section_header.dart';

class SkillRadarCard extends StatelessWidget {
  const SkillRadarCard({
    super.key,
    required this.technical,
    required this.communication,
    required this.problemSolving,
    required this.behavioral,
    required this.confidence,
  });

  final int technical;
  final int communication;
  final int problemSolving;
  final int behavioral;
  final int confidence;

  @override
  Widget build(BuildContext context) {
    // Clockwise from the top, same order as the reference image.
    final labels = ['Technical', 'Communication', 'Problem Solving',
        'Behavioral / HR', 'Confidence'];
    final values = [technical, communication, problemSolving, behavioral,
        confidence];

    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            icon: Icons.insights_rounded,
            title: 'Skill-wise Performance',
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 290,
            width: double.infinity,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (_, progress, __) => CustomPaint(
                painter: _RadarPainter(
                  labels: labels,
                  values: values.map((v) => v.toDouble()).toList(),
                  progress: progress,
                  isDark: context.isDark,
                  goldColor: context.goldColor,
                  textPrimary: context.textPrimary,
                  textSecondary: context.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.labels,
    required this.values,
    required this.progress,
    required this.isDark,
    required this.goldColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  final List<String> labels;
  final List<double> values; // 0-100
  final double progress; // 0-1 animation
  final bool isDark;
  final Color goldColor;
  final Color textPrimary;
  final Color textSecondary;

  @override
  void paint(Canvas canvas, Size size) {
    final n = labels.length;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math
        .min(size.height / 2 - 50, (size.width / 2 - 88) / 0.95)
        .clamp(40.0, 200.0);

    Offset point(int i, double f) {
      final a = -math.pi / 2 + i * 2 * math.pi / n;
      return center + Offset(math.cos(a), math.sin(a)) * radius * f;
    }

    Path polygon(double f) {
      final p = Path()..moveTo(point(0, f).dx, point(0, f).dy);
      for (var i = 1; i < n; i++) {
        p.lineTo(point(i, f).dx, point(i, f).dy);
      }
      return p..close();
    }

    // Grid rings + spokes
    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = isDark ? Colors.white.withOpacity(0.14) : Colors.black.withOpacity(0.12);
    for (var level = 1; level <= 4; level++) {
      canvas.drawPath(polygon(level / 4), gridPaint);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, point(i, 1), gridPaint);
    }

    // Data polygon
    final data = Path();
    for (var i = 0; i < n; i++) {
      final p = point(i, (values[i] / 100).clamp(0.0, 1.0) * progress);
      i == 0 ? data.moveTo(p.dx, p.dy) : data.lineTo(p.dx, p.dy);
    }
    data.close();

    canvas.drawPath(
      data,
      Paint()
        ..style = PaintingStyle.fill
        ..color = goldColor.withOpacity(isDark ? 0.28 : 0.22),
    );
    canvas.drawPath(
      data,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = goldColor,
    );

    // Dots
    for (var i = 0; i < n; i++) {
      canvas.drawCircle(
        point(i, (values[i] / 100).clamp(0.0, 1.0) * progress),
        4.5,
        Paint()..color = isDark ? Colors.white : goldColor,
      );
    }

    // Labels
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / n;
      final dir = Offset(math.cos(a), math.sin(a));

      final tp = TextPainter(
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        text: TextSpan(
          children: [
            TextSpan(
              text: '${labels[i]}\n',
              style: TextStyle(
                color: textSecondary,
                fontSize: 11,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(
              text: '${values[i].round()}%',
              style: TextStyle(
                color: textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      )..layout();

      final anchor = center + dir * (radius + 12);
      final topLeft = anchor -
          Offset(tp.width / 2, tp.height / 2) +
          Offset(dir.dx * tp.width / 2, dir.dy * tp.height / 2);
      tp.paint(canvas, topLeft);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.progress != progress || old.values != values || old.isDark != isDark;
}