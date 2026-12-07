import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import '../../../screens/resume/components/glass_card.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/animated_bg.dart';
import '../services/ai_resume_service.dart';

class AiResumePdfViewerScreen extends StatefulWidget {
  final String sessionId;
  final String? pdfUrl;
  final String title;

  const AiResumePdfViewerScreen({
    super.key,
    required this.sessionId,
    this.pdfUrl,
    required this.title,
  });

  @override
  State<AiResumePdfViewerScreen> createState() =>
      _AiResumePdfViewerScreenState();
}

class _AiResumePdfViewerScreenState extends State<AiResumePdfViewerScreen> {
  Map<String, String>? _headers;
  String? _resolvedUrl;
  String? _localFilePath;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _preparePdf();
  }

  Future<void> _preparePdf() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final headers = await AiResumeService.getPdfViewerHeaders();
      final resolved =
          AiResumeService.resolvePdfUrl(widget.sessionId, widget.pdfUrl);

      // Download temporary copy if needed or use URI with headers
      // If Android/iOS handles URI headers well, pdfrx supports headers.
      // Pre-downloading guarantees 100% reliable offline viewing & headers support:
      final localPath = await AiResumeService.downloadResumePdf(
        sessionId: widget.sessionId,
        explicitUrl: resolved,
        targetFileName: 'preview_${widget.sessionId}.pdf',
      );

      if (mounted) {
        setState(() {
          _headers = headers;
          _resolvedUrl = resolved;
          _localFilePath = localPath;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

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
          widget.title,
          style: const TextStyle(
            color: AtsColors.cream,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Reload',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _preparePdf,
          ),
        ],
      ),
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: GlassCard(
              padding: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _buildContent(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: context.goldColor),
            const SizedBox(height: 16),
            Text(
              'Loading Optimized Resume...',
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AtsColors.warn,
                size: 44,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _preparePdf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.goldColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_localFilePath != null && File(_localFilePath!).existsSync()) {
      return PdfViewer.file(
        _localFilePath!,
        params: const PdfViewerParams(
          enableTextSelection: true,
          panAxis: PanAxis.free,
        ),
      );
    }

    if (_resolvedUrl != null) {
      return PdfViewer.uri(
        Uri.parse(_resolvedUrl!),
        headers: _headers,
        params: const PdfViewerParams(
          enableTextSelection: true,
          panAxis: PanAxis.free,
        ),
      );
    }

    return const Center(child: Text('PDF unavailable'));
  }
}
