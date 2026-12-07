import 'package:flutter/widgets.dart';

class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? time,
    this.customWidget,
  }) : time = time ?? DateTime.now();

  final String text;
  final bool isUser;
  final DateTime time;
  final Widget? customWidget;
}
