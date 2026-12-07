import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/links.dart';

/// Service for ATS resume scoring endpoints.
class AtsService {
  AtsService._();

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _normalizeResponse(Map<String, dynamic> json) {
    if (json['data'] is Map<String, dynamic>) {
      final inner = Map<String, dynamic>.from(json['data'] as Map);
      return {
        ...json,
        ...inner,
        if (inner['_id'] != null) 'resumeId': inner['_id'],
        if (inner['resumeId'] != null) '_id': inner['resumeId'],
      };
    }
    if (json['_id'] != null && json['resumeId'] == null) {
      json['resumeId'] = json['_id'];
    }
    return json;
  }

  /// Upload a resume file with a required [jobRole] and optional [jobDescription].
  /// Returns the full response body map (contains `resumeId`, etc.).
  static Future<Map<String, dynamic>> uploadResume({
    String? filePath,
    List<int>? fileBytes,
    required String fileName,
    required String jobRole,
    String? jobDescription,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final uri = Uri.parse(atsUploadUrl);
    final request = http.MultipartRequest('POST', uri);

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields['jobRole'] = jobRole;
    request.fields['targetRole'] = jobRole;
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
      throw Exception('Resume file is required');
    }

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();

    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {
      // Body is not JSON (e.g. HTML error from proxy/server)
    }

    if (streamed.statusCode == 200 || streamed.statusCode == 201) {
      if (data != null) {
        return _normalizeResponse(data);
      }
      throw Exception('Server returned an unexpected response');
    } else {
      final message = data?['message'] ??
          data?['error'] ??
          (streamed.statusCode == 401
              ? 'Please log in again (Unauthorized)'
              : 'Failed to upload resume (Status ${streamed.statusCode})');
      throw Exception(message);
    }
  }

  /// Alias for uploadResume to match backend POST /api/ats/analyze
  static Future<Map<String, dynamic>> analyzeResume({
    String? filePath,
    List<int>? fileBytes,
    required String fileName,
    required String targetRole,
    String? jobDescription,
  }) =>
      uploadResume(
        filePath: filePath,
        fileBytes: fileBytes,
        fileName: fileName,
        jobRole: targetRole,
        jobDescription: jobDescription,
      );

  /// Fetch a particular previous ATS analysis via GET /api/ats/result/:id
  static Future<Map<String, dynamic>> getATSResult(String id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$atsBaseUrl/result/$id'),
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
      return _normalizeResponse(data);
    } else {
      final message = data?['message'] ??
          (response.statusCode == 401
              ? 'Please log in again (Unauthorized)'
              : response.statusCode == 404
                  ? 'ATS analysis not found'
                  : 'Failed to fetch ATS result (Status ${response.statusCode})');
      throw Exception(message);
    }
  }

  /// Backward-compatible alias for score retrieval
  static Future<Map<String, dynamic>> getResumeScore(String resumeId) =>
      getATSResult(resumeId);

  /// Fetch all previous ATS analyses via GET /api/ats/history
  static Future<List<Map<String, dynamic>>> getATSHistory() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$atsBaseUrl/history'),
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
          'Failed to fetch ATS history (Status ${response.statusCode})';
      throw Exception(message);
    }
  }

  /// Fetch the latest ATS analysis from GET /api/ats/history
  /// Used on the home screen progress card and recent resume score.
  static Future<Map<String, dynamic>> getLatestScore() async {
    try {
      final history = await getATSHistory();
      if (history.isNotEmpty) {
        return _normalizeResponse(history.first);
      }
      return {};
    } catch (_) {
      return {};
    }
  }
}
