import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:preply/screens/home/chatbot/chatbot.dart';
import 'package:preply/screens/home/components/action_glass_card.dart';
import 'package:preply/screens/home/components/ai_career_insight.dart';
import 'package:preply/screens/profile/services/profile_service.dart';
import 'package:preply/screens/reminders/components/reminder_skeleton.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/glass_floating_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/ats_service.dart';
import '../../services/interview_service.dart';
import '../../services/in_app_notification_service.dart';
import '../reminders/components/date_helpers.dart';
import '../reminders/components/reminder.dart';
import '../reminders/services/reminder_service.dart';
import 'components/upcoming_reminders_card.dart';
import 'components/your_progress_card.dart';

class Homescreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const Homescreen({
    super.key,
    required this.onNavigateTab,
  });

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  List<Reminder> _reminders = [];
  bool _isLoading = true;
  String _resumeScore = '--';
  String _userName = '';
  String _aiCareerInsight =
      "Take mock interviews to generate personalized AI career insights and track role progress.";
  String _interviewScore = '--';
  int _interviewsPracticed = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
    _fetchReminders();
    _fetchResumeScore();
    _fetchInterviewInsights();
  }

  Future<void> _fetchUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedName = prefs.getString('user_name');
      if (cachedName != null && cachedName.trim().isNotEmpty && mounted) {
        setState(() => _userName = cachedName.trim());
      }

      final profile = await ProfileService.getProfile();
      final name = profile['name']?.toString().trim();
      if (name != null && name.isNotEmpty) {
        await prefs.setString('user_name', name);
        if (mounted) {
          setState(() => _userName = name);
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchReminders() async {
    try {
      final items = await ReminderService.getAllReminders();
      // Also sync notifications with backend in parallel
      InAppNotificationService.fetchNotifications().catchError((_) => <InAppNotification>[]);

      if (!mounted) return;
      setState(() {
        _reminders = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchResumeScore() async {
    try {
      final data = await AtsService.getLatestScore();
      if (!mounted) return;
      final score = data['atsScore'] ?? data['score'];
      if (score != null) {
        setState(() {
          _resumeScore = score.toString();
        });
      }
    } catch (_) {
      // Silently fail – keep '--' as default
    }
  }

  Future<void> _fetchInterviewInsights() async {
    // 1. Fetch recent interview history for latest score and count
    try {
      final history = await InterviewService.getInterviewHistory();
      if (!mounted) return;
      final completed =
          history.where((i) => i['status'] == 'completed').toList();
      setState(() {
        _interviewsPracticed = completed.length;
        if (completed.isNotEmpty) {
          final recent = completed.first;
          final report = recent['finalReport'];
          final score = report is Map ? report['overallScore'] : null;
          if (score != null) {
            _interviewScore = score.toString();
          }
        }
      });
    } catch (_) {}

    // 2. Fetch AI career insights
    try {
      final data = await InterviewService.getAiInsights();
      if (!mounted) return;
      setState(() {
        final insightText = data['insight'];
        if (insightText != null && insightText.toString().trim().isNotEmpty) {
          _aiCareerInsight = insightText.toString().trim();
        }
        // If interview history had no completed interviews, fall back to insights total
        if (_interviewsPracticed == 0) {
          final total = data['totalInterviews'];
          if (total != null) {
            _interviewsPracticed = (total as num).toInt();
          }
        }
        if (_interviewScore == '--') {
          final recentScore = data['recentScore'];
          if (recentScore is num && recentScore > 0) {
            _interviewScore = recentScore.round().toString();
          }
        }
      });
    } catch (_) {
      // Silently fail – keep default
    }
  }

  int get _remindersDone =>
      _reminders.where((r) => r.isDone || r.status == 'done').length;

  int get _totalReminders => _reminders.length;

  List<Reminder> get _upcomingReminders {
    // Only pending, non-cancelled reminders sorted ascending by dateTime
    final now = DateTime.now();
    return _reminders
        .where((r) =>
            !r.isDone &&
            r.status != 'cancelled' &&
            r.status != 'missed' &&
            r.dateTime.isAfter(now))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  String _formatReminderTime(DateTime dt) {
    final now = DateTime.now();
    final timeStr = TimeOfDay.fromDateTime(dt).format(context);
    if (isSameDay(dt, now)) {
      return 'Today, $timeStr';
    } else if (isSameDay(dt, now.add(const Duration(days: 1)))) {
      return 'Tomorrow, $timeStr';
    } else {
      final monthShort = kMonths[dt.month - 1].substring(0, 3);
      return '$monthShort ${dt.day}, $timeStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90.0),
        child: GlassFloatingButton(
          type: FloatingButtonType.lottie,
          lottiePath: 'assets/animations/ai_robot.json',
          size: 65,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ChatPage(),
              ),
            );
          },
        ),
      ),
      body: RefreshIndicator(
        color: const Color(0xFF6C4DFF),
        backgroundColor: context.refreshBg,
        onRefresh: () async {
          await Future.wait([
            _fetchUserProfile(),
            _fetchReminders(),
            _fetchResumeScore(),
            _fetchInterviewInsights(),
          ]);
        },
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
                  // Welcome heading
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _userName.isNotEmpty
                              ? 'Hello, $_userName'
                              : 'Hello there',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      SizedBox(
                        width: 50,
                        height: 50,
                        child: Lottie.asset(
                          'assets/animations/waving hand.json',
                          repeat: true,
                          animate: true,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Subtitle
                  Text(
                    "Let's prepare you for your next opportunity.",
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // AI Career Insight
                  AICareerInsight(
                    insight: _aiCareerInsight, 
                    onTap: () { 
                      
                    },),

                  const SizedBox(height: 15),

                  // Progress cards (4 containers)
                  YourProgressCard(
                    resumeScore: _resumeScore,
                    onResumeTap: () {
                      widget.onNavigateTab(1);
                    },
                    interviewScore: _interviewScore,
                    onInterviewTap: () {
                      widget.onNavigateTab(2);
                    },
                    remindersDone: _remindersDone,
                    totalReminders: _totalReminders,
                    onApplicationsTap: () {
                      widget.onNavigateTab(3);
                    },
                    interviewsDone: _interviewsPracticed,
                    onInterviewsDoneTap: () {
                      widget.onNavigateTab(2);
                    },
                  ),

                  const SizedBox(height: 20),

                  // Upcoming Reminders heading
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            size: 17,
                            color: context.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "Upcoming Reminders",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: context.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          widget.onNavigateTab(3);
                        },
                        child: const Text(
                          "View All Reminders",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF38BDF8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // Dynamic Upcoming Reminders from backend
                  if (_isLoading)
                    const ReminderSkeleton()
                  else if (_upcomingReminders.isEmpty)
                    GestureDetector(
                      onTap: () {
                        widget.onNavigateTab(3);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: context.cardBorder,
                          ),
                          boxShadow: context.isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: const Color(0xFF64748B)
                                        .withOpacity(0.06),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFF6C4DFF).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF6C4DFF)
                                      .withOpacity(0.24),
                                ),
                              ),
                              child: const Icon(
                                Icons.event_available_rounded,
                                color: Color(0xFF6C4DFF),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'No upcoming reminders',
                                    style: TextStyle(
                                      color: context.textPrimary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Tap here to add a new reminder',
                                    style: TextStyle(
                                      color: context.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: context.textMuted,
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._upcomingReminders.take(3).map((r) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: UpcomingReminders(
                            title: r.title,
                            description: r.note.isNotEmpty
                                ? r.note
                                : 'Scheduled for ${_formatReminderTime(r.dateTime)}',
                            reminderTime:
                                _formatReminderTime(r.dateTime),
                            icon: Icons.event_note_rounded,
                            onTap: () {
                              widget.onNavigateTab(3);
                            },
                          ),
                        )),

                  const SizedBox(height: 15),

                  Text(
                    "Quick Actions",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: context.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 15),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.30,
                    padding: EdgeInsets.zero,
                    children: [
                      ActionGlassCard(
                        icon: Icons.description_outlined,
                        title: 'Resume Checker',
                        onTap: () {
                          widget.onNavigateTab(1);
                        },
                      ),
                      ActionGlassCard(
                        icon: Icons.voice_chat_outlined,
                        title: 'Mock Interview',
                        onTap: () {
                          widget.onNavigateTab(2);
                        },
                      ),
                      ActionGlassCard(
                        icon: Icons.event_available_rounded,
                        title: 'Reminders',
                        onTap: () {
                          widget.onNavigateTab(3);
                        },
                      ),
                    ],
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
