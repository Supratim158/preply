import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

/// Tappable row used for picking date / time in the add-reminder page.
class DateTimeField extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const DateTimeField({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: context.innerCardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.innerCardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: context.textSecondary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(color: context.textPrimary, fontSize: 15)),
            ),
            Icon(Icons.chevron_right, color: context.textMuted),
          ],
        ),
      ),
    );
  }
}
