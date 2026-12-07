// File: lib/widgets/app_text_field.dart
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Glassmorphic text field used across auth screens. The caller owns the
/// [controller] (and is responsible for disposing it).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.isPassword = false,
    this.onFieldSubmitted,
    this.textAlign = TextAlign.start,
    this.maxLength,
    this.letterSpacing,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool isPassword;
  final ValueChanged<String>? onFieldSubmitted;
  final TextAlign textAlign;
  final int? maxLength;
  final double? letterSpacing;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focusNode = FocusNode();
  late bool _obscure = widget.isPassword;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = context.isDark;

    final primaryAccent = isDark ? AppColors.gold : cs.primary;
    final borderDefaultColor = isDark
        ? Colors.white.withOpacity(0.10)
        : Colors.black.withOpacity(0.08);

    OutlineInputBorder border(Color color, [double width = 1.0]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: primaryAccent.withOpacity(0.15),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: _obscure,
            textAlign: widget.textAlign,
            maxLength: widget.maxLength,
            keyboardType: widget.isPassword
                ? TextInputType.visiblePassword
                : widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            validator: widget.validator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onFieldSubmitted: widget.onFieldSubmitted,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: widget.letterSpacing,
            ),
            decoration: InputDecoration(
              counterText: '',
              labelText: widget.label,
              hintText: widget.hint,
              hintStyle: TextStyle(
                color: context.textMuted,
                fontSize: 14.5,
                letterSpacing: 0,
              ),
              labelStyle: TextStyle(
                color: _focused ? primaryAccent : context.textSecondary,
                fontSize: 14.5,
              ),
              floatingLabelStyle: TextStyle(
                color: primaryAccent,
                fontWeight: FontWeight.w600,
              ),
              filled: true,
              fillColor: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.white.withOpacity(0.50),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              prefixIcon: Icon(
                widget.icon,
                color: _focused ? primaryAccent : context.textMuted,
                size: 22,
              ),
              suffixIcon: widget.isPassword
                  ? IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        color: context.textMuted,
                        size: 22,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    )
                  : null,
              enabledBorder: border(borderDefaultColor),
              focusedBorder: border(primaryAccent, 1.8),
              errorBorder: border(AppColors.error.withOpacity(0.7)),
              focusedErrorBorder: border(AppColors.error, 1.8),
            ),
          ),
        ),
      ),
    );
  }
}
