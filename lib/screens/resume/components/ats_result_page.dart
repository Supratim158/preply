import 'package:flutter/material.dart';
import 'package:preply/features/ai_resume/screens/ai_resume_builder_screen.dart';
import 'package:preply/screens/resume/components/ats_score_ring.dart';
import 'package:preply/screens/resume/components/glass_card.dart';
import 'package:preply/screens/resume/components/insight_card.dart';
import 'package:preply/screens/resume/components/metric_tile.dart';
import 'package:preply/screens/resume/components/pdf_preview_card.dart';
import 'package:preply/services/ats_service.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_bg.dart';

class AtsResultPage extends StatefulWidget {
  final String? analysisId;
  final Map<String, dynamic>? initialData;

  const AtsResultPage({
    super.key,
    this.analysisId,
    this.initialData,
  });

  @override
  State<AtsResultPage> createState() => _AtsResultPageState();
}

class _AtsResultPageState extends State<AtsResultPage> {
  static const String _appName = 'Preply';
  static const String _scoreLabel = 'ATS Score';

  Map<String, dynamic>? _data;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _data = widget.initialData;
      _isLoading = false;
    } else if (widget.analysisId != null && widget.analysisId!.isNotEmpty) {
      _fetchResult(widget.analysisId!);
    } else {
      _fetchLatestResult();
    }
  }

  Future<void> _fetchResult(String id) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await AtsService.getATSResult(id);
      if (mounted) {
        setState(() {
          _data = res;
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

  Future<void> _fetchLatestResult() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await AtsService.getLatestScore();
      if (mounted) {
        if (res.isNotEmpty) {
          setState(() {
            _data = res;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = 'No ATS analysis report found. Please analyze a resume first.';
            _isLoading = false;
          });
        }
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
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _appName,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
          IconButton(
            tooltip: 'Close',
            icon: Icon(Icons.close_rounded, color: context.textPrimary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: context.goldColor),
            const SizedBox(height: 18),
            Text(
              'Loading ATS Report...',
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null && _data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AtsColors.warn, size: 48),
              const SizedBox(height: 14),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.textPrimary, fontSize: 14),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (widget.analysisId != null &&
                      widget.analysisId!.isNotEmpty) {
                    _fetchResult(widget.analysisId!);
                  } else {
                    _fetchLatestResult();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.goldColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final data = _data ?? {};
    final resumeUrl = data['resumeUrl']?.toString() ?? '';
    final pdfTitle = data['originalName']?.toString() ?? 'Your resume';
    final atsScore = (data['atsScore'] as num?)?.toInt() ?? 0;

    final scoreBreakdown =
        (data['scoreBreakdown'] as Map?)?.cast<String, dynamic>() ?? {};
    final jobMatchMap =
        (data['jobMatch'] as Map?)?.cast<String, dynamic>() ?? {};

    final jobMatch = (jobMatchMap['percentage'] as num?)?.toInt() ??
        (scoreBreakdown['jobMatchScore'] as num?)?.toInt() ??
        (scoreBreakdown['technicalSkillsMatching'] as num?)?.toInt() ??
        0;

    final contentScore = (scoreBreakdown['contentScore'] as num?)?.toInt();
    final matchedList =
        (data['matchedKeywords'] as List?)?.map((e) => e.toString()).toList() ??
            [];
    final missingList =
        (data['missingKeywords'] as List?)?.map((e) => e.toString()).toList() ??
            [];
    final totalKw = matchedList.length + missingList.length;
    final keywords = (scoreBreakdown['keywordMatching'] as num?)?.toInt() ??
        (contentScore ??
            (totalKw > 0 ? ((matchedList.length / totalKw) * 100).round() : 0));

    final sectionsList =
        (data['sectionsDetected'] as List?)?.map((e) => e.toString()).toList() ??
            [];
    final sections = (scoreBreakdown['resumeStructure'] as num?)?.toInt() ??
        (sectionsList.isNotEmpty
            ? (sectionsList.length * 15).clamp(0, 100)
            : ((scoreBreakdown['formattingScore'] as num?)?.toInt() ?? 80));

    final format = (scoreBreakdown['formattingScore'] as num?)?.toInt() ??
        (scoreBreakdown['resumeStructure'] as num?)?.toInt() ??
        75;

    String summary = jobMatchMap['summary']?.toString() ?? '';
    if (summary.trim().isEmpty) {
      final role = data['targetRole']?.toString() ?? 'the selected role';
      summary =
          'Resume analyzed for $role. ATS score is $atsScore/100 based on keyword match, formatting, and role alignment.';
    }

    final strengths =
        (data['strengths'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final weaknesses =
        (data['weaknesses'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final missingSkills =
        (data['missingSkills'] as List?)?.map((e) => e.toString()).toList() ??
            [];
    final suggestions =
        (data['suggestions'] as List?)?.map((e) => e.toString()).toList() ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (resumeUrl.isNotEmpty) ...[
          PdfPreviewCard(
            url: resumeUrl,
            title: pdfTitle,
            hint: 'Tap to open',
          ),
          const SizedBox(height: 16),
        ],
        _ScoreSection(
          atsScore: atsScore,
          scoreLabel: _scoreLabel,
          jobMatch: jobMatch,
          keywords: keywords,
          sections: sections,
          format: format,
        ),
        if (summary.isNotEmpty) ...[
          const SizedBox(height: 16),
          InsightCard(
            title: 'Resume summary',
            icon: Icons.article_outlined,
            paragraph: summary,
          ),
        ],
        if (strengths.isNotEmpty) ...[
          const SizedBox(height: 16),
          InsightCard(
            title: 'Strengths',
            icon: Icons.trending_up_rounded,
            items: strengths,
            itemIcon: Icons.check_circle_outline_rounded,
            itemIconColor: context.goldColor,
          ),
        ],
        if (weaknesses.isNotEmpty) ...[
          const SizedBox(height: 16),
          InsightCard(
            title: 'Weaknesses',
            icon: Icons.report_gmailerrorred_rounded,
            items: weaknesses,
            itemIcon: Icons.error_outline_rounded,
            itemIconColor: AtsColors.warn,
          ),
        ],
        if (missingSkills.isNotEmpty) ...[
          const SizedBox(height: 16),
          InsightCard(
            title: 'Missing skills & keywords',
            icon: Icons.playlist_remove_rounded,
            items: missingSkills,
            itemIcon: Icons.remove_circle_outline_rounded,
            itemIconColor: AtsColors.warn,
          ),
        ],
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          InsightCard(
            title: 'AI suggestions',
            icon: Icons.auto_awesome_rounded,
            items: suggestions,
            numbered: true,
          ),
        ],
        const SizedBox(height: 20),
        _buildGenerateAiResumeButton(context, data, atsScore),
      ],
    );
  }

  String _resolveSessionId(Map<String, dynamic> data) {
    String id = (data['_id'] ??
            data['resumeId'] ??
            data['id'] ??
            data['analysisId'] ??
            data['sessionId'] ??
            data['session_id'] ??
            (data['data'] is Map
                ? (data['data']['_id'] ??
                    data['data']['resumeId'] ??
                    data['data']['id'] ??
                    data['data']['analysisId'] ??
                    data['data']['sessionId'])
                : null) ??
            widget.analysisId ??
            '')
        .toString()
        .trim();

    if (id.isEmpty || id == 'null') {
      final role = (data['targetRole'] ?? data['jobRole'] ?? 'candidate')
          .toString()
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      id = 'resume_${role}_${DateTime.now().millisecondsSinceEpoch}';
    }
    return id;
  }

  String _resolveJobRole(Map<String, dynamic> data) {
    final role = (data['targetRole'] ??
            data['jobRole'] ??
            (data['data'] is Map
                ? (data['data']['targetRole'] ?? data['data']['jobRole'])
                : null) ??
            'Target Role')
        .toString()
        .trim();
    return role.isNotEmpty ? role : 'Target Role';
  }

  void _navigateToInterview(BuildContext context, Map<String, dynamic> data, int atsScore) {
    final sessionId = _resolveSessionId(data);
    final jobRole = _resolveJobRole(data);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AiResumeBuilderScreen(
          sessionId: sessionId,
          jobRole: jobRole,
          originalScore: atsScore,
        ),
      ),
    );
  }

  Widget _buildGenerateAiResumeButton(
      BuildContext context, Map<String, dynamic> data, int atsScore) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      onTap: () => _navigateToInterview(context, data, atsScore),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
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
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: context.goldColor.withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Generate AI Optimized Resume',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Improve your resume for your target job with personalized AI recommendations.',
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: context.goldColor,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => _navigateToInterview(context, data, atsScore),
              icon: const Icon(Icons.bolt_rounded, size: 20),
              label: const Text(
                'Start Building Optimized Resume',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.goldColor,
                foregroundColor:
                    context.isDark ? Colors.black : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Four metric tiles (2x2) on the left, circular ATS score on the right.
class _ScoreSection extends StatelessWidget {
  final int atsScore;
  final String scoreLabel;
  final int jobMatch;
  final int keywords;
  final int sections;
  final int format;

  const _ScoreSection({
    required this.atsScore,
    required this.scoreLabel,
    required this.jobMatch,
    required this.keywords,
    required this.sections,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Row(
        children: [
          Expanded(
            flex: 11,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: MetricTile(
                          icon: Icons.work_outline_rounded,
                          label: 'Job match',
                          percent: jobMatch,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MetricTile(
                          icon: Icons.key_rounded,
                          label: 'Keywords',
                          percent: keywords,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: MetricTile(
                          icon: Icons.view_agenda_outlined,
                          label: 'Sections',
                          percent: sections,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MetricTile(
                          icon: Icons.format_align_left_rounded,
                          label: 'Format',
                          percent: format,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 9,
            child: GlassCard(
              padding: const EdgeInsets.all(8),
              child: Center(
                child: FittedBox(
                  child: AtsScoreRing(
                    score: atsScore,
                    label: scoreLabel,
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
