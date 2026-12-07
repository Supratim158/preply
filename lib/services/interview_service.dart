import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/links.dart';

/// Service for mock interview endpoints.
class InterviewService {
  InterviewService._();

  static Future<Map<String, String>> _getHeaders({bool isJson = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      if (isJson) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Start a new interview via POST /api/interview/start
  ///
  /// [experienceLevel] must be "freshie", "intermediate", or "senior".
  static Future<Map<String, dynamic>> startInterview({
    String? filePath,
    List<int>? fileBytes,
    required String fileName,
    required String targetRole,
    String? jobDescription,
    required String experienceLevel,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final uri = Uri.parse('$interviewBaseUrl/start');
    final request = http.MultipartRequest('POST', uri);

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields['targetRole'] = targetRole;
    request.fields['experienceLevel'] = experienceLevel;
    if (jobDescription != null && jobDescription.trim().isNotEmpty) {
      request.fields['jobDescription'] = jobDescription.trim();
    }

    final safeFileName =
        fileName.toLowerCase().endsWith('.pdf') ? fileName : '$fileName.pdf';

    if (filePath != null && filePath.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'resume',
          filePath,
          filename: safeFileName,
          contentType: MediaType('application', 'pdf'),
        ),
      );
    } else if (fileBytes != null && fileBytes.isNotEmpty) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'resume',
          fileBytes,
          filename: safeFileName,
          contentType: MediaType('application', 'pdf'),
        ),
      );
    } else {
      throw Exception('Resume PDF is required to start interview');
    }

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();

    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {}

    if (streamed.statusCode == 200 || streamed.statusCode == 201) {
      if (data != null) return data;
      throw Exception('Server returned an unexpected response');
    } else {
      final message = data?['message'] ??
          (streamed.statusCode == 401
              ? 'Please log in again (Unauthorized)'
              : 'Failed to start interview (Status ${streamed.statusCode})');
      throw Exception(message);
    }
  }

  /// Submit recorded audio answer via POST /api/interview/:interviewId/answer
  static Future<Map<String, dynamic>> submitAnswer({
    required String interviewId,
    required String audioPath,
    required DateTime recordingStartedAt,
    required DateTime recordingEndedAt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final uri = Uri.parse('$interviewBaseUrl/$interviewId/answer');
    final request = http.MultipartRequest('POST', uri);

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields['recordingStartedAt'] =
        recordingStartedAt.toUtc().toIso8601String();
    request.fields['recordingEndedAt'] =
        recordingEndedAt.toUtc().toIso8601String();

    final file = File(audioPath);
    if (!file.existsSync()) {
      throw Exception('Recorded audio file not found');
    }

    final fileName = audioPath.split(Platform.pathSeparator).last;
    final extension = fileName.split('.').last.toLowerCase();
    final subtype = extension == 'wav'
        ? 'wav'
        : (extension == 'mp3' ? 'mpeg' : 'm4a');

    request.files.add(
      await http.MultipartFile.fromPath(
        'audio',
        audioPath,
        filename: fileName,
        contentType: MediaType('audio', subtype),
      ),
    );

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();

    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {}

    if (streamed.statusCode == 200 || streamed.statusCode == 201) {
      if (data != null) return data;
      throw Exception('Server returned an unexpected response');
    } else {
      final message = data?['message'] ??
          (streamed.statusCode == 401
              ? 'Please log in again (Unauthorized)'
              : 'Failed to submit answer (Status ${streamed.statusCode})');
      throw Exception(message);
    }
  }

  /// Get current question and remaining timer via GET /api/interview/:interviewId/current
  static Future<Map<String, dynamic>> getCurrentQuestion(
      String interviewId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$interviewBaseUrl/$interviewId/current'),
      headers: headers,
    );

    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200 && data != null) {
      return data;
    } else {
      final message = data?['message'] ??
          (response.statusCode == 401
              ? 'Please log in again (Unauthorized)'
              : 'Failed to get current question (Status ${response.statusCode})');
      throw Exception(message);
    }
  }

  /// Get completed interview analysis via GET /api/interview/:interviewId/result
  static Future<Map<String, dynamic>> getInterviewResult(
      String interviewId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$interviewBaseUrl/$interviewId/result'),
      headers: headers,
    );

    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200 && data != null) {
      return data;
    } else {
      final message = data?['message'] ??
          (response.statusCode == 401
              ? 'Please log in again (Unauthorized)'
              : 'Failed to get interview result (Status ${response.statusCode})');
      throw Exception(message);
    }
  }

  /// Get all previous interviews via GET /api/interview/history
  static Future<List<Map<String, dynamic>>> getInterviewHistory() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$interviewBaseUrl/history'),
      headers: headers,
    );

    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200 && data != null) {
      if (data['data'] is List) {
        return (data['data'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      return [];
    } else {
      final message = data?['message'] ??
          (response.statusCode == 401
              ? 'Please log in again (Unauthorized)'
              : 'Failed to get interview history (Status ${response.statusCode})');
      throw Exception(message);
    }
  }

  /// Cancel an ongoing interview via POST /api/interview/:interviewId/cancel
  static Future<void> cancelInterview(String interviewId) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$interviewBaseUrl/$interviewId/cancel'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      Map<String, dynamic>? data;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {}
      throw Exception(data?['message'] ?? 'Failed to cancel interview');
    }
  }

  /// Get AI interview insights via GET /api/interview/insights
  static Future<Map<String, dynamic>> getAiInsights({bool forceRefresh = false}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse(
      '$interviewBaseUrl/insights${forceRefresh ? '?refresh=true' : ''}',
    );
    final response = await http.get(
      uri,
      headers: headers,
    );

    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200 && data != null) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      return data;
    } else {
      final message = data?['message'] ??
          (response.statusCode == 401
              ? 'Please log in again (Unauthorized)'
              : 'Failed to get interview insights (Status ${response.statusCode})');
      throw Exception(message);
    }
  }
}

