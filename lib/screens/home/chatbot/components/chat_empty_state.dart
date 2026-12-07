import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';

import 'chat_colors.dart';

class ChatEmptyState extends StatelessWidget {
  const ChatEmptyState({
    super.key,
    required this.heading,
    required this.subtitle,
    required this.suggestions,
    required this.onTap,
  });

  final String heading;
  final String subtitle;
  final List<String> suggestions;
  final void Function(String) onTap;

  IconData _iconFor(String text) {
    final l = text.toLowerCase();
    if (l.contains('what can you do')) return Icons.auto_awesome_rounded;
    if (l.contains('domain') || l.contains('select')) return Icons.explore_rounded;
    if (l.contains('yourself')) return Icons.smart_toy_outlined;
    if (l.contains('myself') || l.contains('profile')) return Icons.person_outline_rounded;
    return Icons.chat_bubble_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? ChatColors.gold.withOpacity(0.12)
                    : const Color(0xFFD97706).withOpacity(0.12),
                border: Border.all(
                  color: isDark
                      ? ChatColors.gold.withOpacity(0.25)
                      : const Color(0xFFD97706).withOpacity(0.25),
                ),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 32,
                color: isDark ? ChatColors.gold : const Color(0xFFD97706),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              heading,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final s in suggestions)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onTap(s),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: isDark
                              ? Colors.white.withOpacity(0.06)
                              : Colors.white.withOpacity(0.75),
                          border: Border.all(
                            color: isDark
                                ? ChatColors.gold.withOpacity(0.35)
                                : context.goldColor.withOpacity(0.35),
                          ),
                          boxShadow: context.cardShadow,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _iconFor(s),
                              size: 16,
                              color: isDark
                                  ? ChatColors.gold
                                  : const Color(0xFFD97706),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              s,
                              style: TextStyle(
                                color: isDark
                                    ? ChatColors.goldSoft
                                    : context.goldSoftColor,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
