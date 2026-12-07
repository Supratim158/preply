// File: lib/widgets/preply_logo.dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PreplyLogo extends StatelessWidget {
  const PreplyLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(
            Icons.auto_awesome_rounded,
            size: size * 0.8,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'P R Ξ P L Y',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: size * 0.58,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: context.textPrimary,
              ),
        ),
      ],
    );
  }
}
