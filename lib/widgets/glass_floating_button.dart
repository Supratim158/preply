
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

enum FloatingButtonType {
  icon,
  lottie,
}

class GlassFloatingButton extends StatelessWidget {
  final VoidCallback onPressed;
  final FloatingButtonType type;

  // Icon properties
  final IconData? icon;
  final Color iconColor;
  final double iconSize;

  // Lottie properties
  final String? lottiePath;

  // Size properties
  final double width;
  final double height;
  final double? size;

  // Glass effect properties
  final Color backgroundColor;
  final double blur;

  const GlassFloatingButton({
    super.key,
    required this.onPressed,
    this.type = FloatingButtonType.icon,

    // Icon defaults
    this.icon = Icons.auto_awesome,
    this.iconColor = Colors.white,
    this.iconSize = 28,

    // Lottie defaults
    this.lottiePath,

    // Size defaults
    double width = 70,
    double height = 70,
    this.size,

    // Glass defaults
    this.backgroundColor = Colors.white,
    this.blur = 15,
  })  : width = size ?? width,
        height = size ?? height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedBg = isDark
        ? backgroundColor.withOpacity(0.12)
        : const Color(0xFF0F172A).withOpacity(0.85);
    final resolvedBorder = isDark
        ? Colors.white.withOpacity(0.3)
        : Colors.white.withOpacity(0.25);
    final resolvedIconColor = isDark
        ? iconColor
        : (iconColor == Colors.black ? Colors.white : iconColor);

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(5),
        topLeft: Radius.circular(20),
        topRight: Radius.circular(5), 
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
        ),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(5),
              topLeft: Radius.circular(20),
              topRight: Radius.circular(5), 
            ),
            color: resolvedBg,
            border: Border.all(
              color: resolvedBorder,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.20 : 0.20),
                blurRadius: 18,
                spreadRadius: 2,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(5),
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(5), 
                ),
              ),
              onTap: onPressed,
              child: Center(
                child: type == FloatingButtonType.icon
                    ? Icon(
                        icon,
                        color: resolvedIconColor,
                        size: iconSize,
                      )
                    : lottiePath != null
                        ? Lottie.asset(
                            lottiePath!,
                            width: width * 0.82,
                            height: height * 0.82,
                            fit: BoxFit.contain,
                            repeat: true,
                            animate: true,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              icon ?? Icons.smart_toy_rounded,
                              color: resolvedIconColor,
                              size: iconSize,
                            ),
                          )
                        : Icon(
                            Icons.auto_awesome,
                            color: resolvedIconColor,
                            size: iconSize,
                          ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
