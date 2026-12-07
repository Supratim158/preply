import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:preply/screens/home/chatbot/components/chat_colors.dart';
import 'package:preply/services/chat_service.dart';
import 'package:preply/theme/app_colors.dart';

class ChatHistoryDrawer extends StatefulWidget {
  const ChatHistoryDrawer({
    super.key,
    required this.currentChatId,
    required this.onSelectChat,
    required this.onNewChat,
    this.onChatDeleted,
  });

  final String? currentChatId;
  final ValueChanged<String> onSelectChat;
  final VoidCallback onNewChat;
  final ValueChanged<String>? onChatDeleted;

  @override
  State<ChatHistoryDrawer> createState() => _ChatHistoryDrawerState();
}

class _ChatHistoryDrawerState extends State<ChatHistoryDrawer> {
  List<Map<String, dynamic>> _chats = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final chats = await ChatService.listChats();
      if (!mounted) return;
      setState(() {
        _chats = chats;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load chat history';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteChat(String chatId, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.sheetBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: context.sheetBorder),
        ),
        title: Text(
          'Delete Chat',
          style: TextStyle(
            color: context.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "$title"?',
          style: TextStyle(
            color: context.textSecondary,
            fontSize: 14,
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
              style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ChatService.deleteChat(chatId);
      if (!mounted) return;
      setState(() {
        _chats.removeWhere((c) => c['_id'] == chatId);
      });
      widget.onChatDeleted?.call(chatId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to delete chat'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _formatDate(dynamic dateVal) {
    if (dateVal == null) return '';
    final dt = dateVal is DateTime ? dateVal : DateTime.tryParse(dateVal.toString());
    if (dt == null) return '';
    final local = dt.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays == 0 && now.day == local.day) {
      final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final min = local.minute.toString().padLeft(2, '0');
      final ampm = local.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$min $ampm';
    }
    if (diff.inDays == 1 || (diff.inDays < 2 && now.day != local.day)) {
      return 'Yesterday';
    }
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[local.month - 1]} ${local.day}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final drawerWidth = MediaQuery.of(context).size.width * 0.82;

    return Drawer(
      width: drawerWidth > 360 ? 360 : drawerWidth,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0F172A).withOpacity(0.88)
                  : const Color(0xFFF8FAFC).withOpacity(0.92),
              border: Border(
                left: BorderSide(
                  color: isDark
                      ? Colors.white.withOpacity(0.12)
                      : Colors.black.withOpacity(0.08),
                ),
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Drawer Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.forum_rounded,
                          size: 22,
                          color: isDark ? ChatColors.gold : const Color(0xFFD97706),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Conversations',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close_rounded,
                            color: context.textSecondary,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // New Chat Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          widget.onNewChat();
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: isDark
                                  ? const [ChatColors.goldSoft, ChatColors.gold]
                                  : const [Color(0xFFD97706), Color(0xFFB45309)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isDark
                                        ? ChatColors.gold
                                        : const Color(0xFFD97706))
                                    .withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_rounded,
                                color: isDark ? Colors.black : Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'New Chat',
                                style: TextStyle(
                                  color: isDark ? Colors.black : Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Section Title
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'RECENT CHATS',
                        style: TextStyle(
                          color: context.textMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),

                  Divider(
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                    height: 1,
                  ),

                  // Chat History List
                  Expanded(
                    child: _isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: isDark
                                  ? ChatColors.gold
                                  : const Color(0xFFD97706),
                            ),
                          )
                        : _error != null
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _error!,
                                        style: TextStyle(
                                          color: context.textSecondary,
                                          fontSize: 13,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 10),
                                      TextButton(
                                        onPressed: _loadChats,
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : _chats.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 24),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.chat_bubble_outline_rounded,
                                            size: 40,
                                            color: context.textMuted,
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            'No chats yet',
                                            style: TextStyle(
                                              color: context.textPrimary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Send a message to start a conversation',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: context.textMuted,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : RefreshIndicator(
                                    onRefresh: _loadChats,
                                    color: isDark
                                        ? ChatColors.gold
                                        : const Color(0xFFD97706),
                                    child: ListView.separated(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      itemCount: _chats.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: 6),
                                      itemBuilder: (context, index) {
                                        final chat = _chats[index];
                                        final chatId = chat['_id']?.toString() ?? '';
                                        final isSelected =
                                            widget.currentChatId == chatId;
                                        final title = (chat['title']?.toString().trim().isNotEmpty == true)
                                            ? chat['title'].toString()
                                            : 'New Chat';
                                        final dateStr = _formatDate(
                                          chat['updatedAt'] ?? chat['createdAt'],
                                        );

                                        return Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap: () {
                                              Navigator.pop(context);
                                              widget.onSelectChat(chatId);
                                            },
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 11,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? (isDark
                                                        ? ChatColors.gold
                                                            .withOpacity(0.14)
                                                        : const Color(0xFFD97706)
                                                            .withOpacity(0.12))
                                                    : (isDark
                                                        ? Colors.white
                                                            .withOpacity(0.04)
                                                        : Colors.white
                                                            .withOpacity(0.65)),
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? (isDark
                                                          ? ChatColors.gold
                                                              .withOpacity(0.55)
                                                          : const Color(
                                                                  0xFFD97706)
                                                              .withOpacity(0.55))
                                                      : (isDark
                                                          ? Colors.white
                                                              .withOpacity(0.06)
                                                          : Colors.black
                                                              .withOpacity(0.05)),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.chat_outlined,
                                                    size: 18,
                                                    color: isSelected
                                                        ? (isDark
                                                            ? ChatColors.gold
                                                            : const Color(
                                                                0xFFD97706))
                                                        : context.textMuted,
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          title,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            color: isSelected
                                                                ? (isDark
                                                                    ? ChatColors
                                                                        .gold
                                                                    : const Color(
                                                                        0xFFD97706))
                                                                : context
                                                                    .textPrimary,
                                                            fontSize: 14,
                                                            fontWeight: isSelected
                                                                ? FontWeight.w700
                                                                : FontWeight.w500,
                                                          ),
                                                        ),
                                                        if (dateStr.isNotEmpty) ...[
                                                          const SizedBox(height: 3),
                                                          Text(
                                                            dateStr,
                                                            style: TextStyle(
                                                              color: context
                                                                  .textMuted,
                                                              fontSize: 11,
                                                            ),
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: Icon(
                                                      Icons.delete_outline_rounded,
                                                      size: 18,
                                                      color: context.textMuted,
                                                    ),
                                                    tooltip: 'Delete Chat',
                                                    padding: EdgeInsets.zero,
                                                    constraints:
                                                        const BoxConstraints(),
                                                    onPressed: () =>
                                                        _deleteChat(chatId, title),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

