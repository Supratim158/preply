import 'package:preply/screens/Interview/result/interview_result.dart';


class InterviewHistoryItem {
  final String id;
  final String jobRole;
  final DateTime takenAt;
  final int score; // 0-100
  final String status;

  /// Optional. If you already have the full analysis, pass it here.
  /// Otherwise the page calls `loadDetails` when the user taps the button.
  final InterviewResult? result;

  const InterviewHistoryItem({
    required this.id,
    required this.jobRole,
    required this.takenAt,
    required this.score,
    this.status = 'completed',
    this.result,
  });

  bool get isCompleted => status.toLowerCase() == 'completed';

  factory InterviewHistoryItem.fromJson(Map<String, dynamic> j) {
    final id = (j['_id'] ?? j['id'])?.toString() ?? '';
    final role =
        (j['targetRole'] ?? j['jobRole'] ?? j['job_role'])?.toString() ??
            'Interview';
    final dateStr =
        (j['createdAt'] ?? j['startedAt'] ?? j['taken_at'])?.toString() ?? '';
    final dt = DateTime.tryParse(dateStr)?.toLocal() ?? DateTime.now();
    final status = (j['status'] ?? 'completed').toString().toLowerCase();

    int score = 0;
    if (j['finalReport'] is Map) {
      final report = j['finalReport'] as Map;
      score = ((report['overallScore'] ?? report['overall_score']) as num?)
              ?.round() ??
          0;
    } else {
      score = ((j['score'] ?? j['overallScore']) as num?)?.round() ?? 0;
    }

    InterviewResult? result;
    if (j['finalReport'] is Map) {
      try {
        result = InterviewResult.fromJson(Map<String, dynamic>.from(j));
      } catch (_) {}
    }

    return InterviewHistoryItem(
      id: id,
      jobRole: role,
      takenAt: dt,
      score: score,
      status: status,
      result: result,
    );
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// e.g. "08 Nov 2026"
  String get dateLabel {
    final d = takenAt.day.toString().padLeft(2, '0');
    return '$d ${_months[takenAt.month - 1]} ${takenAt.year}';
  }

  /// e.g. "4:30 PM"
  String get timeLabel {
    final h = takenAt.hour % 12 == 0 ? 12 : takenAt.hour % 12;
    final m = takenAt.minute.toString().padLeft(2, '0');
    final period = takenAt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  /// e.g. "Today", "Yesterday", "3 days ago"
  String get relativeLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(takenAt.year, takenAt.month, takenAt.day);
    final diff = today.difference(day).inDays;

    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '$diff days ago';
    if (diff < 30) return '${diff ~/ 7} wk ago';
    return dateLabel;
  }

  /// Placeholder data to preview the page.
  static List<InterviewHistoryItem> samples() {
    final now = DateTime.now();
    return [
      InterviewHistoryItem(
        id: '1',
        jobRole: 'Flutter Developer',
        takenAt: now.subtract(const Duration(hours: 3)),
        score: 81,
      ),
      InterviewHistoryItem(
        id: '2',
        jobRole: 'Software Engineer',
        takenAt: now.subtract(const Duration(days: 2, hours: 5)),
        score: 74,
      ),
      InterviewHistoryItem(
        id: '3',
        jobRole: 'Backend Developer',
        takenAt: now.subtract(const Duration(days: 9)),
        score: 58,
      ),
    ];
  }
}