import 'ai_resume_message.dart';
import 'ats_comparison.dart';
import 'optimized_resume.dart';

class AiResumeSession {
  final String sessionId;
  final String targetRole;
  final int originalAtsScore;
  final int currentQuestionIndex;
  final int totalQuestions;
  final double progress;
  final bool isCompleted;
  final bool isImproved;
  final String status;
  final List<AiResumeMessage> messages;
  final AtsComparison? atsComparison;
  final OptimizedResume? optimizedResume;
  final DateTime lastUpdated;

  const AiResumeSession({
    required this.sessionId,
    required this.targetRole,
    required this.originalAtsScore,
    this.currentQuestionIndex = 1,
    this.totalQuestions = 7,
    this.progress = 0.0,
    this.isCompleted = false,
    this.isImproved = true,
    this.status = 'in_progress',
    this.messages = const [],
    this.atsComparison,
    this.optimizedResume,
    required this.lastUpdated,
  });

  AiResumeSession copyWith({
    String? sessionId,
    String? targetRole,
    int? originalAtsScore,
    int? currentQuestionIndex,
    int? totalQuestions,
    double? progress,
    bool? isCompleted,
    bool? isImproved,
    String? status,
    List<AiResumeMessage>? messages,
    AtsComparison? atsComparison,
    OptimizedResume? optimizedResume,
    DateTime? lastUpdated,
  }) {
    return AiResumeSession(
      sessionId: sessionId ?? this.sessionId,
      targetRole: targetRole ?? this.targetRole,
      originalAtsScore: originalAtsScore ?? this.originalAtsScore,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      progress: progress ?? this.progress,
      isCompleted: isCompleted ?? this.isCompleted,
      isImproved: isImproved ?? this.isImproved,
      status: status ?? this.status,
      messages: messages ?? this.messages,
      atsComparison: atsComparison ?? this.atsComparison,
      optimizedResume: optimizedResume ?? this.optimizedResume,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() => {
        'sessionId': sessionId,
        'targetRole': targetRole,
        'originalAtsScore': originalAtsScore,
        'currentQuestionIndex': currentQuestionIndex,
        'totalQuestions': totalQuestions,
        'progress': progress,
        'isCompleted': isCompleted,
        'isImproved': isImproved,
        'status': status,
        'messages': messages.map((m) => m.toJson()).toList(),
        if (atsComparison != null) 'atsComparison': atsComparison!.toJson(),
        if (optimizedResume != null) 'optimizedResume': optimizedResume!.toJson(),
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory AiResumeSession.fromJson(Map<String, dynamic> json) {
    return AiResumeSession(
      sessionId: json['sessionId']?.toString() ?? '',
      targetRole: json['targetRole']?.toString() ?? '',
      originalAtsScore: (json['originalAtsScore'] as num?)?.toInt() ?? 0,
      currentQuestionIndex: (json['currentQuestionIndex'] as num?)?.toInt() ?? 1,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 7,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      isCompleted: json['isCompleted'] == true,
      isImproved: json['isImproved'] != false,
      status: json['status']?.toString() ?? 'in_progress',
      messages: (json['messages'] as List?)
              ?.whereType<Map>()
              .map((e) =>
                  AiResumeMessage.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      atsComparison: json['atsComparison'] is Map
          ? AtsComparison.fromJson(
              Map<String, dynamic>.from(json['atsComparison'] as Map))
          : null,
      optimizedResume: json['optimizedResume'] is Map
          ? OptimizedResume.fromJson(
              Map<String, dynamic>.from(json['optimizedResume'] as Map))
          : null,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'].toString())?.toLocal() ??
              DateTime.now()
          : DateTime.now(),
    );
  }
}
