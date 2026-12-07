import 'package:flutter/material.dart';
import '../../../../services/github_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../profile/components/github_insights_dialog.dart';
import 'chat_colors.dart';

/// Card rendered inside the chat when GitHub is NOT connected.
class ChatGitHubNotConnectedCard extends StatelessWidget {
  final Future<void> Function()? onConnect;
  final VoidCallback? onRefresh;

  const ChatGitHubNotConnectedCard({
    super.key,
    this.onConnect,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final gold = isDark ? ChatColors.gold : const Color(0xFFD97706);
    final goldSoft = isDark ? ChatColors.goldSoft : const Color(0xFFB45309);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.04)
            : const Color(0xFFD97706).withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: gold.withOpacity(0.25),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: gold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: gold.withOpacity(0.25)),
                ),
                child: Icon(
                  Icons.code_rounded,
                  color: gold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connect GitHub to tell you the domain',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: isDark ? ChatColors.goldSoft : context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Domain Analysis Required',
                      style: TextStyle(
                        fontSize: 11,
                        color: context.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Connect your GitHub account so I can analyze your repositories, commits, and languages to accurately find and recommend your career domain.',
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? const [ChatColors.goldSoft, ChatColors.gold]
                          : const [Color(0xFFD97706), Color(0xFFB45309)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: gold.withOpacity(0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (onConnect != null) {
                        await onConnect!();
                      } else {
                        await GitHubService.connectGithub();
                      }
                    },
                    icon: Icon(
                      Icons.link_rounded,
                      size: 17,
                      color: isDark ? Colors.black87 : Colors.white,
                    ),
                    label: Text(
                      'Connect GitHub',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.black87 : Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              if (onRefresh != null) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onRefresh,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: goldSoft,
                    side: BorderSide(color: gold.withOpacity(0.35)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(Icons.refresh_rounded, size: 18),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Card rendered inside the chat when GitHub IS connected.
class ChatGitHubInsightsCard extends StatelessWidget {
  final Map<String, dynamic> insightsData;
  final VoidCallback? onRefresh;

  const ChatGitHubInsightsCard({
    super.key,
    required this.insightsData,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final gold = isDark ? ChatColors.gold : const Color(0xFFD97706);
    final goldSoft = isDark ? ChatColors.goldSoft : const Color(0xFFB45309);

    final domain = insightsData['recommendedDomain']?.toString() ?? 'Insufficient Data';
    final breakdown = (insightsData['domainBreakdown'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final reason = insightsData['reason']?.toString() ?? '';
    final lastAnalyzedAtStr = insightsData['lastAnalyzedAt']?.toString();
    DateTime? lastAnalyzedAt;
    if (lastAnalyzedAtStr != null) {
      lastAnalyzedAt = DateTime.tryParse(lastAnalyzedAtStr)?.toLocal();
    }

    final topScore = breakdown.isNotEmpty ? (breakdown.first['score'] ?? 0) : 0;
    final topRepoCount = breakdown.isNotEmpty ? (breakdown.first['repositoryCount'] ?? 0) : 0;
    final otherDomains = breakdown.skip(1).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.04)
            : const Color(0xFFD97706).withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: gold.withOpacity(0.30),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Mandatory bold header as requested
          Text(
            'You must choose this domain according to your domain',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
              color: isDark ? ChatColors.goldSoft : const Color(0xFFB45309),
            ),
          ),

          const SizedBox(height: 12),

          // 2. Recommended Domain Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: gold.withOpacity(0.35),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: gold, size: 15),
                    const SizedBox(width: 6),
                    Text(
                      'Recommended Domain',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: goldSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  domain,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                if (topScore > 0 || topRepoCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    '$topScore% of classified repository activity ($topRepoCount ${topRepoCount == 1 ? "repo" : "repos"}).',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 3. Reason text
          if (reason.isNotEmpty)
            Text(
              reason,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: context.textSecondary,
              ),
            ),

          // 4. Other domains breakdown
          if (otherDomains.isNotEmpty) ...[
            const SizedBox(height: 12),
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
                    Text('• ', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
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

          const SizedBox(height: 10),

          // 5. Last analyzed date
          if (lastAnalyzedAt != null)
            Text(
              'Last analyzed: ${lastAnalyzedAt.day}/${lastAnalyzedAt.month}/${lastAnalyzedAt.year}',
              style: TextStyle(
                fontSize: 11,
                color: context.textMuted,
              ),
            ),

          const SizedBox(height: 10),

          // 6. View Analyzed Repositories button
          InkWell(
            onTap: () => GitHubInsightsSheet.show(context),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 14,
                    color: gold,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'View Analyzed Repositories & Breakdown',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: gold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
