import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:preply/widgets/animated_bg.dart';
import 'glass_card.dart';

/// Full view of the resume PDF, inside a single glass container.
class PdfViewerPage extends StatelessWidget {
  const PdfViewerPage({super.key, required this.url, required this.title});

  final String url;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AtsColors.cream),
        title: Text(
          title,
          style: const TextStyle(
            color: AtsColors.cream,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: GlassCard(
              padding: const EdgeInsets.all(10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: PdfViewer.uri(Uri.parse(url)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}