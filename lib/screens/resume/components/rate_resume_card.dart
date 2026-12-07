import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_button.dart';
import 'ats_setup.dart';

class RateResumeCard extends StatelessWidget {
  final VoidCallback? onTap;
  final VoidCallback? onAfterSheet;
  final int? recentScore;
  final String? targetRole;

  const RateResumeCard({
    super.key,
    this.onTap,
    this.onAfterSheet,
    this.recentScore,
    this.targetRole,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF7EA7FF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 15,
          sigmaY: 15,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: context.cardBorder,
            ),
            boxShadow: context.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rate My Resume',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Optimize your resume for any job role',
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Resume analysis feature container
              const _InfoContainer(
                icon: Icons.description_outlined,
                title: 'Resume Analysis',
                subtitle: 'Check your resume against a job description',
                color: accent,
              ),

              const SizedBox(height: 12),

              // Job role matching feature container
              const _InfoContainer(
                icon: Icons.work_outline_rounded,
                title: 'Job Role Matching',
                subtitle: 'Find skill gaps and missing keywords',
                color: Color(0xFF34D399),
              ),

              const SizedBox(height: 20),

              // Navigation button
              AnimatedButton(
                text: "Rate My Resume",
                onPressed: () async {
                  if (onTap != null) {
                    onTap!();
                  } else {
                    await showAtsResumeSheet(context: context);
                    onAfterSheet?.call();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoContainer extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _InfoContainer({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.innerCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.innerCardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 12,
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
