import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'glass_container.dart';

class InterviewAppBar extends StatelessWidget {
  const InterviewAppBar({super.key, required this.onEndInterview});

  final VoidCallback onEndInterview;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          GlassContainer(
            padding: const EdgeInsets.all(10),
            radius: 14,
            child: const Icon(
              Icons.mic_external_on_rounded,
              color: AppColors.gold,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Mock Interview',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          GestureDetector(
            onTap: onEndInterview,
            child: GlassContainer(
              radius: 30,
              tint: AppColors.red,
              opacity: 0.20,
              glowColor: AppColors.red,
              borderColor: AppColors.red.withOpacity(0.55),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.call_end_rounded,
                      color: Color(0xFFFFB3BC), size: 16),
                  SizedBox(width: 6),
                  Text(
                    'End',
                    style: TextStyle(
                      color: Color(0xFFFFB3BC),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}