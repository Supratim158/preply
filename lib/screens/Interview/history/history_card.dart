import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/screens/Interview/history/interview_history_item.dart';
import 'package:preply/theme/app_colors.dart';

class HistoryCard extends StatelessWidget {
  const HistoryCard({
    super.key,
    required this.item,
    required this.onViewDetails,
    this.isLoading = false,
  });

  final InterviewHistoryItem item;
  final VoidCallback onViewDetails;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              _ScoreRing(score: item.score),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.jobRole,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: item.isCompleted
                                ? const Color(0xFF37D6A0).withOpacity(0.12)
                                : const Color(0xFFF59E0B).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item.isCompleted ? 'Complete' : 'Incomplete',
                            style: TextStyle(
                              color: item.isCompleted
                                  ? const Color(0xFF37D6A0)
                                  : const Color(0xFFF59E0B),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.calendar_today_rounded,
                      text: item.dateLabel,
                    ),
                    const SizedBox(height: 4),
                    _InfoRow(
                      icon: Icons.access_time_rounded,
                      text: '${item.timeLabel}  ·  ${item.relativeLabel}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: context.dividerColor, height: 1),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: isLoading ? null : onViewDetails,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 46,
              width: double.infinity,
              decoration: BoxDecoration(
                color: !item.isCompleted
                    ? (context.isDark
                        ? Colors.white.withOpacity(0.04)
                        : Colors.black.withOpacity(0.04))
                    : (context.isDark
                        ? AppColors.gold.withOpacity(isLoading ? 0.08 : 0.16)
                        : context.goldColor.withOpacity(isLoading ? 0.08 : 0.14)),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: !item.isCompleted
                      ? (context.isDark
                          ? Colors.white.withOpacity(0.08)
                          : Colors.black.withOpacity(0.08))
                      : context.goldColor.withOpacity(context.isDark ? 0.55 : 0.45),
                ),
              ),
              child: Center(
                child: isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            context.goldColor.withOpacity(0.9),
                          ),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.isCompleted
                                ? 'See full details'
                                : 'Incomplete',
                            style: TextStyle(
                              color: !item.isCompleted
                                  ? context.textMuted
                                  : (context.isDark
                                      ? AppColors.cream
                                      : context.goldSoftColor),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            item.isCompleted
                                ? Icons.arrow_forward_rounded
                                : Icons.lock_outline_rounded,
                            color: !item.isCompleted
                                ? context.textMuted
                                : (context.isDark
                                    ? AppColors.cream
                                    : context.goldSoftColor),
                            size: 18,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 13,
          color: context.goldColor.withOpacity(context.isDark ? 0.7 : 0.85),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: (score / 100).clamp(0.0, 1.0),
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              backgroundColor: context.isDark
                  ? Colors.white.withOpacity(0.09)
                  : Colors.black.withOpacity(0.06),
              valueColor: AlwaysStoppedAnimation<Color>(context.goldColor),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 22,
                  height: 1.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '/ 100',
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}