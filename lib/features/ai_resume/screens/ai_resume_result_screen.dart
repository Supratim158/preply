import 'package:flutter/material.dart';
import '../../../constants/links.dart';
import '../../../screens/resume/components/glass_card.dart';
import '../../../screens/resume/components/pdf_preview_card.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/animated_bg.dart';
import '../controllers/ai_resume_controller.dart';
import '../widgets/ai_resume_download_button.dart';
import '../widgets/ai_resume_score_comparison.dart';

class AiResumeResultScreen extends StatefulWidget {
  final AiResumeController controller;

  const AiResumeResultScreen({
    super.key,
    required this.controller,
  });

  @override
  State<AiResumeResultScreen> createState() => _AiResumeResultScreenState();
}

class _AiResumeResultScreenState extends State<AiResumeResultScreen> {
  AiResumeController get controller => widget.controller;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isNoImprovement = controller.hasNoImprovement ||
            controller.status == AiResumeStatus.noImprovement;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: AnimatedBackground(
            child: SafeArea(
              child: Column(
                children: [
                  _buildTopBar(context, isNoImprovement),
                  Expanded(
                    child: isNoImprovement
                        ? _buildNoImprovementView(context)
                        : _buildResultView(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, bool isNoImprovement) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded,
                size: 20, color: context.textPrimary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Text(
            isNoImprovement ? 'Analysis Complete' : 'Optimized Resume',
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded,
                size: 22, color: context.textPrimary),
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
          ),
        ],
      ),
    );
  }

  Widget _buildResultView(BuildContext context) {
    final comparison = controller.atsComparison;
    final resume = controller.optimizedResume;
    final pdfInfo = resume?.pdfInfo;

    String pdfUrl = '';
    if (pdfInfo != null) {
      final cloud = pdfInfo.cloudUrl;
      final dl = pdfInfo.downloadUrl;
      if (cloud != null && cloud.isNotEmpty) {
        pdfUrl = cloud;
      } else if (dl != null && dl.isNotEmpty) {
        if (dl.startsWith('http://') || dl.startsWith('https://')) {
          pdfUrl = dl;
        } else {
          pdfUrl = '$appBaseUrl${dl.startsWith('/') ? '' : '/'}$dl';
        }
      }
    }

    final pdfTitle = pdfInfo?.fileName.isNotEmpty == true
        ? pdfInfo!.fileName
        : '${controller.jobRole} AI Optimized Resume';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // 1. Updated resume seen in the screen like it is being seen in the ATS score details page
        if (pdfUrl.isNotEmpty) ...[
          PdfPreviewCard(
            url: pdfUrl,
            title: pdfTitle,
            hint: 'Tap to view',
          ),
          const SizedBox(height: 16),
        ],

        // 2. Score Comparison
        if (comparison != null) ...[
          AiResumeScoreComparison(comparison: comparison),
          const SizedBox(height: 20),
        ],

        // 3. Download and Share Action Buttons
        AiResumeActionButtons(controller: controller),
      ],
    );
  }

  Widget _buildNoImprovementView(BuildContext context) {
    final isDark = context.isDark;
    final origScore = controller.originalAtsScore;
    final bestScore = controller.atsComparison?.optimizedScore ?? origScore;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AtsColors.warn.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.info_outline_rounded,
                size: 48,
                color: AtsColors.warn,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Your Original Resume Score is Already Optimal',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              controller.noImprovementMessage ??
                  "Your original resume currently has a better ATS score ($origScore/100). We couldn't generate a version that improves it further without compromising key details.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),

            // Score details card
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Original Score',
                          style: TextStyle(
                            color: context.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$origScore/100',
                          style: TextStyle(
                            color: context.goldColor,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 40,
                    width: 1,
                    color: isDark
                        ? Colors.white.withOpacity(0.1)
                        : Colors.black.withOpacity(0.08),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Best Attempted',
                          style: TextStyle(
                            color: context.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$bestScore/100',
                          style: TextStyle(
                            color: context.textMuted,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                label: const Text(
                  'Back to ATS Analysis',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.goldColor,
                  foregroundColor:
                      isDark ? Colors.black : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
