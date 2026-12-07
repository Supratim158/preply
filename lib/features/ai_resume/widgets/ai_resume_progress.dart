import 'package:flutter/material.dart';
import '../../../screens/home/chatbot/components/chat_colors.dart';
import '../../../theme/app_colors.dart';

class AiResumeProgressIndicator extends StatelessWidget {
  final int currentQuestion;
  final int totalQuestions;
  final double progress;

  const AiResumeProgressIndicator({
    super.key,
    required this.currentQuestion,
    required this.totalQuestions,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final percentInt = (progress * 100).round().clamp(0, 100);
    final displayQuestion = currentQuestion.clamp(1, totalQuestions);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.04)
            : Colors.black.withOpacity(0.03),
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.black.withOpacity(0.06),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.psychology_outlined,
                    size: 16,
                    color: context.goldColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Question $displayQuestion of $totalQuestions',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark
                      ? ChatColors.gold.withOpacity(0.15)
                      : const Color(0xFFD97706).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$percentInt%',
                  style: TextStyle(
                    color: isDark
                        ? ChatColors.gold
                        : const Color(0xFFB45309),
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 6,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    backgroundColor: isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      context.goldColor,
                    ),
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
