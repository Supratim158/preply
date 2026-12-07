import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/history/interview_history_item.dart';
import 'package:preply/screens/Interview/history/interview_history_page.dart';
import 'package:preply/screens/Interview/result/interview_details_page.dart';
import 'package:preply/screens/Interview/result/interview_result.dart';
import 'package:preply/services/interview_service.dart';
import 'package:preply/theme/app_colors.dart';

import 'components/interview_intro_card.dart';
import 'components/recent_interview_card.dart';

class InterviewScreen extends StatefulWidget {
  const InterviewScreen({super.key});

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  List<InterviewHistoryItem> _historyItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final rawList = await InterviewService.getInterviewHistory();
      if (!mounted) return;
      final items =
          rawList.map((e) => InterviewHistoryItem.fromJson(e)).toList();
      setState(() {
        _historyItems = items;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openDetails(InterviewHistoryItem item) async {
    if (!item.isCompleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This interview was ended before completion and has no evaluation report.',
          ),
          backgroundColor: AppColors.dialogBackground,
        ),
      );
      return;
    }
    try {
      final InterviewResult result;
      if (item.result != null) {
        result = item.result!;
      } else {
        final res = await InterviewService.getInterviewResult(item.id);
        result = InterviewResult.fromJson(res);
      }

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => InterviewDetailsPage(
            result: result,
            jobRole: item.jobRole,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not load details: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: AppColors.dialogBackground,
        ),
      );
    }
  }

  void _openAllHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InterviewHistoryPage(
          items: _historyItems,
          loadDetails: (item) async {
            final res = await InterviewService.getInterviewResult(item.id);
            return InterviewResult.fromJson(res);
          },
          onRefresh: _loadHistory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recent = _historyItems.isNotEmpty ? _historyItems.first : null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        color: AppColors.containerYellow,
        backgroundColor: context.refreshBg,
        onRefresh: _loadHistory,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                  left: 17,
                  right: 17,
                  bottom: 100,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InterviewIntroCard(
                      onAfterSheet: _loadHistory,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Recent Activity',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_historyItems.length > 1)
                          TextButton(
                            onPressed: _openAllHistory,
                            child: const Text(
                              'View all',
                              style: TextStyle(
                                color: Color(0xFF3B82F6),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_isLoading && _historyItems.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28.0),
                          child: CircularProgressIndicator(
                            color: AppColors.gold.withOpacity(0.8),
                          ),
                        ),
                      )
                    else if (recent != null)
                      RecentInterviewCard(
                        score: recent.isCompleted ? '${recent.score}/100' : '--',
                        role: recent.jobRole,
                        interviewDate: recent.dateLabel,
                        duration: '~15 mins',
                        isCompleted: recent.isCompleted,
                        performance: recent.isCompleted
                            ? (recent.result?.summary.isNotEmpty == true
                                ? recent.result!.summary
                                : 'Completed mock interview evaluation for ${recent.jobRole}.')
                            : 'Interview was ended before completion.',
                        onSeeDetails: () => _openDetails(recent),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 26),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: context.cardBg,
                          border: Border.all(
                            color: context.cardBorder,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.history_toggle_off_rounded,
                              color: context.textMuted,
                              size: 38,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No interviews completed yet',
                              style: TextStyle(
                                color: context.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Start your first mock interview above to see your scores and feedback.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: context.textSecondary,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
