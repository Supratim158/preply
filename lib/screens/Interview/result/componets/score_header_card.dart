import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/theme/app_colors.dart';

class ScoreHeaderCard extends StatelessWidget {
  const ScoreHeaderCard({super.key, required this.score});

  final int score; // 0-100

  String get _label {
    if (score >= 85) return 'Excellent performance';
    if (score >= 70) return 'Good job';
    if (score >= 50) return 'Keep practicing';
    return 'Needs improvement';
  }

  @override
  Widget build(BuildContext context) {
    final gold = context.goldColor;

    return GlassContainer(
      radius: 28,
      glowColor: gold,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gold.withOpacity(0.16),
              border: Border.all(
                  color: gold.withOpacity(0.8), width: 1.8),
              boxShadow: [
                BoxShadow(
                  color: gold.withOpacity(0.25),
                  blurRadius: 26,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(Icons.emoji_events_rounded,
                color: gold, size: 46),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'INTERVIEW SCORE',
                  style: TextStyle(
                    color: context.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: score.toDouble()),
                      duration: const Duration(milliseconds: 1200),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => Text(
                        v.round().toString(),
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 46,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '/ 100',
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _label,
                  style: TextStyle(
                    color: gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}