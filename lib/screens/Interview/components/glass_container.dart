import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';

/// Shared theme colors matching AnimatedBackground (black + warm gold).
class GlassColors {
  static const Color gold = Color(0xFFFFD98A);
  static const Color goldSoft = Color(0xFFFFE7AD);
  static const Color cream = Color(0xFFFFF1C2);
  static const Color muted = Color(0xFFCFC3A3);
  static const Color red = Color(0xFFFF5A6E);
}

class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.blur = 18,
    this.opacity = 0.07,
    this.borderColor,
    this.tint,
    this.glowColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blur;
  final double opacity;
  final Color? borderColor;
  final Color? tint; // overrides the white fill (e.g. red button)
  final Color? glowColor;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final fill = tint != null
        ? tint!.withOpacity(opacity)
        : (isDark
            ? Colors.white.withOpacity(opacity)
            : Colors.white.withOpacity(0.68));
    final resolvedShadows = isDark
        ? [
            BoxShadow(
              color: (glowColor ?? AppColors.gold).withOpacity(0.07),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ]
        : [
            BoxShadow(
              color: const Color(0xFF64748B).withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.60),
              blurRadius: 1,
              offset: const Offset(0, 1),
            ),
          ];

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: resolvedShadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: borderColor ??
                    (isDark
                        ? Colors.white.withOpacity(0.16)
                        : Colors.white.withOpacity(0.85)),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}