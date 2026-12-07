// File: lib/widgets/onboarding_illustration.dart
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Icon-based illustration with gently floating chips matching AnimatedBackground theme.
class OnboardingIllustration extends StatefulWidget {
  const OnboardingIllustration({
    super.key,
    required this.mainIcon,
    required this.floatingIcons,
    required this.size,
  });

  final IconData mainIcon;
  final List<IconData> floatingIcons; // up to 3
  final double size;

  @override
  State<OnboardingIllustration> createState() => _OnboardingIllustrationState();
}

class _OnboardingIllustrationState extends State<OnboardingIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  static const _alignments = [
    Alignment(-0.92, -0.4),
    Alignment(0.95, 0.0),
    Alignment(-0.4, 0.92),
  ];

  static const _chipColorsLight = [
    AppColors.primary,
    Color(0xFF0EA5E9),
    AppColors.accent,
  ];

  static const _chipColorsDark = [
    Color(0xFFFFD98A),
    Color(0xFFFFE7AD),
    Color(0xFFFFF1C2),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final size = widget.size;
    final chipSize = size * 0.2;

    final primaryAccent = isDark ? AppColors.gold : AppColors.primary;
    final mainGradient = isDark
        ? const LinearGradient(
            colors: [
              Color(0xFFFFB300),
              Color(0xFFFFD54F),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : AppColors.brandGradient;

    final chipColors = isDark ? _chipColorsDark : _chipColorsLight;

    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_controller.value) - 0.5;
          return Stack(
            alignment: Alignment.center,
            children: [
              // Outer ambient glow ring
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      primaryAccent.withOpacity(isDark ? 0.22 : 0.2),
                      primaryAccent.withOpacity(0.01),
                    ],
                  ),
                ),
              ),

              // Floating central orb
              Transform.translate(
                offset: Offset(0, t * 10),
                child: Container(
                  width: size * 0.56,
                  height: size * 0.56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: mainGradient,
                    boxShadow: [
                      BoxShadow(
                        color: primaryAccent.withOpacity(isDark ? 0.35 : 0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.mainIcon,
                    color: isDark ? const Color(0xFF1E1700) : Colors.white,
                    size: size * 0.28,
                  ),
                ),
              ),

              // Floating orbiting glass chips
              for (var i = 0; i < widget.floatingIcons.length && i < 3; i++)
                Align(
                  alignment: _alignments[i],
                  child: Transform.translate(
                    offset: Offset(0, i.isEven ? -t * 14 : t * 14),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(chipSize * 0.32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          width: chipSize,
                          height: chipSize,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.white.withOpacity(0.80),
                            borderRadius:
                                BorderRadius.circular(chipSize * 0.32),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withOpacity(0.14)
                                  : Colors.black.withOpacity(0.08),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.floatingIcons[i],
                            color: chipColors[i],
                            size: chipSize * 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
