import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/screens/Interview/result/componets/score_header_card.dart';
import 'package:preply/screens/Interview/result/componets/skill_bars_card.dart';
import 'package:preply/screens/Interview/result/componets/skill_radar_card.dart';
import 'package:preply/screens/Interview/result/componets/strengths_card.dart';
import 'package:preply/screens/Interview/result/componets/suggestions_card.dart';
import 'package:preply/screens/Interview/result/componets/summary_card.dart';
import 'package:preply/screens/Interview/result/componets/weakness_card.dart';
import 'package:preply/screens/Interview/result/interview_result.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_bg.dart';

class InterviewDetailsPage extends StatelessWidget {
  const InterviewDetailsPage({
    super.key,
    required this.result,
    this.jobRole,
  });

  final InterviewResult result;
  final String? jobRole;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ScoreHeaderCard(score: result.overallScore),
                      const SizedBox(height: 14),
                      SkillBarsCard(
                        technical: result.technical,
                        communication: result.communication,
                        problemSolving: result.problemSolving,
                        behavioral: result.behavioral,
                      ),
                      const SizedBox(height: 14),
                      SummaryCard(summary: result.summary),
                      const SizedBox(height: 14),
                      StrengthsCard(items: result.strengths),
                      const SizedBox(height: 14),
                      WeaknessCard(items: result.weaknesses),
                      const SizedBox(height: 14),
                      SuggestionsCard(items: result.suggestions),
                      const SizedBox(height: 14),
                      SkillRadarCard(
                        technical: result.technical,
                        communication: result.communication,
                        problemSolving: result.problemSolving,
                        behavioral: result.behavioral,
                        confidence: result.confidence,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: GlassContainer(
              radius: 14,
              padding: const EdgeInsets.all(10),
              child: Icon(Icons.arrow_back_rounded,
                  color: context.goldColor, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Interview Analysis',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (jobRole != null && jobRole!.isNotEmpty)
                  Text(
                    jobRole!,
                    style: TextStyle(
                      color: context.goldColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}