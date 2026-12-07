import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:preply/screens/reminders/components/reminder.dart';
import 'package:preply/screens/reminders/services/reminder_service.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/utils/app_snackbar.dart';
import 'package:preply/widgets/animated_bg.dart';

enum ReminderFilter { all, done, missed }

class ReminderHistoryPage extends StatefulWidget {
  const ReminderHistoryPage({super.key});

  @override
  State<ReminderHistoryPage> createState() => _ReminderHistoryPageState();
}

class _ReminderHistoryPageState extends State<ReminderHistoryPage> {
  final List<Reminder> _reminders = [];
  bool _isLoading = true;
  ReminderFilter _selectedFilter = ReminderFilter.all;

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
      // Sort newest first
      items.sort((a, b) => b.dateTime.compareTo(a.dateTime));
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
        'Failed to load history: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<void> _markDone(Reminder reminder) async {
    if (reminder.isDone) return;
    try {
      await ReminderService.markDone(reminder.id);
      if (!mounted) return;
      setState(() {
        final index = _reminders.indexWhere((r) => r.id == reminder.id);
        if (index != -1) {
          _reminders[index] = reminder.copyWith(isDone: true, status: 'done');
        }
      });
      showAppSnackBar(context, 'Reminder marked as done');
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Could not update: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<void> _deleteReminder(Reminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor: context.sheetBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: context.sheetBorder),
          ),
          title: Text(
            'Delete Reminder',
            style: TextStyle(
              color: context.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${reminder.title}"?',
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: context.textMuted),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      await ReminderService.deleteReminder(reminder.id);
      if (!mounted) return;
      setState(() {
        _reminders.removeWhere((r) => r.id == reminder.id);
      });
      showAppSnackBar(context, 'Reminder deleted');
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Failed to delete: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  List<Reminder> get _filteredReminders {
    switch (_selectedFilter) {
      case ReminderFilter.all:
        return _reminders;
      case ReminderFilter.done:
        return _reminders.where((r) => r.isDone).toList();
      case ReminderFilter.missed:
        return _reminders.where((r) => r.isMissed).toList();
    }
  }

  int get _doneCount => _reminders.where((r) => r.isDone).length;
  int get _missedCount => _reminders.where((r) => r.isMissed).length;

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context),
              _buildFilterChips(context),
              Expanded(child: _buildBody(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: context.cardBg,
              shape: BoxShape.circle,
              border: Border.all(color: context.cardBorder),
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: context.textPrimary,
                size: 18,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminders History',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$_doneCount completed · $_missedCount missed',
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

  Widget _buildFilterChips(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _filterPill(
            label: 'All',
            count: _reminders.length,
            filter: ReminderFilter.all,
            activeColor: const Color(0xFF3B82F6),
          ),
          const SizedBox(width: 8),
          _filterPill(
            label: 'Done',
            count: _doneCount,
            filter: ReminderFilter.done,
            activeColor: const Color(0xFF10B981),
          ),
          const SizedBox(width: 8),
          _filterPill(
            label: 'Missed',
            count: _missedCount,
            filter: ReminderFilter.missed,
            activeColor: const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _filterPill({
    required String label,
    required int count,
    required ReminderFilter filter,
    required Color activeColor,
  }) {
    final isSelected = _selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withOpacity(0.18)
                : context.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? activeColor.withOpacity(0.7)
                  : context.cardBorder,
              width: isSelected ? 1.4 : 1.0,
            ),
            boxShadow: isSelected ? context.cardShadow : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? activeColor : context.textPrimary,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? activeColor.withOpacity(0.24)
                      : (context.isDark
                          ? Colors.white.withOpacity(0.08)
                          : Colors.black.withOpacity(0.06)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? activeColor : context.textSecondary,
                    fontSize: 11,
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

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: const Color(0xFF3B82F6),
        ),
      );
    }

    final items = _filteredReminders;

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchReminders,
        color: const Color(0xFF3B82F6),
        backgroundColor: context.refreshBg,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.22),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.cardBg,
                      border: Border.all(color: context.cardBorder),
                    ),
                    child: Icon(
                      _selectedFilter == ReminderFilter.done
                          ? Icons.task_alt_rounded
                          : (_selectedFilter == ReminderFilter.missed
                              ? Icons.alarm_off_rounded
                              : Icons.history_toggle_off_rounded),
                      size: 42,
                      color: context.textMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _selectedFilter == ReminderFilter.done
                        ? 'No completed reminders yet'
                        : (_selectedFilter == ReminderFilter.missed
                            ? 'No missed reminders! All clear'
                            : 'No reminder history found'),
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pull down to refresh',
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

    return RefreshIndicator(
      onRefresh: _fetchReminders,
      color: const Color(0xFF3B82F6),
      backgroundColor: context.refreshBg,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
        itemCount: items.length,
        itemBuilder: (ctx, index) {
          final item = items[index];
          return _buildHistoryCard(context, item);
        },
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, Reminder item) {
    final isDone = item.isDone;
    final isMissed = item.isMissed;

    final statusColor = isDone
        ? const Color(0xFF10B981)
        : (isMissed ? const Color(0xFFEF4444) : const Color(0xFF3B82F6));

    final statusLabel = isDone
        ? 'Done'
        : (isMissed ? 'Missed' : 'Scheduled');

    final statusIcon = isDone
        ? Icons.check_circle_rounded
        : (isMissed ? Icons.error_outline_rounded : Icons.schedule_rounded);

    final y = item.dateTime.year;
    final m = item.dateTime.month.toString().padLeft(2, '0');
    final d = item.dateTime.day.toString().padLeft(2, '0');
    final h = item.dateTime.hour.toString().padLeft(2, '0');
    final min = item.dateTime.minute.toString().padLeft(2, '0');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorder),
        boxShadow: context.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status icon circle
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: context.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  statusIcon,
                                  size: 11,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  statusLabel,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (item.note.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          item.note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 13,
                            color: context.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '$d-$m-$y  ·  $h:$min',
                            style: TextStyle(
                              color: context.textMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Options Menu: only Done (if !isDone) and Delete
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: context.textSecondary,
                    size: 19,
                  ),
                  color: context.sheetBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: context.sheetBorder),
                  ),
                  onSelected: (value) {
                    if (value == 'done') {
                      _markDone(item);
                    } else if (value == 'delete') {
                      _deleteReminder(item);
                    }
                  },
                  itemBuilder: (ctx) => [
                    if (!isDone)
                      PopupMenuItem<String>(
                        value: 'done',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              color: Color(0xFF10B981),
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Done',
                              style: TextStyle(
                                color: context.textPrimary,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.redAccent,
                            size: 18,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Delete',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

