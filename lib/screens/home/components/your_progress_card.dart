import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';

class YourProgressCard extends StatelessWidget {
  final String resumeScore;
  final String interviewScore;
  final int interviewsDone;
  final int remindersDone;
  final int totalReminders;

  final VoidCallback? onResumeTap;
  final VoidCallback? onInterviewTap;
  final VoidCallback? onApplicationsTap;
  final VoidCallback? onInterviewsDoneTap;

  const YourProgressCard({
    super.key,
    this.resumeScore = '--',
    this.interviewScore = '--',
    this.interviewsDone = 0,
    this.remindersDone = 0,
    this.totalReminders = 0,
    this.onResumeTap,
    this.onInterviewTap,
    this.onApplicationsTap,
    this.onInterviewsDoneTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Progress',
          style: TextStyle(
            color: context.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          padding: EdgeInsets.zero,
          childAspectRatio: 1.25,
          children: [
            // 1st Card - Resume Score (Top Left)
            _ProgressItem(
              icon: Icons.description_outlined,
              color: const Color(0xFF8265FF),
              title: 'Resume Score',
              value: '$resumeScore / 100',
              subtitle: resumeScore != '--'
                  ? 'Recent resume score'
                  : 'Analyze your resume',
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(4),
              ),
              onTap: onResumeTap,
            ),

            // 2nd Card - Interview Score (Top Right)
            _ProgressItem(
              icon: Icons.mic_none_rounded,
              color: const Color(0xFFAD69FF),
              title: 'Interview Score',
              value: '$interviewScore / 100',
              subtitle: interviewScore != '--'
                  ? 'Recent interview score'
                  : 'Practice mock interview',
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(20),
              ),
              onTap: onInterviewTap,
            ),

            // 3rd Card - Applications Tracked (Bottom Left)
            _ProgressItem(
              icon: Icons.track_changes_rounded,
              color: const Color(0xFF34D399),
              title: 'Applications Tracked',
              value: '$remindersDone / $totalReminders',
              subtitle: totalReminders > 0
                  ? '$remindersDone tracked out of $totalReminders'
                  : 'Track job applications',
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(4),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              onTap: onApplicationsTap,
            ),

            // 4th Card - Interviews Done (Bottom Right)
            _ProgressItem(
              icon: Icons.verified_outlined,
              color: const Color(0xFFFFAA32),
              title: 'Interviews Done',
              value: '$interviewsDone',
              subtitle: interviewsDone > 0
                  ? '$interviewsDone completed'
                  : 'No interviews yet',
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              onTap: onInterviewsDoneTap,
            ),
          ],
        ),
      ],
    );
  }
}

class _ProgressItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const _ProgressItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: borderRadius,
                border: Border.all(
                  color: context.cardBorder,
                  width: 0.8,
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFF64748B).withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Icon
                  Icon(
                    icon,
                    color: color,
                    size: 25,
                  ),

                  const SizedBox(height: 7),

                  // Title
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFB8B8C5)
                          : const Color(0xFF475569),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Score / Value
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Subtitle
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFAAAAAF)
                          : const Color(0xFF64748B),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
