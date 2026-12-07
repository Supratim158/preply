import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/theme/app_colors.dart';
import 'section_header.dart';

class InsightListCard extends StatelessWidget {
  const InsightListCard({
    super.key,
    required this.title,
    required this.headerIcon,
    required this.itemIcon,
    required this.accent,
    required this.items,
  });

  final String title;
  final IconData headerIcon;
  final IconData itemIcon;
  final Color accent;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(icon: headerIcon, title: title, accent: accent),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Text(
              'Nothing to show yet.',
              style: TextStyle(color: context.textMuted, fontSize: 13),
            )
          else
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(itemIcon, color: accent, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          color: context.textSecondary,
                          fontSize: 14,
                          height: 1.45,
                        ),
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