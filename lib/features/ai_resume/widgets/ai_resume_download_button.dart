import 'package:flutter/material.dart';
import '../../../screens/resume/components/glass_card.dart';
import '../../../theme/app_colors.dart';
import '../controllers/ai_resume_controller.dart';

class AiResumeActionButtons extends StatelessWidget {
  final AiResumeController controller;

  const AiResumeActionButtons({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isDownloading =
        controller.downloadStatus == DownloadStatus.downloading;
    final isDownloaded = controller.downloadStatus == DownloadStatus.completed;

    return Column(
      children: [
        // Download status or progress message
        if (isDownloading) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: context.goldColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(context.goldColor),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Downloading PDF... ${(controller.downloadProgress * 100).round()}%',
                    style: TextStyle(
                      color: context.goldColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        if (controller.downloadErrorMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AtsColors.warn.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                    size: 16, color: AtsColors.warn),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    controller.downloadErrorMessage!,
                    style: const TextStyle(
                      color: AtsColors.warn,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        if (isDownloaded) ...[
          GestureDetector(
            onTap: controller.sharePdf,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF22C55E).withOpacity(0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      size: 16, color: Color(0xFF22C55E)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'PDF saved! Tap to view or save to Files/Drive.',
                      style: TextStyle(
                        color: Color(0xFF22C55E),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(Icons.open_in_new_rounded,
                      size: 14, color: Color(0xFF22C55E)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Download and Share Row
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isDownloading ? null : controller.downloadPdf,
                  icon: Icon(
                    isDownloaded
                        ? Icons.check_circle_outline_rounded
                        : Icons.download_rounded,
                    size: 20,
                    color: isDownloaded
                        ? const Color(0xFF22C55E)
                        : (isDark ? Colors.black : Colors.white),
                  ),
                  label: Text(
                    isDownloaded ? 'Downloaded' : 'Download PDF',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDownloaded
                          ? const Color(0xFF22C55E)
                          : (isDark ? Colors.black : Colors.white),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.goldColor,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: controller.sharePdf,
                  icon: Icon(Icons.share_rounded,
                      size: 19, color: context.goldColor),
                  label: Text(
                    'Share Resume',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: context.goldColor.withOpacity(0.6),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
