import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import 'glass_card.dart';

/// Glass section used for Resume Summary, Strengths, Weaknesses and AI Suggestions.
/// Pass either [paragraph] or [items].
class InsightCard extends StatelessWidget {
  const InsightCard({
    super.key,
    required this.title,
    required this.icon,
    this.paragraph,
    this.items = const [],
    this.itemIcon = Icons.check_circle_outline_rounded,
    this.itemIconColor,
    this.numbered = false,
  });

  final String title;
  final IconData icon;
  final String? paragraph;
  final List<String> items;
  final IconData itemIcon;
  final Color? itemIconColor;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final gold = context.goldColor;
    final resolvedItemIconColor = itemIconColor ?? gold;
    final bodyStyle = TextStyle(
      color: context.textSecondary,
      fontSize: 14,
      height: 1.45,
    );

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: gold),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (paragraph != null)
            Text(
              paragraph!,
              style: bodyStyle,
            )
          else
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 22,
                      child: numbered
                          ? Text(
                              '${i + 1}.',
                              style: bodyStyle.copyWith(
                                color: gold,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(itemIcon, size: 16, color: resolvedItemIconColor),
                            ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(items[i], style: bodyStyle)),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}