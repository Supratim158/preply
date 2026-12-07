import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:preply/screens/profile/components/profile_card.dart';
import 'package:preply/screens/profile/components/profile_card_skeleton.dart';
import 'package:preply/screens/profile/components/profile_dashboard_cards.dart';
import 'package:preply/screens/profile/services/cloudinary_service.dart';
import 'package:preply/screens/profile/services/profile_service.dart';
import 'package:preply/screens/reminders/components/reminder.dart';
import 'package:preply/screens/reminders/services/reminder_service.dart';
import 'package:preply/services/ats_service.dart';
import 'package:preply/services/interview_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_snackbar.dart';
import '../../utils/google_auth_service.dart';
import '../auth/login_page.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;

  String _name = '';
  String _email = '';
  String? _profileImageUrl;
  List<Map<String, dynamic>> _education = [];
  List<Map<String, dynamic>> _experience = [];
  List<String> _skills = [];

  // Metrics matching YourProgressCard
  String _resumeScore = '--';
  String _interviewScore = '--';
  int _remindersDone = 0;
  int _totalReminders = 0;
  int _interviewsDone = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final userFuture = ProfileService.getProfile();
      final atsFuture =
          AtsService.getLatestScore().catchError((_) => <String, dynamic>{});
      final interviewHistoryFuture = InterviewService.getInterviewHistory()
          .catchError((_) => <Map<String, dynamic>>[]);
      final insightsFuture = InterviewService.getAiInsights()
          .catchError((_) => <String, dynamic>{});
      final remindersFuture =
          ReminderService.getAllReminders().catchError((_) => <Reminder>[]);

      final results = await Future.wait([
        userFuture,
        atsFuture,
        interviewHistoryFuture,
        insightsFuture,
        remindersFuture,
      ]);

      final user = results[0] as Map<String, dynamic>;
      final atsData = results[1] as Map<String, dynamic>;
      final history = results[2] as List<Map<String, dynamic>>;
      final insights = results[3] as Map<String, dynamic>;
      final reminders = results[4] as List<Reminder>;

      // 1. Resume Score
      String resumeScore = '--';
      final scoreVal = atsData['atsScore'] ?? atsData['score'];
      if (scoreVal != null) {
        resumeScore = scoreVal.toString();
      }

      // 2. Interview Score & Completed Count
      final completed =
          history.where((i) => i['status'] == 'completed').toList();
      int interviewsDone = completed.length;
      String interviewScore = '--';
      if (completed.isNotEmpty) {
        final recent = completed.first;
        final report = recent['finalReport'];
        final score = report is Map ? report['overallScore'] : null;
        if (score != null) {
          interviewScore = score.toString();
        }
      }

      // Fallback to AI insights if history was empty or pending
      if (interviewsDone == 0 && insights['totalInterviews'] != null) {
        interviewsDone = (insights['totalInterviews'] as num).toInt();
      }
      if (interviewScore == '--' &&
          insights['recentScore'] != null &&
          (insights['recentScore'] as num) > 0) {
        interviewScore = (insights['recentScore'] as num).round().toString();
      }

      // 3. Reminders / Applications Tracked
      final remindersDone =
          reminders.where((r) => r.isDone || r.status == 'done').length;
      final totalReminders = reminders.length;

      if (!mounted) return;
      setState(() {
        _applyUserData(user);
        _resumeScore = resumeScore;
        _interviewScore = interviewScore;
        _remindersDone = remindersDone;
        _totalReminders = totalReminders;
        _interviewsDone = interviewsDone;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showAppSnackBar(
        context,
        'Failed to load profile: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  void _applyUserData(Map<String, dynamic> user) {
    _name = (user['name'] ?? '').toString();
    _email = (user['email'] ?? '').toString();
    _profileImageUrl = user['profile']?.toString();

    if (user['education'] is List) {
      _education = (user['education'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } else {
      _education = [];
    }

    if (user['experience'] is List) {
      _experience = (user['experience'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } else {
      _experience = [];
    }

    final rawSkills = user['skills'];
    if (rawSkills is String && rawSkills.trim().isNotEmpty) {
      _skills = rawSkills
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (rawSkills is List) {
      _skills = rawSkills.map((s) => s.toString().trim()).toList();
    } else {
      _skills = [];
    }
  }

  Future<void> _handleSaveProfile(
    Map<String, dynamic> data,
    XFile? image,
  ) async {
    final payload = <String, dynamic>{
      'name': data['name'],
      'email': data['email'],
      'education': data['education'],
      'experience': data['experience'],
    };

    // Backend requires skills to be a string
    if (data['skills'] is List) {
      payload['skills'] = (data['skills'] as List).join(', ');
    } else if (data['skills'] is String) {
      payload['skills'] = data['skills'];
    }

    if (image != null) {
      final cloudinaryUrl = await CloudinaryService.uploadImage(image);
      payload['profile'] = cloudinaryUrl;
    } else if (_profileImageUrl != null && _profileImageUrl!.isNotEmpty) {
      payload['profile'] = _profileImageUrl;
    }

    final updatedUser = await ProfileService.updateProfile(payload);
    if (!mounted) return;

    setState(() {
      _applyUserData(updatedUser);
    });

    showAppSnackBar(context, 'Profile updated successfully ✨');
  }

  Future<void> _handleDeleteProfile() async {
    try {
      await ProfileService.deleteProfile();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await GoogleAuthService.signOut();

      if (!mounted) return;
      showAppSnackBar(context, 'Account deleted successfully');

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Failed to delete account: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: Colors.deepPurpleAccent,
      backgroundColor: context.refreshBg,
      onRefresh: _loadProfile,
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
                  if (_isLoading)
                    const ProfileCardSkeleton()
                  else
                    ProfileCard(
                      name: _name,
                      email: _email,
                      profileImageUrl: _profileImageUrl,
                      education: _education,
                      experience: _experience,
                      skills: _skills,
                      onSave: _handleSaveProfile,
                      onDelete: _handleDeleteProfile,
                    ),
                  const SizedBox(height: 15),
                  DashboardStatsCards(
                    resumeScore: _resumeScore,
                    interviewScore: _interviewScore,
                    remindersDone: _remindersDone,
                    totalReminders: _totalReminders,
                    interviewsDone: _interviewsDone,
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
