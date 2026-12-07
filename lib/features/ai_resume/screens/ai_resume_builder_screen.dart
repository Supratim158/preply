import 'package:flutter/material.dart';
import '../../../screens/home/chatbot/components/chat_typing_bubble.dart';
import '../../../screens/resume/components/glass_card.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/animated_bg.dart';
import '../controllers/ai_resume_controller.dart';
import '../widgets/ai_resume_chat_bubble.dart';
import '../widgets/ai_resume_chat_input.dart';
import '../widgets/ai_resume_progress.dart';
import 'ai_resume_processing_screen.dart';
import 'ai_resume_result_screen.dart';

class AiResumeBuilderScreen extends StatefulWidget {
  final String sessionId;
  final String jobRole;
  final int originalScore;

  const AiResumeBuilderScreen({
    super.key,
    required this.sessionId,
    required this.jobRole,
    required this.originalScore,
  });

  @override
  State<AiResumeBuilderScreen> createState() => _AiResumeBuilderScreenState();
}

class _AiResumeBuilderScreenState extends State<AiResumeBuilderScreen> {
  late final AiResumeController _controller;
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode();
  bool _hasText = false;
  bool _navigatedToNext = false;

  @override
  void initState() {
    super.initState();
    _controller = AiResumeController(
      sessionId: widget.sessionId,
      jobRole: widget.jobRole,
      originalAtsScore: widget.originalScore,
    );

    _input.addListener(() {
      final has = _input.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });

    _controller.addListener(_onControllerUpdate);
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    if (!_navigatedToNext) {
      _controller.dispose();
    }
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (!mounted) return;

    // Auto-scroll when new messages arrive
    _scrollToBottom();

    // Show error snackbar if error occurs
    if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_controller.errorMessage!),
          backgroundColor: AtsColors.warn,
        ),
      );
    }

    // Auto-transition to processing screen or result screen when completed
    if (!_navigatedToNext) {
      if (_controller.status == AiResumeStatus.generationSuccess ||
          _controller.status == AiResumeStatus.noImprovement) {
        _navigatedToNext = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => AiResumeResultScreen(
                controller: _controller,
              ),
            ),
          );
        });
      } else if (_controller.status == AiResumeStatus.completedInterview) {
        _navigatedToNext = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => AiResumeProcessingScreen(
                controller: _controller,
              ),
            ),
          );
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _handleSend() {
    final text = _input.text.trim();
    if (text.isEmpty || !_controller.canSendAnswer) return;
    _input.clear();
    _controller.submitAnswer(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context),
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  return AiResumeProgressIndicator(
                    currentQuestion: _controller.currentQuestionNumber,
                    totalQuestions: _controller.totalQuestions,
                    progress: _controller.progress,
                  );
                },
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => _buildChatBody(),
                ),
              ),
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => _buildBottomArea(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: context.isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.black.withOpacity(0.06),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded,
                size: 20, color: context.textPrimary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'AI Resume Assistant',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF22C55E),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Tailored for ${widget.jobRole}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBody() {
    if (_controller.status == AiResumeStatus.loadingInterview &&
        _controller.messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: context.goldColor),
            const SizedBox(height: 16),
            Text(
              'Preparing your personalized interview...',
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (_controller.status == AiResumeStatus.error &&
        _controller.messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AtsColors.warn, size: 44),
              const SizedBox(height: 12),
              Text(
                _controller.errorMessage ?? 'Unable to connect to interview service.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.textPrimary, fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _controller.initialize,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.goldColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final isTyping = _controller.status == AiResumeStatus.submittingAnswer;

    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: _controller.messages.length + (isTyping ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == _controller.messages.length) {
          return const ChatTypingBubble();
        }
        final message = _controller.messages[i];
        return AiResumeChatBubble(message: message);
      },
    );
  }

  Widget _buildBottomArea() {
    if (_controller.isCompleted) {
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: context.isDark
              ? const Color(0xFF131926).withOpacity(0.9)
              : Colors.white.withOpacity(0.9),
          border: Border(
            top: BorderSide(
              color: context.isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.08),
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF22C55E), size: 18),
                const SizedBox(width: 8),
                Text(
                  'Interview Completed!',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => AiResumeProcessingScreen(
                        controller: _controller,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                label: const Text(
                  'Generate AI Optimized Resume',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.goldColor,
                  foregroundColor:
                      context.isDark ? Colors.black : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AiResumeChatInput(
      controller: _input,
      focusNode: _focus,
      canSend: _hasText && _controller.canSendAnswer,
      isProcessing: _controller.status == AiResumeStatus.submittingAnswer,
      onSend: _handleSend,
    );
  }
}
