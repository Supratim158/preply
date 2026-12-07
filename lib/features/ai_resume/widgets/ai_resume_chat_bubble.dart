import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../screens/home/chatbot/components/chat_colors.dart';
import '../../../theme/app_colors.dart';
import '../models/ai_resume_message.dart';

class AiResumeChatBubble extends StatefulWidget {
  final AiResumeMessage message;

  const AiResumeChatBubble({
    super.key,
    required this.message,
  });

  @override
  State<AiResumeChatBubble> createState() => _AiResumeChatBubbleState();
}

class _AiResumeChatBubbleState extends State<AiResumeChatBubble> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.message.text));
    if (!mounted) return;
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  String _formatTime(DateTime time) {
    final h = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final m = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isUser = widget.message.isUser;
    final maxWidth = MediaQuery.of(context).size.width * (isUser ? 0.80 : 0.88);

    final radius = BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomLeft: Radius.circular(isUser ? 20 : 6),
      bottomRight: Radius.circular(isUser ? 6 : 20),
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (1 - v) * 10),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: isUser
                        ? LinearGradient(
                            colors: isDark
                                ? const [ChatColors.goldSoft, ChatColors.gold]
                                : const [Color(0xFFD97706), Color(0xFFB45309)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isUser
                        ? null
                        : (isDark
                            ? const Color(0xFF131A2A).withOpacity(0.85)
                            : Colors.white.withOpacity(0.88)),
                    border: isUser
                        ? null
                        : Border.all(
                            color: isDark
                                ? Colors.white.withOpacity(0.12)
                                : Colors.black.withOpacity(0.08),
                          ),
                    boxShadow: isUser
                        ? [
                            BoxShadow(
                              color: (isDark
                                      ? ChatColors.gold
                                      : const Color(0xFFB45309))
                                  .withOpacity(0.25),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : context.cardShadow,
                  ),
                  child: isUser
                      ? SelectableText(
                          widget.message.text,
                          style: TextStyle(
                            color: isDark ? Colors.black : Colors.white,
                            fontSize: 15,
                            height: 1.45,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : MarkdownBody(
                          data: widget.message.text,
                          selectable: true,
                          styleSheet: MarkdownStyleSheet(
                            p: TextStyle(
                              color: context.textPrimary,
                              fontSize: 14.5,
                              height: 1.55,
                              fontWeight: FontWeight.w400,
                            ),
                            strong: TextStyle(
                              color: context.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                            h1: TextStyle(
                              color: isDark
                                  ? ChatColors.gold
                                  : const Color(0xFFD97706),
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              height: 1.35,
                            ),
                            h2: TextStyle(
                              color: isDark
                                  ? ChatColors.goldSoft
                                  : const Color(0xFFB45309),
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              height: 1.35,
                            ),
                            code: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                              color: isDark
                                  ? ChatColors.goldSoft
                                  : const Color(0xFFB45309),
                              backgroundColor: isDark
                                  ? Colors.white.withOpacity(0.08)
                                  : Colors.black.withOpacity(0.06),
                            ),
                            listBullet: TextStyle(
                              color: isDark
                                  ? ChatColors.gold
                                  : const Color(0xFFD97706),
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                            blockSpacing: 8,
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 6, right: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(widget.message.time),
                        style: TextStyle(
                          color: context.textMuted,
                          fontSize: 10.5,
                        ),
                      ),
                      if (!isUser) ...[
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _copy,
                          borderRadius: BorderRadius.circular(4),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _copied
                                      ? Icons.check_rounded
                                      : Icons.copy_rounded,
                                  size: 13,
                                  color: _copied
                                      ? const Color(0xFF22C55E)
                                      : context.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _copied ? 'Copied' : 'Copy',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: _copied
                                        ? const Color(0xFF22C55E)
                                        : context.textMuted,
                                    fontWeight: _copied
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
