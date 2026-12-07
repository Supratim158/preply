import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/history/interview_history_item.dart';
import 'package:preply/screens/Interview/history/interview_history_page.dart';
import 'package:preply/screens/Interview/interview_screen.dart';
import 'package:preply/screens/home/homescreen.dart';
import 'package:preply/screens/profile/profile_screen.dart';
import 'package:preply/screens/reminders/reminder_history_page.dart';
import 'package:preply/screens/reminders/reminder_screen.dart';
import 'package:preply/screens/resume/resume_cheker_screen.dart';
import 'package:preply/settings/settings.dart';

import '../../widgets/animated_bg.dart';
import '../constants/links.dart';
import '../services/in_app_notification_service.dart';
import 'home/components/notification_bottom_sheet.dart';
import 'profile/services/push_notification_service.dart';

class EntryScreen extends StatefulWidget {
  final dynamic token;
  final int initialIndex;

  const EntryScreen({
    super.key,
    required this.token,
    this.initialIndex = 0,
  });

  static _EntryScreenState? _activeState;

  static bool get hasActiveState =>
      _activeState != null && _activeState!.mounted;

  static void openTab(int index) {
    if (_activeState != null && _activeState!.mounted) {
      _activeState!._changeTab(index);
    }
  }

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  late int _currentIndex;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    EntryScreen._activeState = this;
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _initServices();
  }

  @override
  void dispose() {
    if (EntryScreen._activeState == this) {
      EntryScreen._activeState = null;
    }
    _pageController.dispose();
    super.dispose();
  }

  void _initServices() {
    // Initialize in-app notification tracking
    InAppNotificationService.initialize();

    final tokenStr = widget.token?.toString();
    if (tokenStr != null && tokenStr.isNotEmpty) {
      PushNotificationService.initialize(
        jwtToken: tokenStr,
        backendUrl: appBaseUrl,
      ).catchError((e) {
        debugPrint('Push notification init error: $e');
      });
    }
  }

  void _changeTab(int index) {
    if (index < 0 || index >= _screens.length) return;

    setState(() {
      _currentIndex = index;
    });

    if (_pageController.hasClients) {
      final currentPage = _pageController.page ?? _currentIndex.toDouble();
      if ((index - currentPage.round()).abs() > 1) {
        _pageController.jumpToPage(index);
      } else {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void _onPageChanged(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  late final List<Widget> _screens = [
    _KeepAlivePage(
      child: Homescreen(
        onNavigateTab: _changeTab,
      ),
    ),
    const _KeepAlivePage(child: ResumeChekerScreen()),
    const _KeepAlivePage(child: InterviewScreen()),
    const _KeepAlivePage(child: ReminderScreen()),
    const _KeepAlivePage(child: ProfileScreen()),
  ];

  final List<String> _titles = const [
    'P R Ξ P L Y',
    'Resume Checker',
    'Mock Interview',
    'Reminders',
    'Profile',
  ];

  // Exactly one action icon on Home (notifications) and Profile (settings), none on other pages.
  List<Widget> _buildAppBarActions([bool isDark = true]) {
    switch (_currentIndex) {
      case 0:
        // Home: Notification bell only
        return [
          _notificationBellIcon(isDark),
        ];

      case 1:
        // Resume Checker: No icons
        return [];

      case 2:
        // Mock Interview: No icons
        return [];

      case 3:
        // Reminders: History icon
        return [
          _appBarIcon(
            icon: Icons.history_rounded,
            tooltip: 'Reminders History',
            onTap: _openRemindersHistory,
            isDark: isDark,
          ),
        ];

      case 4:
        // Profile: Settings icon only
        return [
          _appBarIcon(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onTap: _openSettings,
            isDark: isDark,
          ),
        ];

      default:
        return [];
    }
  }

  Widget _appBarIcon({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool isDark = true,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(
        icon,
        color: isDark ? Colors.white : const Color(0xFF0F172A),
        size: 23,
      ),
    );
  }

  // ── Notification bell with live badge ──────────────────────────
  Widget _notificationBellIcon([bool isDark = true]) {
    return ValueListenableBuilder<int>(
      valueListenable: InAppNotificationService.unreadCountNotifier,
      builder: (context, unreadCount, _) {
        return IconButton(
          tooltip: 'Notifications',
          onPressed: _openNotifications,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                size: 23,
              ),
              if (unreadCount > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D4F),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF001A42) : Colors.white,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF4D4F).withOpacity(0.5),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 17,
                      minHeight: 17,
                    ),
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ── Open draggable notification sheet ──────────────────────────
  void _openNotifications() {
    NotificationBottomSheet.show(
      context,
      onOpenReminder: (_) {
        _changeTab(3); // Switch to Reminders tab
      },
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  void _uploadResume() {
    _showMessage('Connect your resume upload feature here');
  }

  void _openResumeHistory() {
    _showMessage('Connect your resume history here');
  }

  void _openInterviewHistory() {
    Navigator.of(context).push(
  MaterialPageRoute(
    builder: (_) => InterviewHistoryPage(
      items: InterviewHistoryItem.samples(), // replace with backend data
      // loadDetails: (item) async {
      //   // final json = await api.getInterviewAnalysis(item.id);
      //   // return InterviewResult.fromJson(json);
      // },
      onRefresh: () async {
        // re-fetch the list from your backend
      },
    ),
  ),
);
  }

  void _openInterviewSettings() {
    _showMessage('Connect your interview settings here');
  }

  void _openRemindersHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ReminderHistoryPage(),
      ),
    );
  }

  void _addReminder() {
    _showMessage('Connect your add reminder form here');
  }

  void _filterReminders() {
    _showMessage('Connect your reminder filters here');
  }

  void _editProfile() {
    _showMessage('Connect your profile editor here');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF172B50),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return SafeArea(
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF001A42) : Colors.transparent,
        extendBody: true,
        body: AnimatedBackground(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: isDark
                    ? Colors.transparent
                    : const Color(0xFFCBD5E1).withOpacity(0.55),
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                flexibleSpace: isDark
                    ? null
                    : ClipRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFCBD5E1).withOpacity(0.55),
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.transparent,
                                  width: 0.8,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                title: _currentIndex == 0
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            height: 32,
                            width: 32,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'P R Ξ P L Y',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        _titles[_currentIndex],
                        style: TextStyle(
                          color: textColor,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                actions: _buildAppBarActions(isDark),
              ),

              SliverFillRemaining(
                hasScrollBody: true,
                child: PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  physics: const BouncingScrollPhysics(),
                  children: _screens,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildGlassmorphicNavBar(),
      ),
    );
  }

  Widget _buildGlassmorphicNavBar() {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        bottomPadding > 0 ? bottomPadding : 16,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 25,
            sigmaY: 25,
          ),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: isDark
                  ? Colors.yellow.withOpacity(0.05)
                  : const Color(0xFFD9E2EC).withOpacity(0.72),
              border: Border.all(
                color: isDark
                    ? Colors.yellow.withOpacity(0.12)
                    : Colors.white.withOpacity(0.80),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.25)
                      : const Color(0xFF64748B).withOpacity(0.14),
                  blurRadius: 28,
                  spreadRadius: 0,
                  offset: const Offset(0, 8),
                ),
                if (!isDark)
                  BoxShadow(
                    color: Colors.white.withOpacity(0.70),
                    blurRadius: 1,
                    offset: const Offset(0, 1),
                  ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _navItem(
                  0,
                  Icons.home_rounded,
                  Icons.home_outlined,
                  'Home',
                  isDark,
                ),
                _navItem(
                  1,
                  Icons.description_rounded,
                  Icons.description_outlined,
                  'Resume',
                  isDark,
                ),
                _navItem(
                  2,
                  Icons.voice_chat_rounded,
                  Icons.voice_chat_outlined,
                  'Interview',
                  isDark,
                ),
                _navItem(
                  3,
                  Icons.event_available_rounded,
                  Icons.calendar_month_rounded,
                  'Reminders',
                  isDark,
                ),
                _navItem(
                  4,
                  Icons.person_rounded,
                  Icons.person_outline_rounded,
                  'Profile',
                  isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label,
    bool isDark,
  ) {
    final bool isActive = _currentIndex == index;
    final activeColor =
        isDark ? const Color(0xFFFFF3B0) : const Color(0xFF6C4DFF);
    final inactiveColor =
        isDark ? Colors.white.withOpacity(0.35) : const Color(0xFF64748B);

    return GestureDetector(
      onTap: () => _changeTab(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isActive ? activeIcon : inactiveIcon,
                key: ValueKey(isActive),
                color: isActive ? activeColor : inactiveColor,
                size: isActive ? 26 : 24,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? activeColor : inactiveColor,
              ),
              child: Text(label),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              height: 4,
              width: isActive ? 4 : 0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: activeColor,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: isDark
                              ? const Color(0xFFFFC107)
                              : const Color(0xFF6C4DFF).withOpacity(0.6),
                          blurRadius: 6,
                        ),
                      ]
                    : [],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeepAlivePage extends StatefulWidget {
  final Widget child;

  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
