import 'package:flutter/material.dart';
import '../../../services/github_service.dart';
import '../../../theme/app_colors.dart';

class GitHubInsightsSheet extends StatefulWidget {
  const GitHubInsightsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => const GitHubInsightsSheet(),
    );
  }

  @override
  State<GitHubInsightsSheet> createState() => _GitHubInsightsSheetState();
}

class _GitHubInsightsSheetState extends State<GitHubInsightsSheet> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _insights;
  List<dynamic> _repositories = [];
  bool _loadingRepos = false;
  bool _showReposList = false;

  @override
  void initState() {
    super.initState();
    _fetchInsights();
  }

  Future<void> _fetchInsights() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await GitHubService.getGithubInsights();
      if (!mounted) return;
      setState(() {
        _insights = res;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _fetchRepositories() async {
    setState(() => _loadingRepos = true);
    try {
      final res = await GitHubService.getGithubRepositories(limit: 100);
      if (!mounted) return;
      setState(() {
        _repositories = res['repositories'] as List? ?? [];
        _loadingRepos = false;
        _showReposList = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingRepos = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load repositories: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: context.sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: context.sheetBorder),
          ),
          child: Column(
            children: [
              // Handle bar
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.textMuted.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Sheet header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.deepPurpleAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.insights_rounded,
                        color: Colors.deepPurpleAccent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'GitHub Career Insights',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: context.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Content body
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.deepPurpleAccent,
                        ),
                      )
                    : _error != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    size: 44,
                                    color: AppColors.error,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _error!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: context.textSecondary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: _fetchInsights,
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: const Text('Try Again'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.deepPurpleAccent,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _buildInsightsContent(scrollController),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInsightsContent(ScrollController scrollController) {
    final domain = _insights?['recommendedDomain']?.toString() ?? 'Insufficient Data';
    final confidence = _insights?['confidence']?.toString() ?? 'none';
    final reason = _insights?['reason']?.toString() ?? '';
    final totalRepos = _insights?['totalRepositories'] ?? 0;
    final analyzedRepos = _insights?['analyzedRepositories'] ?? 0;
    final breakdown = (_insights?['domainBreakdown'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final lastAnalyzedAtStr = _insights?['lastAnalyzedAt']?.toString();
    DateTime? lastAnalyzedAt;
    if (lastAnalyzedAtStr != null) {
      lastAnalyzedAt = DateTime.tryParse(lastAnalyzedAtStr)?.toLocal();
    }

    final isInsufficient = domain == 'Insufficient Data' || breakdown.isEmpty;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(20),
      children: [
        if (isInsufficient) ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.innerCardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.innerCardBorder),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 40,
                  color: Colors.amber,
                ),
                const SizedBox(height: 12),
                Text(
                  'Insufficient Repository Data',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  reason.isNotEmpty
                      ? reason
                      : 'Please synchronize public repositories with programming code to discover your strongest career domain.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          // Top Recommended Domain Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurpleAccent.withOpacity(0.25),
                  const Color(0xFF3B82F6).withOpacity(0.15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.deepPurpleAccent.withOpacity(0.4),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.deepPurpleAccent.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'RECOMMENDED DOMAIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _confidenceColor(confidence).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _confidenceColor(confidence).withOpacity(0.5),
                        ),
                      ),
                      child: Text(
                        'Confidence: ${confidence.toUpperCase()}',
                        style: TextStyle(
                          color: _confidenceColor(confidence),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  domain,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (breakdown.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${breakdown.first['score']}% of classified repository activity',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  reason,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Overview stats
          Row(
            children: [
              Expanded(
                child: _statItem(
                  'Total Repositories',
                  totalRepos.toString(),
                  Icons.folder_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statItem(
                  'Analyzed Repositories',
                  analyzedRepos.toString(),
                  Icons.analytics_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Domain Breakdown section
          Text(
            'Complete Domain Breakdown',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          ...breakdown.map((item) {
            final dName = item['domain']?.toString() ?? '';
            final score = (item['score'] as num?)?.toInt() ?? 0;
            final count = (item['repositoryCount'] as num?)?.toInt() ?? 0;
            final isTop = dName == domain;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.innerCardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isTop
                      ? Colors.deepPurpleAccent.withOpacity(0.4)
                      : context.innerCardBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          dName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isTop ? FontWeight.w700 : FontWeight.w600,
                            color: isTop ? Colors.deepPurpleAccent : context.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '$score%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isTop ? Colors.deepPurpleAccent : context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (score / 100.0).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: context.textMuted.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isTop ? Colors.deepPurpleAccent : const Color(0xFF3B82F6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$count ${count == 1 ? 'repository' : 'repositories'} contributed',
                    style: TextStyle(
                      fontSize: 11,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 12),

          if (lastAnalyzedAt != null)
            Text(
              'Last analyzed: ${lastAnalyzedAt.day}/${lastAnalyzedAt.month}/${lastAnalyzedAt.year} at ${lastAnalyzedAt.hour.toString().padLeft(2, '0')}:${lastAnalyzedAt.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 11,
                color: context.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
        ],

        const SizedBox(height: 20),

        // View analyzed repositories button & list
        if (!_showReposList)
          OutlinedButton.icon(
            onPressed: _loadingRepos ? null : _fetchRepositories,
            icon: _loadingRepos
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.list_alt_rounded),
            label: const Text('View Analyzed Repositories'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.deepPurpleAccent,
              side: const BorderSide(color: Colors.deepPurpleAccent),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          )
        else ...[
          Text(
            'Analyzed Repositories (${_repositories.length})',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ..._repositories.map((r) {
            final name = r['name']?.toString() ?? 'Unnamed';
            final desc = r['description']?.toString() ?? '';
            final lang = r['primaryLanguage']?.toString() ?? 'Unknown';
            final stars = r['stars'] ?? 0;
            final isFork = r['isFork'] == true;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.innerCardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.innerCardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isFork ? Icons.fork_right_rounded : Icons.book_outlined,
                        size: 16,
                        color: Colors.deepPurpleAccent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      if (stars > 0) ...[
                        const Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text(
                          stars.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (desc.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.deepPurpleAccent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          lang,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.deepPurpleAccent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (isFork) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Fork (Excluded)',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          }),
        ],

        const SizedBox(height: 30),
      ],
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.innerCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.innerCardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepPurpleAccent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _confidenceColor(String confidence) {
    switch (confidence.toLowerCase()) {
      case 'high':
        return const Color(0xFF10B981);
      case 'medium':
        return const Color(0xFFF59E0B);
      case 'low':
      default:
        return const Color(0xFF94A3B8);
    }
  }
}
