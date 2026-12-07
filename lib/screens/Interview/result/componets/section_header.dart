import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.accent,
  });

  final IconData icon;
  final String title;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = accent ?? context.goldColor;

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: effectiveAccent.withOpacity(0.15),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: effectiveAccent.withOpacity(0.4)),
          ),
          child: Icon(icon, color: effectiveAccent, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}