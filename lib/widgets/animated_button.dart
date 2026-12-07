
import 'dart:ui';
import 'package:flutter/material.dart';

/// Premium glassmorphic yellow button with interactive tap animation.
class AnimatedButton extends StatefulWidget {
  const AnimatedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.iconAtEnd = false,
    this.isLoading = false,
    this.height = 56,
    this.color = const Color(0xFFFFC107),
  });

  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool iconAtEnd;
  final bool isLoading;
  final double height;
  final Color color;

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {

  late final AnimationController _tapController;
  late final Animation<double> _scaleAnimation;

  bool _pressed = false;

  static const Color _textColor = Color(0xFFFFB300);

  static const BorderRadius _borderRadius = BorderRadius.only(
    topLeft: Radius.circular(20),
    topRight: Radius.circular(12),
    bottomLeft: Radius.circular(12),
    bottomRight: Radius.circular(24),
  );

  @override
  void initState() {
    super.initState();

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      reverseDuration: const Duration(milliseconds: 220),
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.96,
    ).animate(
      CurvedAnimation(
        parent: _tapController,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed == null || widget.isLoading) return;

    setState(() => _pressed = true);
    _tapController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _releaseButton();
  }

  void _onTapCancel() {
    _releaseButton();
  }

  void _releaseButton() {
    if (!_pressed) return;

    setState(() => _pressed = false);
    _tapController.reverse();
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark ? const Color(0xFFFFB300) : const Color(0xFF92400E);
    final bgColor = isDark
        ? widget.color.withOpacity(_pressed ? 0.16 : 0.09)
        : const Color(0xFFFEF3C7).withOpacity(_pressed ? 0.85 : 0.65);
    final borderColor = isDark
        ? widget.color.withOpacity(_pressed ? 0.45 : 0.25)
        : const Color(0xFFF59E0B).withOpacity(_pressed ? 0.70 : 0.40);
    final shadows = isDark
        ? const <BoxShadow>[]
        : [
            BoxShadow(
              color: const Color(0xFFD97706).withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? _onTapDown : null,
      onTapUp: enabled ? _onTapUp : null,
      onTapCancel: enabled ? _onTapCancel : null,
      onTap: enabled ? widget.onPressed : null,
      child: AnimatedBuilder(
        animation: _tapController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.55,
          duration: const Duration(milliseconds: 180),
          child: ClipRRect(
            borderRadius: _borderRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 15,
                sigmaY: 15,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: widget.height,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: _borderRadius,
                  border: Border.all(
                    color: borderColor,
                    width: 1,
                  ),
                  boxShadow: shadows,
                ),
                child: Stack(
                  children: [
                    // Soft glass gradient
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [
                                    widget.color.withOpacity(0.08),
                                    Colors.transparent,
                                    widget.color.withOpacity(0.03),
                                  ]
                                : [
                                    const Color(0xFFFDE68A).withOpacity(0.35),
                                    Colors.transparent,
                                    const Color(0xFFFDE68A).withOpacity(0.15),
                                  ],
                          ),
                        ),
                      ),
                    ),

                    Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: widget.isLoading
                            ? SizedBox(
                                key: const ValueKey('loading'),
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: textColor,
                                ),
                              )
                            : Row(
                                key: const ValueKey('label'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (widget.icon != null &&
                                      !widget.iconAtEnd) ...[
                                    Icon(
                                      widget.icon,
                                      color: textColor,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                  ],

                                  Flexible(
                                    child: Text(
                                      widget.text,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),

                                  if (widget.icon != null &&
                                      widget.iconAtEnd) ...[
                                    const SizedBox(width: 8),
                                    Icon(
                                      widget.icon,
                                      color: textColor,
                                      size: 20,
                                    ),
                                  ],
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
