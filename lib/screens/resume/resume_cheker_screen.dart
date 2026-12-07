import 'package:flutter/material.dart';
import 'package:preply/features/ai_resume/screens/ai_resume_history_screen.dart';
import 'package:preply/screens/resume/components/ats_result_page.dart';
import 'package:preply/screens/resume/components/ats_setup.dart';
import 'package:preply/screens/resume/components/glass_card.dart';
import 'package:preply/screens/resume/components/recent_resume_score.dart';
import 'package:preply/services/ats_service.dart';
import 'package:preply/theme/app_colors.dart';
import 'components/rate_resume_card.dart';

class ResumeChekerScreen extends StatefulWidget {
  const ResumeChekerScreen({super.key});

  @override
  State<ResumeChekerScreen> createState() => _ResumeChekerScreenState();
}

class _ResumeChekerScreenState extends State<ResumeChekerScreen> {
  int? _recentScore;
  String? _targetRole;
  String? _latestId;
  String _updatedTimeText = 'No analysis yet';
  Map<String, dynamic>? _latestData;

  @override
  void initState() {
    super.initState();
    _loadLatestScore();
  }

  Future<void> _loadLatestScore() async {
    try {
      final data = await AtsService.getLatestScore();
      if (!mounted) return;
      if (data.isNotEmpty) {
        final scoreVal = data['atsScore'] ?? data['score'];
        final createdAtStr = data['createdAt']?.toString();
        String timeText = 'Recently';
        if (createdAtStr != null) {
          final dt = DateTime.tryParse(createdAtStr);
          if (dt != null) {
            final diff = DateTime.now().difference(dt.toLocal());
            if (diff.inMinutes < 1) {
              timeText = 'Updated just now';
            } else if (diff.inMinutes < 60) {
              timeText = 'Updated ${diff.inMinutes}m ago';
            } else if (diff.inHours < 24) {
              timeText = 'Updated ${diff.inHours}h ago';
            } else {
              timeText = 'Updated ${diff.inDays}d ago';
            }
          }
        }

        final resolvedId = (data['_id'] ?? data['resumeId'])?.toString();
        final resolvedRole = data['targetRole']?.toString();

        setState(() {
          _recentScore = scoreVal != null ? (scoreVal as num).toInt() : null;
          _targetRole = resolvedRole;
          _latestId = resolvedId;
          _updatedTimeText = timeText;
          _latestData = data;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: context.goldColor,
      backgroundColor: context.refreshBg,
      onRefresh: _loadLatestScore,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 10.0,
                left: 17.0,
                right: 17.0,
                bottom: 100.0,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 15),
                  RateResumeCard(
                    onAfterSheet: _loadLatestScore,
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Score',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        _updatedTimeText,
                        style: TextStyle(
                          fontSize: 14,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  RecentResumeScore(
                    score: _recentScore ?? 0,
                    targetRole: _targetRole,
                    onPressed: () {
                      if (_latestId != null && _latestId!.isNotEmpty) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => AtsResultPage(
                              analysisId: _latestId,
                              initialData: _latestData,
                            ),
                          ),
                        );
                      } else {
                        showAtsResumeSheet(context: context)
                            .then((_) => _loadLatestScore());
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildAiHistoryButton(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiHistoryButton(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AiResumeHistoryScreen(),
          ),
        );
      },
      child: Row(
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
                  color: context.goldColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Optimized Resumes',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'View history of AI enhanced resumes & scores',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: context.textMuted,
          ),
        ],
      ),
    );
  }
}
