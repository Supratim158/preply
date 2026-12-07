import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ReminderSkeleton extends StatelessWidget {
  const ReminderSkeleton({super.key});

  Widget _box({
    required double width,
    required double height,
    double radius = 12,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                _box(
                    width: 70,
                    height: 70,
                  radius: 35
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _box(
                      width: 150,
                      height: 18,
                      radius: 8,
                    ),
                    const SizedBox(height: 10),
                    _box(
                      width: 200,
                      height: 14,
                      radius: 8,
                    ),
                  ],
                )
              ],
            )
        )
    );
  }
}
