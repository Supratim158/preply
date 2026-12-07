import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

/// Palette taken from AnimatedBackground (black base + warm gold glow/lines).
class AtsColors {
  static const gold = Color(0xFFFFD98A);
  static const goldSoft = Color(0xFFFFE7AD);
  static const cream = Color(0xFFFFF1C2);
  static const good = Color(0xFFFFE7AD);
  static const warn = Color(0xFFFFB36B);
}

/// Glassmorphic container: blurred backdrop + warm translucent gradient + hairline gold border.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: r,
                color: color ?? context.cardBg,
                border: Border.all(
                  color: borderColor ?? context.cardBorder,
                  width: 1.1,
                ),
                boxShadow: context.cardShadow,
              ),
              child: InkWell(
                onTap: onTap,
                borderRadius: r,
                splashColor: AtsColors.gold.withOpacity(0.10),
                highlightColor: AtsColors.gold.withOpacity(0.05),
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
