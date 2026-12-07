import 'package:flutter/material.dart';
import '../../../screens/resume/components/glass_card.dart';
import '../../../theme/app_colors.dart';
import '../models/ats_comparison.dart';

class AiResumeScoreComparison extends StatelessWidget {
  final AtsComparison comparison;

  const AiResumeScoreComparison({
    super.key,
    required this.comparison,
  });

  @override
  Widget build(BuildContext context) {
    final orig = comparison.originalScore;
    final opt = comparison.optimizedScore;
    final diff = comparison.difference;
    final hasImproved = comparison.hasImproved;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 18,
                    color: context.goldColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'ATS Score Comparison',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (hasImproved)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF22C55E).withOpacity(0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        size: 15,
                        color: Color(0xFF22C55E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+$diff points',
                        style: const TextStyle(
                          color: Color(0xFF22C55E),
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              // Original Score Card
              Expanded(
                child: _ScoreCard(
                  title: 'Original ATS',
                  score: orig,
                  color: context.textSecondary,
                  isOptimized: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: context.textMuted,
                  size: 20,
                ),
              ),
              // Optimized Score Card
              Expanded(
                child: _ScoreCard(
                  title: 'Optimized ATS',
                  score: opt,
                  color: context.goldColor,
                  isOptimized: true,
                ),
              ),
            ],
          ),
          if (comparison.optimizedBreakdown != null) ...[
            const SizedBox(height: 16),
            _CategoryScoresGrid(breakdown: comparison.optimizedBreakdown!),
          ],
        ],
      ),
    );
  }
}

class _CategoryScoresGrid extends StatelessWidget {
  final Map<String, dynamic> breakdown;

  const _CategoryScoresGrid({required this.breakdown});

  @override
  Widget build(BuildContext context) {
    final tech = (breakdown['technicalSkillsMatching'] as num?)?.toInt();
    final kw = (breakdown['keywordMatching'] as num?)?.toInt();
    final exp = (breakdown['workExperienceRelevance'] as num?)?.toInt();
    final proj = (breakdown['projectRelevance'] as num?)?.toInt();
    final struct = (breakdown['resumeStructure'] as num?)?.toInt();
    final ach = (breakdown['achievementsAndQuantification'] as num?)?.toInt();

    if (tech == null && kw == null && exp == null) {
      return const SizedBox.shrink();
    }

    final categories = [
      {'label': 'Tech Skills (30%)', 'score': tech ?? 0},
      {'label': 'Keywords (20%)', 'score': kw ?? 0},
      {'label': 'Experience (20%)', 'score': exp ?? 0},
      {'label': 'Projects (10%)', 'score': proj ?? 0},
      {'label': 'Structure (10%)', 'score': struct ?? 0},
      {'label': 'Achievements (10%)', 'score': ach ?? 0},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.isDark
            ? Colors.black.withOpacity(0.2)
            : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.isDark
              ? Colors.white.withOpacity(0.06)
              : Colors.black.withOpacity(0.04),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Score Category Breakdown',
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              final score = cat['score'] as int;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: context.isDark
                      ? Colors.white.withOpacity(0.04)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: context.isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${cat['label']}: ',
                      style: TextStyle(
                        color: context.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$score',
                      style: TextStyle(
                        color: score >= 80
                            ? const Color(0xFF22C55E)
                            : (score >= 60
                                ? context.goldColor
                                : AtsColors.warn),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String title;
  final int score;
  final Color color;
  final bool isOptimized;

  const _ScoreCard({
    required this.title,
    required this.score,
    required this.color,
    required this.isOptimized,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark
            ? (isOptimized
                ? context.goldColor.withOpacity(0.08)
                : Colors.white.withOpacity(0.03))
            : (isOptimized
                ? context.goldColor.withOpacity(0.10)
                : Colors.black.withOpacity(0.03)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOptimized
              ? context.goldColor.withOpacity(0.35)
              : (isDark
                  ? Colors.white.withOpacity(0.08)
                  : Colors.black.withOpacity(0.06)),
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: score.toDouble()),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${value.round()}',
                    style: TextStyle(
                      color: color,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    '/100',
                    style: TextStyle(
                      color: context.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 4,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: (score / 100).clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                builder: (context, val, _) {
                  return LinearProgressIndicator(
                    value: val,
                    backgroundColor: isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
