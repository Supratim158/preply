import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'glass_container.dart';

class ParticipantCard extends StatelessWidget {
  const ParticipantCard({
    super.key,
    required this.label,
    required this.isActive,
  });

  final String label;
  final bool isActive; // speaking / recording

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: GlassContainer(
        radius: 28,
        padding: const EdgeInsets.all(16),
        borderColor: isActive
            ? AppColors.gold.withOpacity(0.7)
            : Colors.white.withOpacity(0.16),
        glowColor: isActive ? AppColors.gold : null,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                label,
                style: TextStyle(
                  color: AppColors.mutedGold,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold.withOpacity(isActive ? 0.22 : 0.10),
                    border: Border.all(
                      color: AppColors.gold.withOpacity(isActive ? 0.8 : 0.35),
                      width: 1.8,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.gold.withOpacity(0.32),
                              blurRadius: 28,
                              spreadRadius: 3,
                            ),
                          ]
                        : null,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.cream,
                    size: 56,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}