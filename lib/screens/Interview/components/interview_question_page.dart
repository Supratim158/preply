import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:preply/screens/Interview/components/interview_app_bar.dart';
import 'package:preply/screens/Interview/components/participant_card.dart';
import 'package:preply/screens/Interview/components/question_card.dart';
import 'package:preply/screens/Interview/components/record_button_panel.dart';
import 'package:preply/screens/Interview/components/submit_interview_dialog.dart';
import 'package:preply/screens/Interview/result/interview_details_page.dart';
import 'package:preply/screens/Interview/result/interview_result.dart';
import 'package:preply/services/interview_service.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_bg.dart';
import 'package:record/record.dart';

class InterviewQuestionPage extends StatefulWidget {
  final String? interviewId;
  final String jobRole;
  final String? initialQuestion;
  final int initialQuestionNumber;
  final int totalQuestions;
  final List<String> questions;

  /// Called after each answer is recorded (optional/fallback).
  final Future<void> Function(String audioPath, int questionIndex)?
      onAnswerRecorded;

  /// Called when the user taps "Submit & get details". Return the analysis
  /// from your backend. If null, the page fetches it from backend.
  final Future<InterviewResult> Function()? onSubmitInterview;

  const InterviewQuestionPage({
    super.key,
    this.interviewId,
    required this.jobRole,
    this.initialQuestion,
    this.initialQuestionNumber = 1,
    this.totalQuestions = 10,
    this.questions = const [],
    this.onAnswerRecorded,
    this.onSubmitInterview,
  });

  @override
  State<InterviewQuestionPage> createState() => _InterviewQuestionPageState();
}

class _InterviewQuestionPageState extends State<InterviewQuestionPage> {
  static const int _barCount = 28;

  final AudioRecorder _recorder = AudioRecorder();
  final FlutterTts _tts = FlutterTts();

  Timer? _timer;
  StreamSubscription<Amplitude>? _ampSub;
  DateTime? _recordStart;

  late int _questionIndex;
  late String _currentQuestion;
  late int _totalQuestions;
  InterviewResult? _evaluatedResult;

  int _seconds = 0;
  bool _isRecording = false;
  bool _isSending = false;
  bool _isSpeaking = false;
  String? _recordingPath;
  String? _errorMessage;
  List<double> _levels = List.filled(_barCount, 0.0);

  int get _recordingSeconds => _recordStart == null
      ? 0
      : DateTime.now().difference(_recordStart!).inSeconds;

  @override
  void initState() {
    super.initState();
    _questionIndex = (widget.initialQuestionNumber - 1).clamp(0, 9);
    _totalQuestions = widget.totalQuestions;

    if (widget.initialQuestion != null && widget.initialQuestion!.isNotEmpty) {
      _currentQuestion = widget.initialQuestion!;
    } else if (widget.questions.isNotEmpty) {
      _currentQuestion = widget.questions[
          _questionIndex.clamp(0, widget.questions.length - 1)];
      _totalQuestions = widget.questions.length;
    } else {
      _currentQuestion = 'Tell me about yourself and your background.';
    }

    _startTimer();
    _initAndSpeak();
  }

  // Wait for TTS setup to finish BEFORE speaking, so the first question
  // triggers the glow just like the others.
  Future<void> _initAndSpeak() async {
    await _configureTts();
    if (!mounted) return;
    await _speakQuestion();
  }

  // ---------------- Question timer ----------------

  void _startTimer() {
    _timer?.cancel();
    _seconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  // ---------------- TTS ----------------

  Future<void> _configureTts() async {
    _tts.setStartHandler(() {
      if (mounted) setState(() => _isSpeaking = true);
    });
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _tts.setErrorHandler((_) {
      if (mounted) setState(() => _isSpeaking = false);
    });

    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.46);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
  }

  Future<void> _speakQuestion() async {
    if (_currentQuestion.isEmpty) return;
    await _tts.stop();
    if (!mounted) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final isTtsEnabled = prefs.getBool('audio_tts_coach_enabled') ?? true;
      if (!isTtsEnabled) {
        if (mounted) setState(() => _isSpeaking = false);
        return;
      }
    } catch (_) {}

    setState(() => _isSpeaking = true);
    await _tts.speak('Question ${_questionIndex + 1}. $_currentQuestion');
  }

  // ---------------- Recording ----------------

  Future<void> _startRecording() async {
    if (_isRecording || _isSending || _isSpeaking) return;
    setState(() => _errorMessage = null);

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (mounted) {
          setState(() => _errorMessage =
              'Microphone permission is required to record your answer.');
        }
        return;
      }

      final path =
          '${Directory.systemTemp.path}/preply_answer_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );

      if (!mounted) return;

      _recordStart = DateTime.now();
      _levels = List.filled(_barCount, 0.0);
      _ampSub?.cancel();
      _ampSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 100))
          .listen((amp) {
        final level = ((amp.current + 50) / 50).clamp(0.0, 1.0);
        if (!mounted) return;
        setState(() {
          _levels = [..._levels.skip(1), level];
        });
      });

      setState(() {
        _recordingPath = path;
        _isRecording = true;
        _isSpeaking = false;
      });
      await _tts.stop();
    } catch (e) {
      if (mounted) {
        setState(() =>
            _errorMessage = 'Could not start recording. Please try again.');
      }
    }
  }

  Future<void> _sendRecording() async {
    if (!_isRecording || _isSending) return;

    final start = _recordStart ??
        DateTime.now().subtract(Duration(seconds: _seconds));
    final end = DateTime.now();

    setState(() {
      _isSending = true;
      _errorMessage = null;
    });

    try {
      await _ampSub?.cancel();
      _ampSub = null;
      _recordStart = null;

      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _levels = List.filled(_barCount, 0.0);
      });

      final audioPath = path ?? _recordingPath;
      if (audioPath == null || !File(audioPath).existsSync()) {
        setState(() =>
            _errorMessage = 'Recording was not saved. Please record again.');
        return;
      }

      // Submit to backend
      if (widget.interviewId != null && widget.interviewId!.isNotEmpty) {
        final response = await InterviewService.submitAnswer(
          interviewId: widget.interviewId!,
          audioPath: audioPath,
          recordingStartedAt: start,
          recordingEndedAt: end,
        );

        if (!mounted) return;

        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          if (data['completed'] == true) {
            _evaluatedResult = InterviewResult.fromJson(data);
            await _finishInterview();
            return;
          } else if (data['nextQuestion'] != null) {
            final nextQ = data['nextQuestion'] as Map<String, dynamic>;
            final nextNum = (nextQ['questionNumber'] as num?)?.toInt() ??
                (_questionIndex + 2);
            final nextText = nextQ['question']?.toString() ?? '';

            setState(() {
              _questionIndex = nextNum - 1;
              _currentQuestion = nextText;
              _recordingPath = null;
              _errorMessage = null;
            });
            _startTimer();
            await _speakQuestion();
            return;
          }
        }
      }

      // Fallback if no interviewId
      if (widget.onAnswerRecorded != null) {
        await widget.onAnswerRecorded!(audioPath, _questionIndex);
      }
      if (mounted) await _advance();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRecording = false;
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  // ---------------- Flow ----------------

  Future<void> _advance() async {
    if (_questionIndex < widget.questions.length - 1) {
      setState(() {
        _questionIndex++;
        _currentQuestion = widget.questions[_questionIndex];
        _recordingPath = null;
        _errorMessage = null;
      });
      _startTimer();
      await _speakQuestion();
    } else {
      await _finishInterview();
    }
  }

  Future<void> _finishInterview() async {
    _timer?.cancel();
    await _tts.stop();
    if (!mounted) return;
    setState(() => _isSpeaking = false);

    InterviewResult? result = _evaluatedResult;

    if (result == null) {
      result = await showDialog<InterviewResult>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.6),
        builder: (_) => SubmitInterviewDialog(
          onSubmit: widget.onSubmitInterview ??
              () async {
                if (widget.interviewId != null) {
                  final res = await InterviewService.getInterviewResult(
                      widget.interviewId!);
                  return InterviewResult.fromJson(res);
                }
                return InterviewResult.sample();
              },
        ),
      );
    }

    if (result != null && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => InterviewDetailsPage(
            result: result!,
            jobRole: widget.jobRole,
          ),
        ),
      );
    }
  }

  Future<void> _confirmEndInterview() async {
    final end = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.dialogBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        title: const Text(
          'End interview?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Your progress will be lost.',
          style: TextStyle(color: AppColors.mutedGold),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Continue',
              style: TextStyle(color: AppColors.gold),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'End',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );

    if (end == true) {
      await _ampSub?.cancel();
      _ampSub = null;
      if (_isRecording) await _recorder.stop();
      await _tts.stop();
      if (widget.interviewId != null) {
        InterviewService.cancelInterview(widget.interviewId!).catchError((_) {});
      }
      if (mounted) Navigator.of(context).maybePop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ampSub?.cancel();
    _tts.stop();
    _recorder.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.interviewBlack,
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              InterviewAppBar(onEndInterview: _confirmEndInterview),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ParticipantCard(
                              label: 'AI INTERVIEWER',
                              isActive: _isSpeaking,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ParticipantCard(
                              label: 'YOU',
                              isActive: _isRecording,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      QuestionCard(
                        questionNumber: _questionIndex + 1,
                        totalQuestions: _totalQuestions,
                        seconds: _seconds,
                        question: _currentQuestion,
                      ),
                      const SizedBox(height: 14),
                      RecordButtonPanel(
                        isRecording: _isRecording,
                        isSending: _isSending,
                        enabled: _currentQuestion.isNotEmpty && !_isSpeaking,
                        levels: _levels,
                        recordingSeconds: _recordingSeconds,
                        onRecord: _startRecording,
                        onSend: _sendRecording,
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.redError,
                            fontSize: 12,
                          ),
                        ),
                      ],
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
}
