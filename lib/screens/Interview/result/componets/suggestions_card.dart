import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'insight_list_card.dart';

class SuggestionsCard extends StatelessWidget {
  const SuggestionsCard({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return InsightListCard(
      title: 'AI Suggestions to Improve',
      headerIcon: Icons.auto_awesome_rounded,
      itemIcon: Icons.lightbulb_rounded,
      accent: context.goldColor,
      items: items,
    );
  }
}