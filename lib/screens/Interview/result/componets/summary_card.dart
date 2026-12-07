import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/theme/app_colors.dart';
import 'section_header.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            icon: Icons.description_rounded,
            title: 'Interview Summary',
          ),
          const SizedBox(height: 14),
          Text(
            summary.isEmpty ? 'No summary available.' : summary,
            style: TextStyle(
              color: summary.isEmpty
                  ? context.textMuted
                  : context.textSecondary,
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}