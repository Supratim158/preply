import 'package:flutter/material.dart';
import '../../../../services/github_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../entry_screen.dart';
import '../../../profile/components/github_insights_dialog.dart';
import '../../../profile/components/profile_edit.dart';
import '../../../profile/services/profile_service.dart';

class GitHubCareerInsightsSection extends StatefulWidget {
  const GitHubCareerInsightsSection({super.key});

  @override
  State<GitHubCareerInsightsSection> createState() =>
      _GitHubCareerInsightsSectionState();
}

class _GitHubCareerInsightsSectionState
    extends State<GitHubCareerInsightsSection> {
  bool _loading = true;
  bool _isExpanded = false;
  Map<String, dynamic>? _insightsData;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchInsights();
  }

  Future<void> _fetchInsights() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final res = await GitHubService.getGithubInsights();
      if (!mounted) return;
      setState(() {
        _insightsData = res;
        _loading = false;
        // If connected and has insights, expand by default or keep collapsed
        if (res['connected'] == true &&
            res['recommendedDomain'] != null &&
            res['recommendedDomain'] != 'Insufficient Data') {
          _isExpanded = true;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _navigateToEditProfile() async {
    // If we're inside EntryScreen tabs, switch to Profile tab
    // Or open ProfileEditSheet directly
    try {
      final profile = await ProfileService.getProfile();
      if (!mounted) return;

      final education = (profile['education'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final experience = (profile['experience'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final rawSkills = profile['skills'];
      List<String> skills = [];
      if (rawSkills is String && rawSkills.isNotEmpty) {
        skills = rawSkills.split(',').map((s) => s.trim()).toList();
      }

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        useSafeArea: true,
        builder: (_) => ProfileEditSheet(
          name: profile['name']?.toString() ?? '',
          email: profile['email']?.toString() ?? '',
          profileImageUrl: profile['profile']?.toString(),
          education: education,
          experience: experience,
          skills: skills,
        ),
      );

      // Re-fetch insights when returning from edit profile
      _fetchInsights();
    } catch (_) {
      // Fallback: switch to profile tab
      if (EntryScreen.hasActiveState) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        EntryScreen.openTab(4);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    if (_loading) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: context.innerCardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.innerCardBorder),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(
              'Loading GitHub Career Insights...',
              style: TextStyle(
                fontSize: 12,
                color: context.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    final isConnected = _insightsData?['connected'] == true;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF13182C).withOpacity(0.9)
            : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isConnected
              ? Colors.deepPurpleAccent.withOpacity(0.35)
              : context.innerCardBorder,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Toggle Bar
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.deepPurpleAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.insights_rounded,
                      color: Colors.deepPurpleAccent,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GitHub Career Insights',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                        if (isConnected &&
                            _insightsData?['recommendedDomain'] != null &&
                            _insightsData?['recommendedDomain'] != 'Insufficient Data')
                          Text(
                            _insightsData!['recommendedDomain'],
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.deepPurpleAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: context.textMuted,
                  ),
                ],
              ),
            ),
          ),

          // Collapsible Details
          if (_isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: isConnected
                  ? _buildConnectedInsights()
                  : _buildDisconnectedState(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDisconnectedState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Connect your GitHub account from Edit Profile to discover your strongest technical domain.',
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: context.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _navigateToEditProfile,
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: const Text('Connect from Edit Profile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurpleAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectedInsights() {
    final domain = _insightsData?['recommendedDomain']?.toString() ?? 'Insufficient Data';
    final breakdown = (_insightsData?['domainBreakdown'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final reason = _insightsData?['reason']?.toString() ?? '';
    final lastAnalyzedAtStr = _insightsData?['lastAnalyzedAt']?.toString();
    DateTime? lastAnalyzedAt;
    if (lastAnalyzedAtStr != null) {
      lastAnalyzedAt = DateTime.tryParse(lastAnalyzedAtStr)?.toLocal();
    }

    if (domain == 'Insufficient Data' || breakdown.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reason.isNotEmpty
                ? reason
                : 'Insufficient repository activity found. Please push code or synchronize repositories in Edit Profile.',
            style: TextStyle(
              fontSize: 13,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _navigateToEditProfile,
            icon: const Icon(Icons.sync_rounded, size: 16),
            label: const Text('Manage GitHub in Edit Profile'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.deepPurpleAccent,
              side: const BorderSide(color: Colors.deepPurpleAccent),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      );
    }

    final topScore = breakdown.isNotEmpty ? (breakdown.first['score'] ?? 0) : 0;
    final topRepoCount = breakdown.isNotEmpty ? (breakdown.first['repositoryCount'] ?? 0) : 0;
    final otherDomains = breakdown.skip(1).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Recommended Domain Box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.deepPurpleAccent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.deepPurpleAccent.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Recommended Domain:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurpleAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                domain,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$topScore% of classified repository activity ($topRepoCount ${topRepoCount == 1 ? 'repo' : 'repos'}).',
                style: TextStyle(
                  fontSize: 12,
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Explanation text
        Text(
          reason,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.4,
            color: context.textSecondary,
          ),
        ),

        if (otherDomains.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            'Other domains:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          ...otherDomains.map((d) {
            final dName = d['domain']?.toString() ?? '';
            final dScore = d['score'] ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Text('• ', style: TextStyle(color: Colors.deepPurpleAccent)),
                  Expanded(
                    child: Text(
                      '$dName: $dScore%',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],

        const SizedBox(height: 12),

        if (lastAnalyzedAt != null)
          Text(
            'Last analyzed: ${lastAnalyzedAt.day}/${lastAnalyzedAt.month}/${lastAnalyzedAt.year}',
            style: TextStyle(
              fontSize: 11,
              color: context.textMuted,
            ),
          ),

        const SizedBox(height: 10),

        // View analyzed repositories option
        InkWell(
          onTap: () => GitHubInsightsSheet.show(context),
          borderRadius: BorderRadius.circular(8),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.open_in_new_rounded,
                  size: 14,
                  color: Colors.deepPurpleAccent,
                ),
                SizedBox(width: 6),
                Text(
                  'View Analyzed Repositories & Full Breakdown',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.deepPurpleAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
