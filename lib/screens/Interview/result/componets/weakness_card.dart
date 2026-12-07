import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'insight_list_card.dart';

class WeaknessCard extends StatelessWidget {
  const WeaknessCard({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return InsightListCard(
      title: 'Weaknesses',
      headerIcon: Icons.trending_down_rounded,
      itemIcon: Icons.error_outline_rounded,
      accent: AppColors.accent,
      items: items,
    );
  }
}