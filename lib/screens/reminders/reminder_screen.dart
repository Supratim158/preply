import 'package:flutter/material.dart';
import 'package:preply/screens/reminders/components/reminder_skeleton.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/glass_floating_button.dart';

import '../../utils/app_snackbar.dart';
import '../../widgets/animated_page_transition.dart';
import 'components/add_reminder_screen.dart';
import 'components/date_helpers.dart';
import 'components/empty_reminders.dart';
import 'components/month_calendar.dart';
import 'components/reminder.dart';
import 'components/reminder_header.dart';
import 'components/reminder_tile.dart';
import 'reminder_history_page.dart';
import 'services/reminder_service.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final List<Reminder> _reminders = [];
  DateTime _selectedDate = DateTime.now();
  bool _calendarOpen = false;
  bool _isLoading = true;

  // Selected date filter state
  bool _isDateSelected = false;
  bool _isLoadingDateReminders = false;
  List<Reminder> _selectedDateReminders = [];
  String? _dateFetchMessage;

  @override
  void initState() {
    super.initState();
    _fetchReminders();
  }

  Future<void> _fetchReminders() async {
    setState(() => _isLoading = true);
    try {
      final items = await ReminderService.getAllReminders();
      if (!mounted) return;
      setState(() {
        _reminders.clear();
        _reminders.addAll(items);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showAppSnackBar(
        context,
        'Failed to load reminders: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<void> _fetchRemindersForDate(DateTime date) async {
    setState(() {
      _isLoadingDateReminders = true;
      _dateFetchMessage = null;
    });

    try {
      final result = await ReminderService.getRemindersByDate(date);
      if (!mounted) return;
      setState(() {
        _selectedDateReminders = result.reminders;
        _dateFetchMessage = result.message;
        _isLoadingDateReminders = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _selectedDateReminders = [];
        _dateFetchMessage = 'No reminder';
        _isLoadingDateReminders = false;
      });
      showAppSnackBar(
        context,
        'Failed to load reminders: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _isDateSelected = true;
      _calendarOpen = false;
    });
    _fetchRemindersForDate(date);
  }

  Future<void> _onRefresh() async {
    if (_isDateSelected) {
      await Future.wait([
        _fetchRemindersForDate(_selectedDate),
        _fetchReminders(),
      ]);
    } else {
      await _fetchReminders();
    }
  }

  List<Reminder> get _todayReminders {
    final now = DateTime.now();
    return _reminders.where((r) => isSameDay(r.dateTime, now)).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<Reminder> get _upcomingReminders {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _reminders
        .where((r) {
          final reminderDate = DateTime(
            r.dateTime.year,
            r.dateTime.month,
            r.dateTime.day,
          );
          return reminderDate.isAfter(today);
        })
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  bool _hasReminderOn(DateTime day) =>
      _reminders.any((r) => isSameDay(r.dateTime, day));

  Future<void> _openAddScreen() async {
    final result = await AppTransitions.push<Reminder>(
      context,
      AddReminderScreen(
        initialDate: _selectedDate,
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _reminders.add(result);
        if (_isDateSelected && isSameDay(result.dateTime, _selectedDate)) {
          _selectedDateReminders.add(result);
          _selectedDateReminders.sort(
            (a, b) => a.dateTime.compareTo(b.dateTime),
          );
        }
      });
      _fetchReminders();
      if (_isDateSelected) {
        _fetchRemindersForDate(_selectedDate);
      }
    }
  }

  Future<void> _toggleDone(Reminder r) async {
    if (r.isDone) return;

    // Optimistic update
    setState(() {
      final i = _reminders.indexWhere((e) => e.id == r.id);
      if (i != -1) {
        _reminders[i] = r.copyWith(isDone: true, status: 'done');
      }
      final si = _selectedDateReminders.indexWhere((e) => e.id == r.id);
      if (si != -1) {
        _selectedDateReminders[si] = r.copyWith(isDone: true, status: 'done');
      }
    });

    try {
      final updated = await ReminderService.markDone(r.id);
      if (!mounted) return;
      setState(() {
        final i = _reminders.indexWhere((e) => e.id == r.id);
        if (i != -1) {
          _reminders[i] = updated;
        }
        final si = _selectedDateReminders.indexWhere((e) => e.id == r.id);
        if (si != -1) {
          _selectedDateReminders[si] = updated;
        }
      });
    } catch (e) {
      if (!mounted) return;
      // Revert on failure
      setState(() {
        final i = _reminders.indexWhere((e) => e.id == r.id);
        if (i != -1) {
          _reminders[i] = r;
        }
        final si = _selectedDateReminders.indexWhere((e) => e.id == r.id);
        if (si != -1) {
          _selectedDateReminders[si] = r;
        }
      });
      showAppSnackBar(
        context,
        'Could not mark as done: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<void> _delete(Reminder r) async {
    final index = _reminders.indexWhere((e) => e.id == r.id);
    final selectedIndex =
        _selectedDateReminders.indexWhere((e) => e.id == r.id);
    if (index == -1 && selectedIndex == -1) return;

    setState(() {
      if (index != -1) _reminders.removeAt(index);
      if (selectedIndex != -1) _selectedDateReminders.removeAt(selectedIndex);
    });

    try {
      await ReminderService.deleteReminder(r.id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (index != -1) _reminders.insert(index, r);
        if (selectedIndex != -1) {
          _selectedDateReminders.insert(selectedIndex, r);
        }
      });
      showAppSnackBar(
        context,
        'Could not delete reminder: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required int count,
    required Color accentColor,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accentColor.withOpacity(0.3)),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: accentColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySectionCard({
    required String message,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: context.textSecondary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayItems = _todayReminders;
    final upcomingItems = _upcomingReminders;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: GlassFloatingButton(
          type: FloatingButtonType.icon,
          icon: Icons.add_alarm_rounded,
          iconColor: Colors.white,
          onPressed: _openAddScreen,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: RefreshIndicator(
        color: const Color(0xFF4C8DF6),
        backgroundColor: context.refreshBg,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Reminder header and expandable calendar.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                  left: 17,
                  right: 17,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ReminderHeader(
                      selectedDate:
                          _isDateSelected ? _selectedDate : DateTime.now(),
                      isExpanded: _calendarOpen,
                      onToggle: () {
                        setState(() {
                          _calendarOpen = !_calendarOpen;
                        });
                      },
                      onHistoryTap: () {
                        Navigator.of(context)
                            .push(
                              MaterialPageRoute(
                                builder: (_) => const ReminderHistoryPage(),
                              ),
                            )
                            .then((_) => _onRefresh());
                      },
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      alignment: Alignment.topCenter,
                      child: _calendarOpen
                          ? MonthCalendar(
                              selectedDate: _selectedDate,
                              hasReminderOn: _hasReminderOn,
                              onDateSelected: _onDateSelected,
                            )
                          : const SizedBox.shrink(),
                    ),
                    Divider(
                      color: context.dividerColor,
                      height: 17,
                    ),
                  ],
                ),
              ),
            ),

            // If a specific date is selected from calendar:
            if (_isDateSelected) ...[
              // Filter status pill bar with clear button
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4C8DF6).withOpacity(0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF4C8DF6).withOpacity(0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              size: 14,
                              color: Color(0xFF4C8DF6),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_selectedDate.day} ${kMonths[_selectedDate.month - 1]} ${_selectedDate.year}',
                              style: TextStyle(
                                color: context.isDark
                                    ? const Color(0xFF93C5FD)
                                    : const Color(0xFF1D4ED8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isDateSelected = false;
                            _selectedDate = DateTime.now();
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.close_rounded,
                                size: 15,
                                color: context.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Show All',
                                style: TextStyle(
                                  color: context.textSecondary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_isLoadingDateReminders)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 17, vertical: 8),
                    child: Column(
                      children: [
                        ReminderSkeleton(),
                        SizedBox(height: 16),
                        ReminderSkeleton(),
                      ],
                    ),
                  ),
                )
              else if (_selectedDateReminders.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyReminders(
                    message: _dateFetchMessage,
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    title: isSameDay(_selectedDate, DateTime.now())
                        ? "Today's Reminders"
                        : 'Reminders on ${_selectedDate.day} ${kMonths[_selectedDate.month - 1]}',
                    icon: Icons.event_available_rounded,
                    count: _selectedDateReminders.length,
                    accentColor: const Color(0xFF4C8DF6),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final reminder = _selectedDateReminders[index];
                      return ReminderTile(
                        reminder: reminder,
                        onToggleDone: () => _toggleDone(reminder),
                        onDelete: () => _delete(reminder),
                      );
                    },
                    childCount: _selectedDateReminders.length,
                  ),
                ),
              ],
            ] else ...[
              // Default state: Today's Reminders & Upcoming Reminders
              if (_isLoading && _reminders.isEmpty)
                const SliverToBoxAdapter(
                  child: Column(
                    children: [
                      ReminderSkeleton(),
                      SizedBox(height: 20),
                      ReminderSkeleton(),
                    ],
                  ),
                )
              else ...[
                // Section 1: Today's Reminders
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    title: "Today's Reminders",
                    icon: Icons.today_rounded,
                    count: todayItems.length,
                    accentColor: const Color(0xFF4C8DF6),
                  ),
                ),
                if (todayItems.isEmpty)
                  SliverToBoxAdapter(
                    child: _buildEmptySectionCard(
                      message: 'No reminders scheduled for today',
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final reminder = todayItems[index];
                        return ReminderTile(
                          reminder: reminder,
                          onToggleDone: () => _toggleDone(reminder),
                          onDelete: () => _delete(reminder),
                        );
                      },
                      childCount: todayItems.length,
                    ),
                  ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 16),
                ),

                // Section 2: Upcoming Reminders
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    title: 'Upcoming Reminders',
                    icon: Icons.upcoming_rounded,
                    count: upcomingItems.length,
                    accentColor: const Color(0xFFA78BFA),
                  ),
                ),
                if (upcomingItems.isEmpty)
                  SliverToBoxAdapter(
                    child: _buildEmptySectionCard(
                      message: 'No upcoming reminders',
                      icon: Icons.event_available_outlined,
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final reminder = upcomingItems[index];
                        return ReminderTile(
                          reminder: reminder,
                          onToggleDone: () => _toggleDone(reminder),
                          onDelete: () => _delete(reminder),
                        );
                      },
                      childCount: upcomingItems.length,
                    ),
                  ),
              ],
            ],

            // Bottom spacing for FAB
            const SliverToBoxAdapter(
              child: SizedBox(height: 110),
            ),
          ],
        ),
      ),
    );
  }
}
