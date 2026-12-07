import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/screens/Interview/history/history_card.dart';
import 'package:preply/screens/Interview/history/interview_history_item.dart';
import 'package:preply/screens/Interview/result/interview_details_page.dart';
import 'package:preply/screens/Interview/result/interview_result.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_bg.dart';

class InterviewHistoryPage extends StatefulWidget {
  const InterviewHistoryPage({
    super.key,
    required this.items,
    this.loadDetails,
    this.onRefresh,
  });

  /// Past interviews, newest first.
  final List<InterviewHistoryItem> items;

  /// Fetch the full analysis for one interview from your backend.
  /// If null, the item's own `result` is used (or sample data as a fallback).
  final Future<InterviewResult> Function(InterviewHistoryItem item)?
      loadDetails;

  /// Optional pull-to-refresh handler.
  final Future<void> Function()? onRefresh;

  @override
  State<InterviewHistoryPage> createState() => _InterviewHistoryPageState();
}

class _InterviewHistoryPageState extends State<InterviewHistoryPage> {
  String? _loadingId;

  Future<void> _openDetails(InterviewHistoryItem item) async {
    if (!item.isCompleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.dialogBackground,
          content: Text(
            'This interview was ended before completion and has no evaluation report.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (_loadingId != null) return;

    setState(() => _loadingId = item.id);

    try {
      final InterviewResult result;
      if (item.result != null) {
        result = item.result!;
      } else if (widget.loadDetails != null) {
        result = await widget.loadDetails!(item);
      } else {
        result = InterviewResult.sample();
      }

      if (!mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => InterviewDetailsPage(
            result: result,
            jobRole: item.jobRole,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.dialogBackground,
          content: const Text(
            'Could not load the details. Please try again.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _loadingId = null);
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
              _buildTopBar(),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final count = widget.items.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: GlassContainer(
              radius: 14,
              padding: const EdgeInsets.all(10),
              child: Icon(
                Icons.arrow_back_rounded,
                color: context.goldColor,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Interview History',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  count == 1 ? '1 interview' : '$count interviews',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (widget.items.isEmpty) return _buildEmptyState();

    final list = ListView.separated(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      itemCount: widget.items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) {
        final item = widget.items[i];
        return HistoryCard(
          item: item,
          isLoading: _loadingId == item.id,
          onViewDetails: () => _openDetails(item),
        );
      },
    );

    if (widget.onRefresh == null) return list;

    return RefreshIndicator(
      color: context.goldColor,
      backgroundColor: context.refreshBg,
      onRefresh: widget.onRefresh!,
      child: list,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.goldColor.withOpacity(0.10),
                border: Border.all(color: context.goldColor.withOpacity(0.4)),
              ),
              child: Icon(
                Icons.history_rounded,
                color: context.goldColor.withOpacity(0.85),
                size: 40,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No interviews yet',
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your completed mock interviews will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}