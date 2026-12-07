import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_resume_message.dart';
import '../models/ai_resume_question.dart';
import '../models/ai_resume_session.dart';
import '../models/ats_comparison.dart';
import '../models/optimized_resume.dart';
import '../services/ai_resume_service.dart';
import '../../../services/ats_service.dart';

enum AiResumeStatus {
  initial,
  loadingInterview,
  ready,
  submittingAnswer,
  completedInterview,
  generatingResume,
  generationSuccess,
  noImprovement,
  error,
}

enum DownloadStatus {
  idle,
  downloading,
  completed,
  error,
}

class AiResumeController extends ChangeNotifier {
  final String sessionId;
  String jobRole;
  final int originalAtsScore;

  String _activeSessionId;
  String get activeSessionId => _activeSessionId;

  AiResumeController({
    required this.sessionId,
    required this.jobRole,
    required this.originalAtsScore,
  }) : _activeSessionId = sessionId;

  static const String _prefPrefix = 'ai_resume_session_';

  AiResumeStatus _status = AiResumeStatus.initial;
  AiResumeStatus get status => _status;

  final List<AiResumeMessage> _messages = [];
  List<AiResumeMessage> get messages => List.unmodifiable(_messages);

  AiResumeQuestion? _currentQuestion;
  AiResumeQuestion? get currentQuestion => _currentQuestion;

  int _currentQuestionNumber = 1;
  int get currentQuestionNumber => _currentQuestionNumber;

  int _totalQuestions = 7;
  int get totalQuestions => _totalQuestions;

  double _progress = 0.0;
  double get progress => _progress;

  bool _isCompleted = false;
  bool get isCompleted => _isCompleted;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isGenerating = false;
  bool get isGenerating => _isGenerating;

  AtsComparison? _atsComparison;
  AtsComparison? get atsComparison => _atsComparison;

  OptimizedResume? _optimizedResume;
  OptimizedResume? get optimizedResume => _optimizedResume;

  bool _hasNoImprovement = false;
  bool get hasNoImprovement => _hasNoImprovement;

  String? _noImprovementMessage;
  String? get noImprovementMessage => _noImprovementMessage;

  DownloadStatus _downloadStatus = DownloadStatus.idle;
  DownloadStatus get downloadStatus => _downloadStatus;

  double _downloadProgress = 0.0;
  double get downloadProgress => _downloadProgress;

  String? _downloadedFilePath;
  String? get downloadedFilePath => _downloadedFilePath;

  String? _downloadErrorMessage;
  String? get downloadErrorMessage => _downloadErrorMessage;

  bool get isLoading =>
      _status == AiResumeStatus.loadingInterview ||
      _status == AiResumeStatus.submittingAnswer;

  bool get canSendAnswer =>
      _status == AiResumeStatus.ready &&
      !_isCompleted &&
      !_isGenerating &&
      !isLoading;

  bool _isDisposed = false;
  bool get isDisposed => _isDisposed;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Initialize session: check local persistence or backend for existing state
  Future<void> initialize() async {
    _status = AiResumeStatus.loadingInterview;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Check local session cache
      final restored = await _loadPersistedSession();

      if (restored != null) {
        if (restored.optimizedResume != null) {
          _status = restored.isImproved
              ? AiResumeStatus.generationSuccess
              : AiResumeStatus.noImprovement;
          notifyListeners();
          return;
        }

        if (restored.isCompleted) {
          _status = AiResumeStatus.completedInterview;
          notifyListeners();
          return;
        }
      }

      // 2. Resolve ATS resume ID if passed ID is not a 24-hex Mongo ObjectId
      final isMongoId = RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(_activeSessionId);
      if (!isMongoId) {
        try {
          final latest = await AtsService.getLatestScore();
          final resolvedId = (latest['_id'] ?? latest['resumeId'])?.toString();
          if (resolvedId != null &&
              RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(resolvedId)) {
            _activeSessionId = resolvedId;
          }
        } catch (e) {
          debugPrint('Could not fetch latest ATS score for ID resolution: $e');
        }
      }

      // 3. Check if _activeSessionId is ALREADY an active AIResumeSession
      bool sessionAlreadyExists = false;
      Map<String, dynamic>? backendState;
      try {
        backendState = await AiResumeService.getInterviewState(_activeSessionId);
        sessionAlreadyExists = true;
      } catch (_) {
        // Not an active AIResumeSession yet (e.g. it is an ATSResume ID)
        sessionAlreadyExists = false;
      }

      // If active AI session exists with prior interview messages, restore it directly
      if (sessionAlreadyExists && backendState != null && backendState.isNotEmpty) {
        if (backendState['messages'] is List &&
            (backendState['messages'] as List).isNotEmpty) {
          _applyBackendState(backendState);
          _status = _isCompleted
              ? AiResumeStatus.completedInterview
              : AiResumeStatus.ready;
          _persistSession();
          notifyListeners();
          return;
        }
      }

      // 4. If session does not exist yet as an AIResumeSession, initialize it from ATS resume
      if (!sessionAlreadyExists) {
        final initData = await AiResumeService.initializeOptimizationSession(
          atsResumeId: _activeSessionId,
          targetRole: jobRole,
        );
        if (initData['sessionId'] != null) {
          _activeSessionId = initData['sessionId'].toString();
        }
      }

      // 5. Start interview: POST /api/ai-resume/interview/start/:sessionId
      final startData = await AiResumeService.startInterview(_activeSessionId);
      _applyStartData(startData);
      _status = AiResumeStatus.ready;
      _persistSession();
      notifyListeners();
    } catch (e) {
      _status = AiResumeStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  void _applyStartData(Map<String, dynamic> data) {
    _messages.clear();

    // Welcome message if present
    final welcomeMsg = data['message']?.toString() ??
        data['greeting']?.toString() ??
        "Welcome! I'll help you create a resume tailored to your target job role of $jobRole.";

    _messages.add(
      AiResumeMessage(
        id: 'msg_welcome_${DateTime.now().millisecondsSinceEpoch}',
        text: welcomeMsg,
        isUser: false,
        time: DateTime.now(),
      ),
    );

    // Initial question extraction (handles both Map {question:...} and String)
    String? questionText;
    int? questionId;
    String? category;

    if (data['currentQuestion'] is Map) {
      final qMap = Map<String, dynamic>.from(data['currentQuestion'] as Map);
      questionText = qMap['question']?.toString() ?? qMap['text']?.toString();
      questionId = (qMap['id'] as num?)?.toInt();
      category = qMap['category']?.toString();
    } else if (data['currentQuestion'] is String) {
      questionText = data['currentQuestion'].toString();
    } else if (data['question'] != null) {
      questionText = data['question'].toString();
    } else if (data['questions'] is List &&
        (data['questions'] as List).isNotEmpty) {
      final first = (data['questions'] as List).first;
      if (first is Map) {
        questionText = first['question']?.toString();
        questionId = (first['id'] as num?)?.toInt();
        category = first['category']?.toString();
      } else {
        questionText = first.toString();
      }
    }

    // Progress extraction
    if (data['progress'] is Map) {
      final pMap = Map<String, dynamic>.from(data['progress'] as Map);
      _currentQuestionNumber = (pMap['current'] as num?)?.toInt() ??
          (pMap['currentQuestionNumber'] as num?)?.toInt() ??
          1;
      _totalQuestions = (pMap['total'] as num?)?.toInt() ??
          (pMap['totalQuestions'] as num?)?.toInt() ??
          7;
      _isCompleted = pMap['isCompleted'] == true;
    } else {
      _currentQuestionNumber =
          (data['currentQuestion'] as num?)?.toInt() ??
              (data['questionNumber'] as num?)?.toInt() ??
              1;
      _totalQuestions = (data['totalQuestions'] as num?)?.toInt() ??
          (data['total'] as num?)?.toInt() ??
          7;
      _isCompleted = data['completed'] == true || data['isCompleted'] == true;
    }

    final rawProgress = (data['progress'] is num)
        ? (data['progress'] as num).toDouble()
        : (_totalQuestions > 0
            ? ((_currentQuestionNumber - 1) / _totalQuestions * 100)
            : 0.0);
    _progress = (rawProgress / 100).clamp(0.0, 1.0);

    if (questionText != null &&
        questionText.isNotEmpty &&
        questionText != welcomeMsg) {
      _messages.add(
        AiResumeMessage(
          id: 'msg_q_${DateTime.now().millisecondsSinceEpoch}',
          text: questionText,
          isUser: false,
          time: DateTime.now(),
          isQuestion: true,
          questionNumber: _currentQuestionNumber,
        ),
      );
    }

    _currentQuestion = AiResumeQuestion(
      id: questionId?.toString() ?? 'q_$_currentQuestionNumber',
      text: questionText ?? welcomeMsg,
      questionNumber: _currentQuestionNumber,
      totalQuestions: _totalQuestions,
      category: category,
    );
  }

  void _applyBackendState(Map<String, dynamic> state) {
    _messages.clear();

    final rawMessages = state['messages'] as List? ?? [];
    for (final m in rawMessages) {
      if (m is Map) {
        _messages.add(AiResumeMessage.fromJson(Map<String, dynamic>.from(m)));
      }
    }

    _isCompleted = state['completed'] == true || state['isCompleted'] == true;
    _currentQuestionNumber = (state['currentQuestion'] as num?)?.toInt() ??
        (state['questionNumber'] as num?)?.toInt() ??
        1;
    _totalQuestions = (state['totalQuestions'] as num?)?.toInt() ??
        (state['total'] as num?)?.toInt() ??
        7;

    final progressVal = (state['progress'] as num?)?.toDouble() ??
        ((_currentQuestionNumber - 1) / _totalQuestions * 100);
    _progress = (progressVal / 100).clamp(0.0, 1.0);

    final currentQ = state['question']?.toString() ??
        state['currentQuestionText']?.toString();
    if (currentQ != null && currentQ.isNotEmpty) {
      _currentQuestion = AiResumeQuestion(
        id: 'q_$_currentQuestionNumber',
        text: currentQ,
        questionNumber: _currentQuestionNumber,
        totalQuestions: _totalQuestions,
      );
    }
  }

  /// Submit user's answer: POST /api/ai-resume/interview/answer/:sessionId
  Future<void> submitAnswer(String answerText) async {
    final trimmed = answerText.trim();
    if (trimmed.isEmpty || !canSendAnswer) return;

    // Add user message to UI immediately
    final userMsg = AiResumeMessage(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
      time: DateTime.now(),
    );
    _messages.add(userMsg);
    _status = AiResumeStatus.submittingAnswer;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await AiResumeService.submitAnswer(
        sessionId: _activeSessionId,
        answer: trimmed,
      );

      // Handle backend response data
      final responseData =
          res['data'] is Map ? Map<String, dynamic>.from(res['data'] as Map) : res;

      // Extract next question
      String? nextQuestionText;
      int? nextQId;
      String? nextCategory;

      if (responseData['nextQuestion'] is Map) {
        final nq = Map<String, dynamic>.from(responseData['nextQuestion'] as Map);
        nextQuestionText = nq['question']?.toString();
        nextQId = (nq['id'] as num?)?.toInt();
        nextCategory = nq['category']?.toString();
      } else if (responseData['nextQuestion'] is String) {
        nextQuestionText = responseData['nextQuestion'].toString();
      } else if (responseData['question'] != null) {
        nextQuestionText = responseData['question'].toString();
      }

      // Extract progress & completion
      bool completed = responseData['isCompleted'] == true ||
          responseData['completed'] == true;

      if (responseData['progress'] is Map) {
        final p = Map<String, dynamic>.from(responseData['progress'] as Map);
        _currentQuestionNumber = (p['currentQuestionNumber'] as num?)?.toInt() ??
            (p['current'] as num?)?.toInt() ??
            (_currentQuestionNumber + 1);
        _totalQuestions = (p['totalQuestions'] as num?)?.toInt() ??
            (p['total'] as num?)?.toInt() ??
            _totalQuestions;
        if (p['isCompleted'] == true) completed = true;
      } else {
        _totalQuestions = (responseData['totalQuestions'] as num?)?.toInt() ??
            (responseData['total'] as num?)?.toInt() ??
            _totalQuestions;
        _currentQuestionNumber =
            (responseData['currentQuestion'] as num?)?.toInt() ??
                (responseData['questionNumber'] as num?)?.toInt() ??
                (_currentQuestionNumber + 1);
      }

      _progress = completed
          ? 1.0
          : (_totalQuestions > 0
              ? ((_currentQuestionNumber - 1) / _totalQuestions)
              : 0.0).clamp(0.0, 1.0);

      // Follow-up message or transition text if any
      final messageText = responseData['message']?.toString();
      if (messageText != null &&
          messageText.isNotEmpty &&
          messageText != 'Answer submitted successfully' &&
          !messageText.contains('Interview completed') &&
          !messageText.contains('Ready to generate')) {
        _messages.add(
          AiResumeMessage(
            id: 'ai_msg_${DateTime.now().millisecondsSinceEpoch}',
            text: messageText,
            isUser: false,
            time: DateTime.now(),
          ),
        );
      }

      // Add the next question
      if (nextQuestionText != null && nextQuestionText.isNotEmpty && !completed) {
        _messages.add(
          AiResumeMessage(
            id: 'ai_q_${DateTime.now().millisecondsSinceEpoch}',
            text: nextQuestionText,
            isUser: false,
            time: DateTime.now(),
            isQuestion: true,
            questionNumber: _currentQuestionNumber,
          ),
        );

        _currentQuestion = AiResumeQuestion(
          id: nextQId?.toString() ?? 'q_$_currentQuestionNumber',
          text: nextQuestionText,
          questionNumber: _currentQuestionNumber,
          totalQuestions: _totalQuestions,
          category: nextCategory,
        );
      }

      if (completed) {
        _isCompleted = true;
        _progress = 1.0;
        _status = AiResumeStatus.completedInterview;
      } else {
        _status = AiResumeStatus.ready;
      }

      _persistSession();
      notifyListeners();
    } catch (e) {
      _status = AiResumeStatus.ready;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  /// Trigger generation of optimized resume: POST /api/ai-resume/generate/:sessionId
  Future<void> generateOptimizedResume() async {
    if (_isGenerating) return;

    _isGenerating = true;
    _status = AiResumeStatus.generatingResume;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await AiResumeService.generateOptimizedResume(_activeSessionId);

      // Check no improvement scenario
      final isImproved = res['improved'] != false &&
          res['status'] != 'no_improvement' &&
          (res['data'] is Map ? res['data']['improved'] != false : true);

      if (!isImproved) {
        _hasNoImprovement = true;
        _noImprovementMessage = res['message']?.toString() ??
            "Your original resume currently has a better ATS score. We couldn't generate a version that improves it further.";

        final bestScore = (res['bestAttemptedScore'] as num?)?.toInt() ??
            (res['attemptedScore'] as num?)?.toInt() ??
            originalAtsScore;

        _atsComparison = AtsComparison(
          originalScore: originalAtsScore,
          optimizedScore: bestScore,
        );

        _status = AiResumeStatus.noImprovement;
        _isGenerating = false;
        _persistSession();
        notifyListeners();
        return;
      }

      // Successful improvement
      _hasNoImprovement = false;

      // Extract comparison data
      Map<String, dynamic> compMap = res;
      if (res['data'] is Map) {
        compMap = Map<String, dynamic>.from(res['data'] as Map);
      }
      if (compMap['atsComparison'] is Map) {
        final subMap = Map<String, dynamic>.from(compMap['atsComparison'] as Map);
        compMap.addAll(subMap);
      }

      final origScore = (compMap['originalScore'] as num?)?.toInt() ??
          (compMap['previousScore'] as num?)?.toInt() ??
          (compMap['originalATSScore'] as num?)?.toInt() ??
          originalAtsScore;

      final optScore = (compMap['optimizedScore'] as num?)?.toInt() ??
          (compMap['newScore'] as num?)?.toInt() ??
          (compMap['optimizedATSScore'] as num?)?.toInt() ??
          (compMap['atsScore'] as num?)?.toInt() ??
          (originalAtsScore + 15);

      _atsComparison = AtsComparison.fromJson({
        ...compMap,
        'originalScore': origScore,
        'optimizedScore': optScore,
      });

      // Ensure pdfInfo is associated with resume payload
      final Map<String, dynamic> resumePayload = Map<String, dynamic>.from(res);
      if (res['data'] is Map) {
        final dMap = Map<String, dynamic>.from(res['data'] as Map);
        if (dMap['pdf'] != null && dMap['resume'] is Map) {
          (dMap['resume'] as Map)['pdf'] = dMap['pdf'];
          (dMap['resume'] as Map)['pdfInfo'] = dMap['pdf'];
        }
        resumePayload['data'] = dMap;
      }

      // Extract resume document
      _optimizedResume = OptimizedResume.fromJson(resumePayload);

      _status = AiResumeStatus.generationSuccess;
      _isGenerating = false;
      _persistSession();
      notifyListeners();
    } catch (e) {
      _isGenerating = false;
      _status = AiResumeStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  /// Download the generated PDF
  Future<void> downloadPdf() async {
    if (_downloadStatus == DownloadStatus.downloading) return;

    _downloadStatus = DownloadStatus.downloading;
    _downloadProgress = 0.0;
    _downloadErrorMessage = null;
    notifyListeners();

    try {
      final name = _optimizedResume?.personalDetails.name.isNotEmpty == true
          ? _optimizedResume!.personalDetails.name.replaceAll(' ', '_')
          : 'Candidate';
      final role = jobRole.replaceAll(' ', '_');
      final fileName = '${name}_${role}_Resume.pdf';

      final explicitUrl = _optimizedResume?.pdfInfo.downloadUrl;
      final cloudUrl = _optimizedResume?.pdfInfo.cloudUrl;

      final savedPath = await AiResumeService.downloadResumePdf(
        sessionId: _activeSessionId,
        explicitUrl: explicitUrl,
        cloudUrl: cloudUrl,
        targetFileName: fileName,
        onProgress: (received, total) {
          if (total > 0) {
            _downloadProgress = (received / total).clamp(0.0, 1.0);
            notifyListeners();
          }
        },
      );

      _downloadedFilePath = savedPath;
      _downloadStatus = DownloadStatus.completed;
      notifyListeners();

      // Automatically trigger native OS save/share sheet so the user can save to Files or Google Drive
      try {
        final xfile = XFile(savedPath);
        await Share.shareXFiles(
          [xfile],
          text: 'Optimized Resume for $jobRole',
          subject: '$jobRole Resume',
        );
      } catch (shareErr) {
        debugPrint('Auto-share on download error: $shareErr');
      }
    } catch (e) {
      _downloadStatus = DownloadStatus.error;
      _downloadErrorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  /// Share the downloaded or downloaded-on-demand PDF
  Future<void> sharePdf() async {
    try {
      String? filePath = _downloadedFilePath;
      if (filePath == null || !File(filePath).existsSync()) {
        await downloadPdf();
        filePath = _downloadedFilePath;
      }

      if (filePath != null && File(filePath).existsSync()) {
        final xfile = XFile(filePath);
        await Share.shareXFiles(
          [xfile],
          text: 'Optimized Resume for $jobRole',
          subject: '$jobRole Resume',
        );
      } else {
        throw Exception('Resume file is not ready to share.');
      }
    } catch (e) {
      _downloadErrorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  // --- Session Persistence ---

  /// Load session directly from backend GET /api/ai-resume/session/:sessionId
  Future<void> loadSessionDetails([String? targetSessionId]) async {
    final id = targetSessionId ?? _activeSessionId;
    _status = AiResumeStatus.generatingResume;
    _errorMessage = null;
    notifyListeners();

    try {
      final details = await AiResumeService.getSessionDetails(id);
      _activeSessionId = id;
      if (details['jobRole'] != null) {
        jobRole = details['jobRole'].toString();
      }

      final isImproved = details['optimization']?['improved'] == true ||
          (details['resume'] != null);

      if (!isImproved) {
        _hasNoImprovement = true;
        final orig =
            (details['atsComparison']?['originalScore'] as num?)?.toInt() ??
                originalAtsScore;
        final opt =
            (details['atsComparison']?['optimizedScore'] as num?)?.toInt() ??
                orig;
        _atsComparison = AtsComparison(
          originalScore: orig,
          optimizedScore: opt,
        );
        _status = AiResumeStatus.noImprovement;
        notifyListeners();
        return;
      }

      _hasNoImprovement = false;
      if (details['atsComparison'] is Map) {
        _atsComparison = AtsComparison.fromJson(
          Map<String, dynamic>.from(details['atsComparison'] as Map),
        );
      }

      final resumeData = details['resume'] is Map
          ? Map<String, dynamic>.from(details['resume'] as Map)
          : <String, dynamic>{};
      if (details['pdf'] != null) {
        resumeData['pdf'] = details['pdf'];
        resumeData['pdfInfo'] = details['pdf'];
      }

      _optimizedResume = OptimizedResume.fromJson({
        'data': {
          'resume': resumeData,
          'pdf': details['pdf'],
        },
        'resume': resumeData,
        'pdf': details['pdf'],
      });

      _status = AiResumeStatus.generationSuccess;
      notifyListeners();
    } catch (e) {
      _status = AiResumeStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> _persistSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final session = AiResumeSession(
        sessionId: _activeSessionId,
        targetRole: jobRole,
        originalAtsScore: originalAtsScore,
        currentQuestionIndex: _currentQuestionNumber,
        totalQuestions: _totalQuestions,
        progress: _progress,
        isCompleted: _isCompleted,
        isImproved: !_hasNoImprovement,
        status: _status.name,
        messages: _messages,
        atsComparison: _atsComparison,
        optimizedResume: _optimizedResume,
        lastUpdated: DateTime.now(),
      );

      await prefs.setString('$_prefPrefix$_activeSessionId', jsonEncode(session.toJson()));
      await prefs.setString('ai_resume_last_session_id', _activeSessionId);
    } catch (e) {
      debugPrint('Failed to persist session: $e');
    }
  }

  Future<AiResumeSession?> _loadPersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString('$_prefPrefix$_activeSessionId') ??
          prefs.getString('$_prefPrefix$sessionId');
      if (str == null || str.isEmpty) return null;

      final map = jsonDecode(str);
      if (map is Map<String, dynamic>) {
        final session = AiResumeSession.fromJson(map);

        _activeSessionId = session.sessionId.isNotEmpty ? session.sessionId : _activeSessionId;
        _currentQuestionNumber = session.currentQuestionIndex;
        _totalQuestions = session.totalQuestions;
        _progress = session.progress;
        _isCompleted = session.isCompleted;
        _messages
          ..clear()
          ..addAll(session.messages);
        _atsComparison = session.atsComparison;
        _optimizedResume = session.optimizedResume;
        _hasNoImprovement = !session.isImproved;

        return session;
      }
    } catch (e) {
      debugPrint('Failed to load persisted session: $e');
    }
    return null;
  }

  static Future<String?> getLastSessionId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('ai_resume_last_session_id');
    } catch (_) {
      return null;
    }
  }
}
