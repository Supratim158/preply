import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_button.dart';

import 'interview_setup_sheet.dart';

class InterviewIntroCard extends StatelessWidget {
  final VoidCallback? onAfterSheet;

  const InterviewIntroCard({
    super.key,
    this.onAfterSheet,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: context.cardBg,
            boxShadow: context.cardShadow,
            border: Border.all(
              color: context.cardBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon and label
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? const Color(0xFF6485FF).withOpacity(0.18)
                          : const Color(0xFF2563EB).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.psychology_alt_rounded,
                      color: context.isDark
                          ? const Color(0xFF9BB5FF)
                          : const Color(0xFF2563EB),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI INTERVIEW COACH',
                          style: TextStyle(
                            color: context.isDark
                                ? const Color(0xFF9BB5FF)
                                : const Color(0xFF1D4ED8),
                            fontSize: 13.5,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Practice makes progress',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Text(
                'Ready for your next interview?',
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 22,
                  height: 1.25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Practice with AI-powered mock interviews, '
                'answer role-specific questions, and get '
                'feedback to improve your performance.',
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 18),

              // Feature highlights
              const _FeatureRow(
                icon: Icons.check_circle_outline_rounded,
                text: 'Technical, HR and behavioral questions',
              ),
              const SizedBox(height: 10),
              const _FeatureRow(
                icon: Icons.analytics_outlined,
                text: 'AI feedback and answer evaluation',
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: AnimatedButton(
                  text: 'Start Mock Interview',
                  icon: Icons.mic_rounded,
                  onPressed: () async {
                    await showInterviewSetupSheet(
                      context: context,
                    );
                    onAfterSheet?.call();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: context.isDark
              ? const Color(0xFF91ADFF)
              : const Color(0xFF2563EB),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}