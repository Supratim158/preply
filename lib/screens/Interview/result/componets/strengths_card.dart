import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'insight_list_card.dart';

class StrengthsCard extends StatelessWidget {
  const StrengthsCard({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return InsightListCard(
      title: 'Strengths',
      headerIcon: Icons.thumb_up_alt_rounded,
      itemIcon: Icons.check_circle_rounded,
      accent: AppColors.green,
      items: items,
    );
  }
}