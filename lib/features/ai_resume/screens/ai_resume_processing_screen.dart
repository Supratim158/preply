import 'dart:async';
import 'package:flutter/material.dart';
import '../../../screens/resume/components/glass_card.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/animated_bg.dart';
import '../controllers/ai_resume_controller.dart';
import 'ai_resume_result_screen.dart';

class AiResumeProcessingScreen extends StatefulWidget {
  final AiResumeController controller;

  const AiResumeProcessingScreen({
    super.key,
    required this.controller,
  });

  @override
  State<AiResumeProcessingScreen> createState() =>
      _AiResumeProcessingScreenState();
}

class _AiResumeProcessingScreenState extends State<AiResumeProcessingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _stageTimer;
  int _activeStageIndex = 0;
  bool _navigatedToResult = false;

  static const List<String> _stages = [
    'Analyzing your responses',
    'Updating resume content',
    'Generating your professional resume',
    'Checking ATS compatibility',
    'Comparing original and optimized scores',
    'Preparing your downloadable PDF',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    widget.controller.addListener(_onControllerChanged);

    // Progress through visual stages while backend executes
    _stageTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      if (_activeStageIndex < _stages.length - 1) {
        setState(() => _activeStageIndex++);
      }
    });

    // Start generation API call
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.generateOptimizedResume();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _stageTimer?.cancel();
    widget.controller.removeListener(_onControllerChanged);
    if (!_navigatedToResult) {
      widget.controller.dispose();
    }
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;

    final status = widget.controller.status;
    if (status == AiResumeStatus.generationSuccess ||
        status == AiResumeStatus.noImprovement) {
      if (_navigatedToResult) return;
      _navigatedToResult = true;
      _stageTimer?.cancel();
      // Smoothly navigate to result screen
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => AiResumeResultScreen(
              controller: widget.controller,
            ),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isError = widget.controller.status == AiResumeStatus.error;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                // Top header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios_new_rounded,
                          size: 20, color: context.textPrimary),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Text(
                      'AI Resume Optimizer',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 48), // balance back button
                  ],
                ),
                const SizedBox(height: 24),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Animated Center Icon
                          _buildCenterIndicator(context, isError),
                          const SizedBox(height: 28),

                          // Heading
                          Text(
                            isError
                                ? 'Generation Paused'
                                : 'Creating Your Optimized Resume',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isError
                                ? (widget.controller.errorMessage ??
                                    'An error occurred during resume optimization.')
                                : 'Applying industry keywords & ATS best practices for ${widget.controller.jobRole}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isError
                                  ? AtsColors.warn
                                  : context.textMuted,
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Stages List
                          if (!isError)
                            GlassCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 16),
                              child: Column(
                                children: List.generate(_stages.length, (i) {
                                  return _buildStageTile(i);
                                }),
                              ),
                            ),

                          // Error Retry Button
                          if (isError) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: 200,
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed:
                                    widget.controller.generateOptimizedResume,
                                icon: const Icon(Icons.refresh_rounded,
                                    size: 20),
                                label: const Text(
                                  'Retry Generation',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: context.goldColor,
                                  foregroundColor: isDark
                                      ? Colors.black
                                      : Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterIndicator(BuildContext context, bool isError) {
    if (isError) {
      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: AtsColors.warn.withOpacity(0.12),
          shape: BoxShape.circle,
          border: Border.all(color: AtsColors.warn.withOpacity(0.35)),
        ),
        child: const Icon(
          Icons.error_outline_rounded,
          size: 42,
          color: AtsColors.warn,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        final scale = 1.0 + (_pulseController.value * 0.08);
        final opacity = 0.25 + (_pulseController.value * 0.35);

        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 90 * scale,
              height: 90 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.goldColor.withOpacity(opacity * 0.4),
              ),
            ),
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    context.goldColor,
                    context.isDark
                        ? const Color(0xFFD97706)
                        : const Color(0xFFB45309),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.goldColor.withOpacity(0.4),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 36,
                color: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStageTile(int index) {
    final isDone = index < _activeStageIndex;
    final isCurrent = index == _activeStageIndex;
    final title = _stages[index];

    Widget statusWidget;

    if (isDone) {
      statusWidget = const Icon(
        Icons.check_circle_rounded,
        size: 18,
        color: Color(0xFF22C55E),
      );
    } else if (isCurrent) {
      statusWidget = SizedBox(
        width: 15,
        height: 15,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(context.goldColor),
        ),
      );
    } else {
      statusWidget = Icon(
        Icons.radio_button_unchecked_rounded,
        size: 16,
        color: context.textMuted.withOpacity(0.4),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          statusWidget,
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isDone || isCurrent
                    ? context.textPrimary
                    : context.textMuted,
                fontSize: 13.5,
                fontWeight:
                    isCurrent ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
