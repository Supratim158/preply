import 'package:flutter/material.dart';
import 'package:preply/screens/resume/components/ats_score_ring.dart';
import 'package:preply/screens/resume/components/glass_card.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_button.dart';

/// Glass container with the target role, ATS score ring, and full report button.
class RecentResumeScore extends StatelessWidget {
  const RecentResumeScore({
    super.key,
    this.score = 84,
    this.scoreLabel = 'ATS Score',
    this.targetRole,
    this.buttonText = 'View full report',
    required this.onPressed,
  });

  final int score;
  final String scoreLabel;
  final String? targetRole;
  final String buttonText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      color: context.cardBg,
      borderColor: context.cardBorder,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Target Role Section
          if (targetRole != null && targetRole!.trim().isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: context.goldColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: context.goldColor.withOpacity(0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.work_outline_rounded,
                    color: context.goldColor,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      targetRole!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.goldColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 2. ATS Score Ring
          AtsScoreRing(
            score: score.clamp(0, 100),
            label: scoreLabel,
            size: 160,
          ),

          const SizedBox(height: 18),

          // 3. Full Report CTA
          AnimatedButton(
            text: buttonText,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
