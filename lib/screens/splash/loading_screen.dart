import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:lottie/lottie.dart';

import '../../theme/app_colors.dart';
import '../../widgets/animated_bg.dart';
import '../../widgets/animated_page_transition.dart';
import '../entry_screen.dart';
import '../onboarding/onboarding_page_1.dart';

class LoadingScreen extends StatefulWidget {
  final String? token;

  const LoadingScreen({
    super.key,
    this.token,
  });

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;
  late final Animation<double> _progressAnimation;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // 5-second progress animation as requested
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOutCubic,
    );

    _progressController.addListener(() {
      setState(() {});
    });

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToNext();
      }
    });

    _progressController.forward();
  }

  void _navigateToNext() {
    if (_navigated || !mounted) return;
    _navigated = true;

    final token = widget.token;
    final bool isLoggedIn =
        token != null && token.isNotEmpty && !JwtDecoder.isExpired(token);

    final Widget nextScreen =
        isLoggedIn ? EntryScreen(token: token) : const OnboardingPage1();

    Navigator.pushReplacement(
      context,
      AppTransitions.route(
        nextScreen,
        type: PageTransitionType.fadeScale,
      ),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final progress = _progressAnimation.value;
    final percent = (progress * 100).clamp(0, 100).toInt();

    final primaryAccent =
        isDark ? AppColors.gold : Theme.of(context).colorScheme.primary;

    final progressGradient = isDark
        ? const LinearGradient(
            colors: [
              Color(0xFFFFB300),
              Color(0xFFFFD54F),
              Color(0xFFFFF1C2),
            ],
          )
        : const LinearGradient(
            colors: [
              Color(0xFF4F46E5),
              Color(0xFF818CF8),
              Color(0xFF38BDF8),
            ],
          );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Brand logo with no background container
                    Image.asset(
                      'assets/images/logo.png',
                      width: 90,
                      height: 90,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.auto_awesome_rounded,
                        size: 72,
                        color: primaryAccent,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Brand title
                    Text(
                      'P R Ξ P L Y',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Tagline
                    Text(
                      'Elevate Your Career',
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.2,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Lottie Star Animation
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: Lottie.asset(
                        'assets/animations/star.json',
                        fit: BoxFit.contain,
                        repeat: true,
                        animate: true,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.star_rounded,
                          size: 60,
                          color: primaryAccent,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Frosted Glass Progress Bar Container
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          width: 220,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.black.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withOpacity(0.12)
                                  : Colors.black.withOpacity(0.08),
                              width: 1,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progress.clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: progressGradient,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryAccent.withOpacity(0.6),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Percentage Indicator
                    Text(
                      '$percent%',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.goldSoft
                            : const Color(0xFF6366F1),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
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
