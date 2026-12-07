import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class EmptyReminders extends StatelessWidget {
  final String? message;

  const EmptyReminders({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = (message != null && message!.trim().isNotEmpty)
        ? message!.trim()
        : 'No reminder';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.cardBg,
                shape: BoxShape.circle,
                border: Border.all(color: context.cardBorder),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 44,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              displayText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'No reminders scheduled for this date',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
