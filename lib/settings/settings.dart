import 'dart:ui';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:preply/screens/auth/login_page.dart';
import 'package:preply/screens/entry_screen.dart';
import 'package:preply/screens/profile/services/push_notification_service.dart';
import 'package:preply/theme/theme_controller.dart';
import 'package:preply/utils/app_snackbar.dart';
import 'package:preply/utils/google_auth_service.dart';
import 'package:preply/widgets/animated_bg.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? onEditProfile;
  final VoidCallback? onPrivacy;
  final VoidCallback? onHelp;
  final VoidCallback? onLogout;
  final ValueChanged<bool>? onThemeChanged;
  final ValueChanged<bool>? onNotificationsChanged;

  const SettingsScreen({
    super.key,
    this.onEditProfile,
    this.onPrivacy,
    this.onHelp,
    this.onLogout,
    this.onThemeChanged,
    this.onNotificationsChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool soundEffectsEnabled = true;
  bool _isLoggingOut = false;

  static const String _notifPrefKey = 'push_notifications_enabled';
  static const String _ttsPrefKey = 'audio_tts_coach_enabled';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        notificationsEnabled = prefs.getBool(_notifPrefKey) ?? true;
        soundEffectsEnabled = prefs.getBool(_ttsPrefKey) ?? true;
      });
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() => notificationsEnabled = value);
    widget.onNotificationsChanged?.call(value);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifPrefKey, value);

    try {
      await FirebaseMessaging.instance.setAutoInitEnabled(value);
      if (!value) {
        await FirebaseMessaging.instance.deleteToken();
        await PushNotificationService.disableNotifications();
      } else {
        await FirebaseMessaging.instance.requestPermission();
        await FirebaseMessaging.instance.getToken();
      }
    } catch (_) {}

    if (mounted) {
      showAppSnackBar(
        context,
        value ? 'Push notifications enabled 🔔' : 'Push notifications disabled 🔕',
      );
    }
  }

  Future<void> _toggleSoundEffects(bool value) async {
    setState(() => soundEffectsEnabled = value);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_ttsPrefKey, value);

    if (!value) {
      try {
        await FlutterTts().stop();
      } catch (_) {}
    }

    if (mounted) {
      showAppSnackBar(
        context,
        value
            ? 'Audio & TTS Coach enabled 🎙️'
            : 'Audio & TTS Coach muted for interviews 🔇',
      );
    }
  }

  Future<void> _onThemeSelected(ThemeMode mode) async {
    await ThemeController.instance.setThemeMode(mode);
    if (!mounted) return;
    setState(() {});
    widget.onThemeChanged?.call(mode == ThemeMode.dark);

    final message = mode == ThemeMode.system
        ? 'Theme set to System Default 🌓'
        : (mode == ThemeMode.light
            ? 'Light Mode activated ☀️'
            : 'Dark Mode activated 🌙');
    showAppSnackBar(context, message);
  }

  Future<void> _confirmLogout() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor:
              isDark ? const Color(0xFF14192B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: isDark
                  ? Colors.white.withOpacity(0.12)
                  : Colors.black.withOpacity(0.08),
            ),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEF4444).withOpacity(0.15),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFEF4444),
                  size: 28,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Log Out?',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Are you sure you want to log out of your Preply account?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark
                      ? Colors.white.withOpacity(0.65)
                      : const Color(0xFF64748B),
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: BorderSide(
                          color: isDark
                              ? Colors.white.withOpacity(0.2)
                              : Colors.black.withOpacity(0.15),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: isDark
                              ? Colors.white.withOpacity(0.85)
                              : const Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Log Out',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (shouldLogout != true || !mounted) return;

    setState(() => _isLoggingOut = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await GoogleAuthService.signOut();

      widget.onLogout?.call();

      if (!mounted) return;

      showAppSnackBar(context, 'Logged out successfully 👋');

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      showAppSnackBar(context, 'Error logging out: $e');
    }
  }

  void _showPrivacySecurityDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0F1528).withOpacity(0.96)
                : Colors.white.withOpacity(0.98),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.12)
                  : Colors.black.withOpacity(0.08),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.shield_rounded,
                      color: Color(0xFF38BDF8), size: 26),
                  const SizedBox(width: 10),
                  Text(
                    'Privacy & Security',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _securityInfoTile(
                icon: Icons.lock_outline_rounded,
                title: 'Data Encryption',
                description:
                    'Your resume documents, audio transcripts, and interview notes are encrypted at rest and in transit using TLS 1.3.',
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _securityInfoTile(
                icon: Icons.vpn_key_rounded,
                title: 'Secure Authentication',
                description:
                    'Google OAuth 2.0 & signed JWT tokens safeguard your session across devices.',
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _securityInfoTile(
                icon: Icons.remove_red_eye_outlined,
                title: 'Privacy Guaranteed',
                description:
                    'Preply never sells your career data to third parties or recruiters without explicit consent.',
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _securityInfoTile({
    required IconData icon,
    required String title,
    required String description,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.04)
            : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF38BDF8).withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF38BDF8), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withOpacity(0.6)
                        : const Color(0xFF64748B),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpSupportDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0F1528).withOpacity(0.96)
                : Colors.white.withOpacity(0.98),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.12)
                  : Colors.black.withOpacity(0.08),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.headset_mic_rounded,
                      color: Color(0xFF34D399), size: 26),
                  const SizedBox(width: 10),
                  Text(
                    'Help & Support',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _supportTile(
                icon: Icons.mail_outline_rounded,
                title: 'Email Support',
                value: 'support@preply.ai',
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  showAppSnackBar(
                      context, 'Contact support at support@preply.ai');
                },
              ),
              const SizedBox(height: 12),
              _supportTile(
                icon: Icons.question_answer_outlined,
                title: 'AI Assistant',
                value: 'Ask anything via the Home Bot',
                isDark: isDark,
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(height: 12),
              _supportTile(
                icon: Icons.bug_report_outlined,
                title: 'Report a Problem',
                value: 'Submit feedback & bug reports',
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  showAppSnackBar(
                      context, 'Thank you! Feedback module opening soon.');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _supportTile({
    required IconData icon,
    required String title,
    required String value,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.04)
              : Colors.black.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.black.withOpacity(0.06),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF34D399).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF34D399), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      color: isDark
                          ? Colors.white.withOpacity(0.55)
                          : const Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark
                  ? Colors.white.withOpacity(0.4)
                  : Colors.black.withOpacity(0.35),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF080D1D) : const Color(0xFFF8FAFC),
      body: AnimatedBackground(
        child: SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
            children: [
              _buildHeader(isDark),
              const SizedBox(height: 26),

              _buildSectionLabel('ACCOUNT'),
              _buildGlassCard(
                isDark: isDark,
                children: [
                  _buildTile(
                    icon: Icons.person_rounded,
                    iconGradient: const [
                      Color(0xFF8B5CF6),
                      Color(0xFF6366F1),
                    ],
                    title: 'Edit Profile',
                    subtitle: 'Name, resume bio, experience & skills',
                    isDark: isDark,
                    onTap: () {
                      if (widget.onEditProfile != null) {
                        widget.onEditProfile!();
                      } else {
                        Navigator.maybePop(context);
                        EntryScreen.openTab(4); // Switch to Profile Tab
                      }
                    },
                  ),
                  _buildDivider(isDark),
                  _buildTile(
                    icon: Icons.shield_rounded,
                    iconGradient: const [
                      Color(0xFF06B6D4),
                      Color(0xFF0EA5E9),
                    ],
                    title: 'Privacy & Security',
                    subtitle: 'Encryption, permissions & credentials',
                    isDark: isDark,
                    onTap: widget.onPrivacy ?? _showPrivacySecurityDialog,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _buildSectionLabel('PREFERENCES'),
              _buildGlassCard(
                isDark: isDark,
                children: [
                  // Push Notifications Switch Tile
                  _buildSwitchTile(
                    icon: Icons.notifications_active_rounded,
                    iconGradient: const [
                      Color(0xFFF59E0B),
                      Color(0xFFD97706),
                    ],
                    title: 'Push Notifications',
                    subtitle: notificationsEnabled
                        ? 'Reminders & mock interview alerts active'
                        : 'Alerts muted (permission disabled)',
                    value: notificationsEnabled,
                    isDark: isDark,
                    onChanged: _toggleNotifications,
                  ),
                  _buildDivider(isDark),

                  // Functional Theme Tile with 3 options: System Default, Light, Dark
                  _buildThemeTile(isDark),

                  _buildDivider(isDark),

                  // Audio & TTS Coach Switch Tile
                  _buildSwitchTile(
                    icon: Icons.volume_up_rounded,
                    iconGradient: const [
                      Color(0xFF10B981),
                      Color(0xFF059669),
                    ],
                    title: 'Audio & TTS Coach',
                    subtitle: soundEffectsEnabled
                        ? 'Voice read-aloud for interview questions'
                        : 'Muted (silent interview practice)',
                    value: soundEffectsEnabled,
                    isDark: isDark,
                    onChanged: _toggleSoundEffects,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _buildSectionLabel('SUPPORT & ABOUT'),
              _buildGlassCard(
                isDark: isDark,
                children: [
                  _buildTile(
                    icon: Icons.headset_mic_rounded,
                    iconGradient: const [
                      Color(0xFF10B981),
                      Color(0xFF059669),
                    ],
                    title: 'Help & Support',
                    subtitle: 'FAQs, tutorials & contact assistance',
                    isDark: isDark,
                    onTap: widget.onHelp ?? _showHelpSupportDialog,
                  ),
                  _buildDivider(isDark),
                  _buildTile(
                    icon: Icons.auto_awesome_rounded,
                    iconGradient: const [
                      Color(0xFFEC4899),
                      Color(0xFF8B5CF6),
                    ],
                    title: 'About Preply',
                    subtitle: 'Version 1.0.0 • AI Interview Platform',
                    isDark: isDark,
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'Preply',
                        applicationVersion: '1.0.0',
                        applicationIcon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF8B5CF6).withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.psychology_rounded,
                            color: Color(0xFFC4B5FD),
                            size: 30,
                          ),
                        ),
                        applicationLegalese:
                            'Your AI-powered career companion. All rights reserved.',
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 28),

              _buildSectionLabel('SESSION'),
              _buildLogoutTile(isDark),

              const SizedBox(height: 32),

              Center(
                child: Text(
                  'PREPLY  •  DESIGNED FOR FUTURE LEADERS',
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withOpacity(0.35)
                        : Colors.black.withOpacity(0.35),
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Material(
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : Colors.black.withOpacity(0.04),
              child: InkWell(
                onTap: () => Navigator.maybePop(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.12)
                          : Colors.black.withOpacity(0.08),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Personalize & manage your account',
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF8B5CF6).withOpacity(0.14),
            border:
                Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.35)),
          ),
          child: const Icon(
            Icons.tune_rounded,
            color: Color(0xFF8B5CF6),
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 9),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF818CF8),
          fontSize: 11,
          letterSpacing: 1.3,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildGlassCard({
    required List<Widget> children,
    required bool isDark,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.04)
                : Colors.white.withOpacity(0.88),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.09)
                  : Colors.black.withOpacity(0.07),
              width: 0.9,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );
  }

  /// 3-Option Functional Theme Selector (System, Light, Dark)
  Widget _buildThemeTile(bool isDark) {
    final currentMode = ThemeController.instance.themeMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.palette_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme',
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentMode == ThemeMode.system
                          ? 'System Default (Automatic)'
                          : (currentMode == ThemeMode.light
                              ? 'Light Theme Appearance'
                              : 'Dark AMOLED Appearance'),
                      style: TextStyle(
                        color: isDark
                            ? Colors.white.withOpacity(0.5)
                            : const Color(0xFF64748B),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 3-Option Segmented Pill Selector
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.04)
                  : Colors.black.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.black.withOpacity(0.08),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                _themeOptionPill(
                  label: 'System',
                  icon: Icons.brightness_auto_rounded,
                  mode: ThemeMode.system,
                  isSelected: currentMode == ThemeMode.system,
                  isDark: isDark,
                ),
                const SizedBox(width: 4),
                _themeOptionPill(
                  label: 'Light',
                  icon: Icons.light_mode_rounded,
                  mode: ThemeMode.light,
                  isSelected: currentMode == ThemeMode.light,
                  isDark: isDark,
                ),
                const SizedBox(width: 4),
                _themeOptionPill(
                  label: 'Dark',
                  icon: Icons.dark_mode_rounded,
                  mode: ThemeMode.dark,
                  isSelected: currentMode == ThemeMode.dark,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeOptionPill({
    required String label,
    required IconData icon,
    required ThemeMode mode,
    required bool isSelected,
    required bool isDark,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _onThemeSelected(mode),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF6C4DFF), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF6C4DFF).withOpacity(0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected
                    ? Colors.white
                    : (isDark
                        ? Colors.white.withOpacity(0.65)
                        : const Color(0xFF475569)),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : (isDark
                          ? Colors.white.withOpacity(0.75)
                          : const Color(0xFF334155)),
                  fontSize: 12,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required List<Color> iconGradient,
    required String title,
    required String subtitle,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: iconGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: iconGradient.first.withOpacity(0.32),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white.withOpacity(0.5)
                            : const Color(0xFF64748B),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark
                    ? Colors.white.withOpacity(0.35)
                    : Colors.black.withOpacity(0.3),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required List<Color> iconGradient,
    required String title,
    required String subtitle,
    required bool value,
    required bool isDark,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: iconGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: iconGradient.first.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withOpacity(0.5)
                        : const Color(0xFF64748B),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.88,
            child: Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF8B5CF6),
              activeTrackColor: const Color(0xFF8B5CF6).withOpacity(0.4),
              inactiveThumbColor:
                  isDark ? Colors.white70 : const Color(0xFFCBD5E1),
              inactiveTrackColor: isDark
                  ? Colors.white.withOpacity(0.12)
                  : Colors.black.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 0.8,
      indent: 68,
      endIndent: 16,
      color: isDark
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.06),
    );
  }

  Widget _buildLogoutTile(bool isDark) {
    final titleColor = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C);
    final subtitleColor = isDark
        ? const Color(0xFFFCA5A5).withOpacity(0.65)
        : const Color(0xFF991B1B).withOpacity(0.85);
    final iconColor = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLoggingOut ? null : _confirmLogout,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: isDark
                    ? const Color(0xFFEF4444).withOpacity(0.08)
                    : const Color(0xFFFEE2E2).withOpacity(0.90),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFFEF4444).withOpacity(0.24)
                      : const Color(0xFFFCA5A5),
                  width: 1.1,
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFFEF4444).withOpacity(0.08),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: isDark
                          ? const Color(0xFFEF4444).withOpacity(0.18)
                          : const Color(0xFFFECACA),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFFEF4444).withOpacity(0.4)
                            : const Color(0xFFF87171).withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    child: _isLoggingOut
                        ? Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: iconColor,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.logout_rounded,
                            color: iconColor,
                            size: 21,
                          ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isLoggingOut ? 'Logging out...' : 'Log Out',
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sign out of your Preply account',
                          style: TextStyle(
                            color: subtitleColor,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: isDark
                        ? const Color(0xFFEF4444).withOpacity(0.7)
                        : const Color(0xFFDC2626),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
