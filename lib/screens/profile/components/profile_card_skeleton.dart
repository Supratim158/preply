import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProfileCardSkeleton extends StatelessWidget {
  const ProfileCardSkeleton({super.key});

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
      baseColor: const Color(0xFF1E293B).withOpacity(0.6),
      highlightColor: const Color(0xFF334155).withOpacity(0.4),
      child: Container(
        // margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile image + name
            Row(
              children: [
                // Profile picture
                _box(
                  width: 82,
                  height: 82,
                  radius: 18,
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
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
                        radius: 7,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Education
            _box(
              width: 110,
              height: 16,
              radius: 8,
            ),

            const SizedBox(height: 10),

            _box(
              width: double.infinity,
              height: 45,
              radius: 12,
            ),

            const SizedBox(height: 20),

            // Experience
            _box(
              width: 120,
              height: 16,
              radius: 8,
            ),

            const SizedBox(height: 10),

            _box(
              width: double.infinity,
              height: 45,
              radius: 12,
            ),

            const SizedBox(height: 20),

            // Skills
            _box(
              width: 80,
              height: 16,
              radius: 8,
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _box(width: 70, height: 32, radius: 7),
                const SizedBox(width: 8),
                _box(width: 90, height: 32, radius: 7),
                const SizedBox(width: 8),
                _box(width: 65, height: 32, radius: 7),
              ],
            ),
          ],
        ),
      ),
    );
  }
}