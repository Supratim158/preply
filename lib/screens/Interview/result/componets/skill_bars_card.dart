import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/theme/app_colors.dart';
import 'section_header.dart';

class SkillBarsCard extends StatelessWidget {
  const SkillBarsCard({
    super.key,
    required this.technical,
    required this.communication,
    required this.problemSolving,
    required this.behavioral,
  });

  final int technical;
  final int communication;
  final int problemSolving;
  final int behavioral;

  @override
  Widget build(BuildContext context) {
    final items = <(String, int)>[
      ('Technical', technical),
      ('Communication', communication),
      ('Problem Solving', problemSolving),
      ('Behavioral / HR', behavioral),
    ];

    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            icon: Icons.bar_chart_rounded,
            title: 'Skill Breakdown',
          ),
          const SizedBox(height: 18),
          for (final item in items) _SkillRow(label: item.$1, value: item.$2),
        ],
      ),
    );
  }
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: (value / 100).clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 9,
                  backgroundColor: context.isDark
                      ? Colors.white.withOpacity(0.09)
                      : Colors.black.withOpacity(0.06),
                  valueColor: AlwaysStoppedAnimation<Color>(context.goldColor),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 42,
            child: Text(
              '$value%',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}