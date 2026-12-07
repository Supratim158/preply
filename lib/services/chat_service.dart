import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/links.dart';

class ChatService {
  ChatService._();

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// POST /api/chats - Create a new chat session
  static Future<Map<String, dynamic>> createChat() async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse(chatsUrl),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 201 && data['success'] == true) {
      return (data['chat'] as Map<String, dynamic>?) ?? {};
    } else {
      throw Exception(data['message'] ?? 'Failed to create new chat');
    }
  }

  /// GET /api/chats - Get list of all chat conversations for user
  static Future<List<Map<String, dynamic>>> listChats() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(chatsUrl),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      final list = data['chats'] as List? ?? [];
      return list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to load chat history');
    }
  }

  /// GET /api/chats/:chatId - Get full chat details with all messages
  static Future<Map<String, dynamic>> getChat(String chatId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$chatsUrl/$chatId'),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return (data['chat'] as Map<String, dynamic>?) ?? {};
    } else {
      throw Exception(data['message'] ?? 'Failed to load chat');
    }
  }

  /// DELETE /api/chats/:chatId - Delete a conversation
  static Future<bool> deleteChat(String chatId) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$chatsUrl/$chatId'),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return true;
    } else {
      throw Exception(data['message'] ?? 'Failed to delete chat');
    }
  }

  /// POST /api/chats/:chatId/messages - Send a message to the bot
  static Future<Map<String, dynamic>> sendMessage({
    required String chatId,
    required String message,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$chatsUrl/$chatId/messages'),
      headers: headers,
      body: jsonEncode({'message': message}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['message'] ?? 'Failed to send message');
    }
  }
}

