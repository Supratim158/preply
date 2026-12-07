// File: lib/widgets/onboarding_layout.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'animated_bg.dart';
import 'onboarding_illustration.dart';
import 'onboarding_indicator.dart';

/// Shared layout for all three onboarding pages with AnimatedBackground.
class OnboardingLayout extends StatelessWidget {
  const OnboardingLayout({
    super.key,
    required this.mainIcon,
    required this.floatingIcons,
    required this.title,
    required this.description,
    required this.pageIndex,
    required this.actions,
    this.previousIndex,
    this.onSkip,
  });

  final IconData mainIcon;
  final List<IconData> floatingIcons;
  final String title;
  final String description;
  final int pageIndex;
  final int? previousIndex;
  final VoidCallback? onSkip;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final accentColor =
        isDark ? AppColors.gold : Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final illustrationSize = math
                  .min(constraints.maxWidth * 0.78, constraints.maxHeight * 0.40)
                  .clamp(180.0, 360.0)
                  .toDouble();

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                height: 48,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Logo with no background box
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.asset(
                                          'assets/images/logo.png',
                                          width: 36,
                                          height: 36,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                            Icons.auto_awesome_rounded,
                                            size: 30,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          'P R Ξ P L Y',
                                          style: TextStyle(
                                            color: context.textPrimary,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (onSkip != null)
                                      TextButton(
                                        onPressed: onSkip,
                                        style: TextButton.styleFrom(
                                          foregroundColor: accentColor,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                        ),
                                        child: Text(
                                          'Skip',
                                          style: TextStyle(
                                            color: accentColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              OnboardingIllustration(
                                mainIcon: mainIcon,
                                floatingIcons: floatingIcons,
                                size: illustrationSize,
                              ),
                              const Spacer(),
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: 1),
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) => Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, (1 - value) * 16),
                                    child: child,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: context.textPrimary,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      description,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: context.textSecondary,
                                        fontSize: 15,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 28),
                              OnboardingIndicator(
                                currentIndex: pageIndex,
                                fromIndex: previousIndex,
                              ),
                              const SizedBox(height: 28),
                              actions,
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
