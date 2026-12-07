import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import '../../../theme/app_colors.dart';
import 'glass_card.dart';
import 'pdf_viewer_page.dart';

/// Glass container with a first-page preview of the resume. Tap to open it full view.
class PdfPreviewCard extends StatelessWidget {
  const PdfPreviewCard({
    super.key,
    required this.url,
    required this.title,
    required this.hint,
    this.height = 260,
  });

  final String url;
  final String title;
  final String hint;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PdfViewerPage(url: url, title: title),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
            child: Row(
              children: [
                Icon(Icons.description_outlined,
                    size: 20, color: context.goldColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  hint,
                  style: TextStyle(
                    color: context.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.open_in_full_rounded,
                    size: 15, color: context.textMuted),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: height,
              width: double.infinity,
              color: context.isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
              // IgnorePointer so the card's tap opens the full viewer.
              child: IgnorePointer(
                child: PdfDocumentViewBuilder.uri(
                  Uri.parse(url),
                  builder: (context, document) => PdfPageView(
                    document: document,
                    pageNumber: 1,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}