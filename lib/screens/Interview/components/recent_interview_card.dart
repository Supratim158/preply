
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_button.dart';

class RecentInterviewCard extends StatelessWidget {
  final String score;
  final String role;
  final String interviewDate;
  final String duration;
  final String performance;
  final bool isCompleted;
  final VoidCallback onSeeDetails;

  const RecentInterviewCard({
    super.key,
    required this.score,
    required this.role,
    required this.interviewDate,
    required this.duration,
    required this.performance,
    this.isCompleted = true,
    required this.onSeeDetails,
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
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Recent Interview',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF37D6A0).withOpacity(0.12)
                          : const Color(0xFFF59E0B).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.cancel_outlined,
                          size: 14,
                          color: isCompleted
                              ? const Color(0xFF37D6A0)
                              : const Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isCompleted ? 'Complete' : 'Incomplete',
                          style: TextStyle(
                            color: isCompleted
                                ? const Color(0xFF37D6A0)
                                : const Color(0xFFF59E0B),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Score section
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF6485FF)
                              .withOpacity(0.24),
                          const Color(0xFF9B6DFF)
                              .withOpacity(0.12),
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFF7898FF)
                            .withOpacity(0.55),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          score,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'SCORE',
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 18),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          role,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _InfoRow(
                          icon: Icons.calendar_today_rounded,
                          text: interviewDate,
                        ),
                        const SizedBox(height: 7),
                        _InfoRow(
                          icon: Icons.timer_outlined,
                          text: duration,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Performance feedback
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.isDark ? context.innerCardBg : const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.isDark ? context.innerCardBorder : const Color(0xFFC7D2FE),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: context.isDark ? const Color(0xFF9B8AFF) : const Color(0xFF6366F1),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Performance Insight',
                            style: TextStyle(
                              color: context.isDark ? context.textPrimary : const Color(0xFF4338CA),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            performance,
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Detailed report button
              SizedBox(
                width: double.infinity,
                child: AnimatedButton(
                  text: isCompleted ? 'See Details' : 'Incomplete',
                  icon: isCompleted ? Icons.arrow_forward_rounded : Icons.lock_outline_rounded,
                  onPressed: onSeeDetails,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: const Color(0xFF91ADFF),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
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
