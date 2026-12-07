import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:preply/screens/home/chatbot/components/chat_colors.dart';
import 'package:preply/screens/home/chatbot/components/chat_empty_state.dart';
import 'package:preply/screens/home/chatbot/components/chat_github_insight_card.dart';
import 'package:preply/screens/home/chatbot/components/chat_header.dart';
import 'package:preply/screens/home/chatbot/components/chat_history_drawer.dart';
import 'package:preply/screens/home/chatbot/components/chat_input_bar.dart';
import 'package:preply/screens/home/chatbot/components/chat_message.dart';
import 'package:preply/screens/home/chatbot/components/chat_message_bubble.dart';
import 'package:preply/screens/home/chatbot/components/chat_typing_bubble.dart';
import 'package:preply/services/chat_service.dart';
import 'package:preply/services/github_service.dart';
import 'package:preply/theme/app_colors.dart';
import 'package:preply/widgets/animated_bg.dart';

// --------------------------------------------------
// TEXTS
// --------------------------------------------------

class _ChatTexts {
  static const statusOnline = 'Online';
  static const robotAnimationAsset = 'assets/animations/ai_robot.json';
  static const emptyHeading = 'How can I help you?';
  static const emptySubtitle = 'Ask me anything about your career & interview prep.';
  static const inputHint = 'Message AURA…';
  static const errorReply = 'Sorry, something went wrong. Please check your connection and try again.';
  static const am = 'AM';
  static const pm = 'PM';
}

// --------------------------------------------------
// PAGE
// --------------------------------------------------

class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    this.title = 'AURA',
    this.onSend,
    this.suggestions = const [
      'What can you do',
      'Help select my domain',
      'Tell me about yourself',
      'Tell me about myself',
    ],
  });

  final String title;

  /// Optional override for testing or custom mock replies.
  /// If null, connects directly to ChatService backend.
  final Future<String> Function(String message)? onSend;

  final List<String> suggestions;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode();

  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSub;

  final List<ChatMessage> _messages = [];
  String? _currentChatId;
  bool _typing = false;
  bool _hasText = false;
  bool _isLoadingChat = false;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _linkSub = _appLinks.uriLinkStream.listen((uri) {
      if (uri.scheme == 'preply' && uri.host == 'github') {
        _handleDomainHelpFlow();
      }
    });
    _input.addListener(() {
      final has = _input.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _fmt(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour >= 12 ? _ChatTexts.pm : _ChatTexts.am}';
  }

  void _startNewChat() {
    setState(() {
      _currentChatId = null;
      _messages.clear();
      _typing = false;
      _isLoadingChat = false;
    });
  }

  Future<void> _loadChat(String chatId) async {
    setState(() {
      _isLoadingChat = true;
      _currentChatId = chatId;
    });

    try {
      final chatData = await ChatService.getChat(chatId);
      final rawMessages = chatData['messages'] as List? ?? [];
      final loadedMessages = rawMessages.map((m) {
        final map = Map<String, dynamic>.from(m as Map);
        DateTime? time;
        if (map['createdAt'] != null) {
          time = DateTime.tryParse(map['createdAt'].toString())?.toLocal();
        }
        return ChatMessage(
          text: map['content']?.toString() ?? '',
          isUser: map['role'] == 'user',
          time: time,
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(loadedMessages);
        _isLoadingChat = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingChat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load chat: ${e.toString().replaceFirst('Exception: ', '')}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  bool _isDomainQuery(String text) {
    final l = text.trim().toLowerCase();
    return l.contains('select my domain') ||
        l.contains('selct my domain') ||
        l.contains('choose my domain') ||
        l.contains('help select domain') ||
        l.contains('recommend domain') ||
        l.contains('my domain');
  }

  Future<void> _handleDomainHelpFlow() async {
    try {
      final insights = await GitHubService.getGithubInsights();
      final isConnected = insights['connected'] == true;

      if (!mounted) return;
      setState(() {
        _typing = false;
        if (isConnected) {
          _messages.add(
            ChatMessage(
              text: '',
              isUser: false,
              customWidget: ChatGitHubInsightsCard(
                insightsData: insights,
                onRefresh: _handleDomainHelpFlow,
              ),
            ),
          );
        } else {
          _messages.add(
            ChatMessage(
              text: '',
              isUser: false,
              customWidget: ChatGitHubNotConnectedCard(
                onConnect: () async {
                  await GitHubService.connectGithub();
                },
                onRefresh: _handleDomainHelpFlow,
              ),
            ),
          );
        }
      });
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _messages.add(
          ChatMessage(
            text: '',
            isUser: false,
            customWidget: ChatGitHubNotConnectedCard(
              onConnect: () async {
                await GitHubService.connectGithub();
              },
              onRefresh: _handleDomainHelpFlow,
            ),
          ),
        );
      });
      _scrollToBottom();
    }
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _typing) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _typing = true;
    });
    _input.clear();
    _scrollToBottom();

    if (_isDomainQuery(text)) {
      await _handleDomainHelpFlow();
      return;
    }

    String answer;
    try {
      if (widget.onSend != null) {
        answer = await widget.onSend!(text);
      } else {
        // Create chat on the fly if this is the first message in a new session
        if (_currentChatId == null) {
          final newChat = await ChatService.createChat();
          _currentChatId = newChat['_id']?.toString();
        }

        if (_currentChatId == null) {
          throw Exception('Unable to initialize chat session');
        }

        final res = await ChatService.sendMessage(
          chatId: _currentChatId!,
          message: text,
        );

        answer = res['reply']?.toString() ?? 'No response received.';
      }
    } catch (e) {
      answer = _ChatTexts.errorReply;
    }

    if (!mounted) return;
    setState(() {
      _typing = false;
      _messages.add(ChatMessage(text: answer, isUser: false));
    });
    _scrollToBottom();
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

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      endDrawerEnableOpenDragGesture: true,
      endDrawer: ChatHistoryDrawer(
        currentChatId: _currentChatId,
        onSelectChat: _loadChat,
        onNewChat: _startNewChat,
        onChatDeleted: (chatId) {
          if (_currentChatId == chatId) {
            _startNewChat();
          }
        },
      ),
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              ChatHeader(
                title: 'AURA',
                statusLabel: _ChatTexts.statusOnline,
                robotAnimationAsset: _ChatTexts.robotAnimationAsset,
                onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
              ),
              Expanded(
                child: _isLoadingChat
                    ? Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: isDark
                              ? ChatColors.gold
                              : const Color(0xFFD97706),
                        ),
                      )
                    : _messages.isEmpty && !_typing
                        ? ChatEmptyState(
                            heading: _ChatTexts.emptyHeading,
                            subtitle: _ChatTexts.emptySubtitle,
                            suggestions: widget.suggestions,
                            onTap: _send,
                          )
                        : ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            itemCount: _messages.length + (_typing ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (i == _messages.length) {
                                return const ChatTypingBubble();
                              }
                              final m = _messages[i];
                              return ChatMessageBubble(
                                message: m,
                                timeLabel: _fmt(m.time),
                              );
                            },
                          ),
              ),
              ChatInputBar(
                controller: _input,
                focusNode: _focus,
                canSend: _hasText && !_typing,
                onSend: _send,
                hintText: _ChatTexts.inputHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
