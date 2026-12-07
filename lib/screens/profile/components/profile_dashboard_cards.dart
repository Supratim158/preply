import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class DashboardStatsCards extends StatelessWidget {
  final String resumeScore;
  final String interviewScore;
  final int remindersDone;
  final int totalReminders;
  final int interviewsDone;

  const DashboardStatsCards({
    super.key,
    this.resumeScore = '--',
    this.interviewScore = '--',
    this.remindersDone = 0,
    this.totalReminders = 0,
    this.interviewsDone = 0,
  });

  @override
  Widget build(BuildContext context) {
    final resNum = num.tryParse(resumeScore);
    final resProgress = resNum != null ? (resNum / 100.0).clamp(0.0, 1.0) : 0.0;

    final intNum = num.tryParse(interviewScore);
    final intProgress = intNum != null ? (intNum / 100.0).clamp(0.0, 1.0) : 0.0;

    final appProgress = totalReminders > 0
        ? (remindersDone / totalReminders).clamp(0.0, 1.0)
        : 0.0;

    final intCountProgress = (interviewsDone / 10.0).clamp(0.0, 1.0);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.12,
      children: [
        // 1. Resume Score
        _StatCard(
          title: 'Resume Score',
          value: resumeScore != '--' ? resumeScore : '--',
          suffix: resumeScore != '--' ? '/100' : '',
          subtitle: resumeScore != '--'
              ? 'Recent ATS match'
              : 'No resume analyzed',
          icon: Icons.description_outlined,
          subtitleIcon: Icons.auto_awesome_rounded,
          color: const Color(0xFF818CF8),
          progress: resProgress,
        ),

        // 2. Interview Score
        _StatCard(
          title: 'Interview Score',
          value: interviewScore != '--' ? interviewScore : '--',
          suffix: interviewScore != '--' ? '/100' : '',
          subtitle: interviewScore != '--'
              ? 'Recent interview score'
              : 'No mock interview yet',
          icon: Icons.mic_none_rounded,
          subtitleIcon: Icons.verified_rounded,
          color: const Color(0xFFC084FC),
          progress: intProgress,
        ),

        // 3. Applications Tracked
        _StatCard(
          title: 'Applications Tracked',
          value: '$remindersDone',
          suffix: totalReminders > 0 ? '/ $totalReminders' : '',
          subtitle: totalReminders > 0
              ? '$remindersDone tracked of $totalReminders'
              : 'No applications tracked',
          icon: Icons.track_changes_rounded,
          subtitleIcon: Icons.task_alt_rounded,
          color: const Color(0xFF34D399),
          progress: appProgress,
        ),

        // 4. Interviews Done
        _StatCard(
          title: 'Interviews Done',
          value: '$interviewsDone',
          suffix: interviewsDone == 1 ? 'done' : 'done',
          subtitle: interviewsDone > 0
              ? '$interviewsDone completed'
              : '0 sessions done',
          icon: Icons.verified_outlined,
          subtitleIcon: Icons.military_tech_rounded,
          color: const Color(0xFFFBBF24),
          progress: intCountProgress,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String suffix;
  final String subtitle;
  final IconData icon;
  final IconData subtitleIcon;
  final Color color;
  final double progress;

  const _StatCard({
    required this.title,
    required this.value,
    required this.suffix,
    required this.subtitle,
    required this.icon,
    required this.subtitleIcon,
    required this.color,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.isDark
                ? context.cardBg
                : Colors.white.withOpacity(0.20),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: context.cardBorder,
              width: 0.9,
            ),
            boxShadow: context.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title & Icon badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withOpacity(0.12),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 20,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Main value & Suffix
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ),
                  if (suffix.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        suffix,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.textMuted,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 8),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: context.isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),

              const Spacer(),

              // Subtitle
              Row(
                children: [
                  Icon(
                    subtitleIcon,
                    color: color.withOpacity(0.9),
                    size: 13,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color.withOpacity(0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
