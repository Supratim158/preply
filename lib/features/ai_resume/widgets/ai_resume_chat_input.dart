import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../screens/home/chatbot/components/chat_colors.dart';
import '../../../theme/app_colors.dart';

class AiResumeChatInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool canSend;
  final bool isProcessing;
  final VoidCallback onSend;
  final String hintText;

  const AiResumeChatInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.canSend,
    this.isProcessing = false,
    required this.onSend,
    this.hintText = 'Type your answer here...',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isEnabled = canSend && !isProcessing;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : Colors.white.withOpacity(0.85),
              border: Border.all(
                color: isDark
                    ? ChatColors.gold.withOpacity(0.25)
                    : context.goldColor.withOpacity(0.40),
              ),
              boxShadow: context.cardShadow,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      enabled: !isProcessing,
                      minLines: 1,
                      maxLines: 5,
                      cursorColor: context.goldColor,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) {
                        if (isEnabled) onSend();
                      },
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 15.5,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: isProcessing
                            ? 'AI is responding...'
                            : hintText,
                        hintStyle: TextStyle(
                          color: context.textMuted.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isEnabled
                        ? LinearGradient(
                            colors: isDark
                                ? const [ChatColors.goldSoft, ChatColors.gold]
                                : const [Color(0xFFD97706), Color(0xFFB45309)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isEnabled
                        ? null
                        : (isDark
                            ? Colors.white.withOpacity(0.08)
                            : Colors.black.withOpacity(0.06)),
                    boxShadow: isEnabled
                        ? [
                            BoxShadow(
                              color: (isDark
                                      ? ChatColors.gold
                                      : const Color(0xFFD97706))
                                  .withOpacity(0.35),
                              blurRadius: 14,
                            ),
                          ]
                        : null,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: isEnabled ? onSend : null,
                      child: Center(
                        child: isProcessing
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    context.goldColor,
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.arrow_upward_rounded,
                                size: 22,
                                color: isEnabled
                                    ? (isDark ? Colors.black : Colors.white)
                                    : context.textMuted,
                              ),
                      ),
                    ),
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
