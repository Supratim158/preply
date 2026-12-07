import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../constants/links.dart';

class AiResumeServiceException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;
  final bool isTimeout;

  AiResumeServiceException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
    this.isTimeout = false,
  });

  @override
  String toString() => message;
}

class AiResumeService {
  AiResumeService._();

  static const Duration _defaultTimeout = Duration(seconds: 45);
  static const Duration _generationTimeout = Duration(seconds: 120);

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static String _extractErrorMessage(
      http.Response response, dynamic decodedBody) {
    if (decodedBody is Map) {
      if (decodedBody['message'] != null) {
        return decodedBody['message'].toString();
      }
      if (decodedBody['error'] != null) {
        return decodedBody['error'].toString();
      }
    }

    switch (response.statusCode) {
      case 400:
        return 'Invalid request. Please check your answers and try again.';
      case 401:
        return 'Your session has expired. Please log in again.';
      case 403:
        return 'You do not have permission to access this resume session.';
      case 404:
        return 'Resume session not found. Please restart the interview.';
      case 429:
        return 'Too many requests. Please wait a moment and try again.';
      case 500:
      case 502:
      case 503:
        return 'The AI resume service is currently busy. Please try again shortly.';
      default:
        return 'Unexpected server response (${response.statusCode}).';
    }
  }

  /// Initialize optimization session: POST /api/ai-resume/start
  /// Reuses existing ATS analysis record via atsResumeId
  static Future<Map<String, dynamic>> initializeOptimizationSession({
    required String atsResumeId,
    required String targetRole,
    String? jobDescription,
  }) async {
    final uri = Uri.parse('$aiResumeBaseUrl/start');
    final headers = await _getHeaders();
    final body = jsonEncode({
      'atsResumeId': atsResumeId,
      'jobRole': targetRole,
      'targetRole': targetRole,
      if (jobDescription != null && jobDescription.isNotEmpty)
        'jobDescription': jobDescription,
    });

    try {
      final response = await http
          .post(uri, headers: headers, body: body)
          .timeout(_defaultTimeout);

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (decoded is Map<String, dynamic>) {
          if (decoded['data'] is Map<String, dynamic>) {
            return Map<String, dynamic>.from(decoded['data'] as Map);
          }
          return decoded;
        }
        return {'success': true};
      }

      throw AiResumeServiceException(
        _extractErrorMessage(response, decoded),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw AiResumeServiceException(
        'Connection timed out while initializing optimization session.',
        isTimeout: true,
      );
    } on SocketException {
      throw AiResumeServiceException(
        'Network error. Please check your internet connection.',
        isNetworkError: true,
      );
    } catch (e) {
      if (e is AiResumeServiceException) rethrow;
      throw AiResumeServiceException(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// Start interview: POST /api/ai-resume/interview/start/:sessionId
  static Future<Map<String, dynamic>> startInterview(String sessionId) async {
    final uri = Uri.parse('$aiResumeBaseUrl/interview/start/$sessionId');
    final headers = await _getHeaders();

    try {
      final response = await http
          .post(uri, headers: headers)
          .timeout(_defaultTimeout);

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (decoded is Map<String, dynamic>) {
          if (decoded['data'] is Map<String, dynamic>) {
            return Map<String, dynamic>.from(decoded['data'] as Map);
          }
          return decoded;
        }
        return {'success': true};
      }

      throw AiResumeServiceException(
        _extractErrorMessage(response, decoded),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw AiResumeServiceException(
        'Connection timed out while starting the interview. Please try again.',
        isTimeout: true,
      );
    } on SocketException {
      throw AiResumeServiceException(
        'Network error. Please check your internet connection.',
        isNetworkError: true,
      );
    } catch (e) {
      if (e is AiResumeServiceException) rethrow;
      throw AiResumeServiceException(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// Restore interview progress: GET /api/ai-resume/interview/:sessionId
  static Future<Map<String, dynamic>> getInterviewState(String sessionId) async {
    final uri = Uri.parse('$aiResumeBaseUrl/interview/$sessionId');
    final headers = await _getHeaders();

    try {
      final response = await http.get(uri, headers: headers).timeout(_defaultTimeout);

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode == 200) {
        if (decoded is Map<String, dynamic>) {
          if (decoded['data'] is Map<String, dynamic>) {
            return Map<String, dynamic>.from(decoded['data'] as Map);
          }
          return decoded;
        }
        return {};
      }

      throw AiResumeServiceException(
        _extractErrorMessage(response, decoded),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw AiResumeServiceException(
        'Connection timed out while fetching interview status.',
        isTimeout: true,
      );
    } on SocketException {
      throw AiResumeServiceException(
        'Network error. Please check your internet connection.',
        isNetworkError: true,
      );
    } catch (e) {
      if (e is AiResumeServiceException) rethrow;
      throw AiResumeServiceException(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// Submit answer: POST /api/ai-resume/interview/answer/:sessionId
  static Future<Map<String, dynamic>> submitAnswer({
    required String sessionId,
    required String answer,
  }) async {
    final uri = Uri.parse('$aiResumeBaseUrl/interview/answer/$sessionId');
    final headers = await _getHeaders();
    final body = jsonEncode({'answer': answer.trim()});

    try {
      final response = await http
          .post(uri, headers: headers, body: body)
          .timeout(_defaultTimeout);

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (decoded is Map<String, dynamic>) {
          if (decoded['data'] is Map<String, dynamic>) {
            return Map<String, dynamic>.from(decoded['data'] as Map);
          }
          return decoded;
        }
        return {'success': true};
      }

      throw AiResumeServiceException(
        _extractErrorMessage(response, decoded),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw AiResumeServiceException(
        'Connection timed out while submitting your answer. Please tap send again.',
        isTimeout: true,
      );
    } on SocketException {
      throw AiResumeServiceException(
        'Network error. Please check your internet connection.',
        isNetworkError: true,
      );
    } catch (e) {
      if (e is AiResumeServiceException) rethrow;
      throw AiResumeServiceException(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// Generate optimized resume: POST /api/ai-resume/generate/:sessionId
  static Future<Map<String, dynamic>> generateOptimizedResume(
      String sessionId) async {
    final uri = Uri.parse('$aiResumeBaseUrl/generate/$sessionId');
    final headers = await _getHeaders();

    try {
      final response = await http
          .post(uri, headers: headers)
          .timeout(_generationTimeout);

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        return {'success': true};
      }

      throw AiResumeServiceException(
        _extractErrorMessage(response, decoded),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw AiResumeServiceException(
        'Resume generation took longer than expected. Please retry.',
        isTimeout: true,
      );
    } on SocketException {
      throw AiResumeServiceException(
        'Network error. Please check your internet connection.',
        isNetworkError: true,
      );
    } catch (e) {
      if (e is AiResumeServiceException) rethrow;
      throw AiResumeServiceException(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// Download the generated PDF using Dio with authentication headers and progress callback
  static Future<String> downloadResumePdf({
    required String sessionId,
    String? explicitUrl,
    String? cloudUrl,
    required String targetFileName,
    void Function(int received, int total)? onProgress,
  }) async {
    final token = await _getToken();
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 45),
      followRedirects: true,
      validateStatus: (status) => status != null && status < 500,
    ));

    // Try primary download URL, then fallback
    final candidates = <String>[];

    if (cloudUrl != null && cloudUrl.startsWith('http')) {
      candidates.add(cloudUrl);
    }

    if (explicitUrl != null && explicitUrl.isNotEmpty) {
      if (explicitUrl.startsWith('http://') || explicitUrl.startsWith('https://')) {
        candidates.add(explicitUrl);
      } else {
        candidates.add('$appBaseUrl${explicitUrl.startsWith('/') ? '' : '/'}$explicitUrl');
      }
    }

    candidates.add('$aiResumeBaseUrl/download/$sessionId');

    // Determine local storage directory with Android public Downloads priority
    Directory dir;
    try {
      if (Platform.isAndroid) {
        final publicDownload = Directory('/storage/emulated/0/Download');
        if (publicDownload.existsSync()) {
          dir = publicDownload;
        } else {
          dir = (await getExternalStorageDirectory()) ??
              (await getApplicationDocumentsDirectory());
        }
      } else {
        dir = (await getDownloadsDirectory()) ??
            (await getApplicationDocumentsDirectory());
      }
    } catch (_) {
      dir = await getApplicationDocumentsDirectory();
    }

    final safeName = targetFileName.endsWith('.pdf')
        ? targetFileName
        : '$targetFileName.pdf';
    final filePath = '${dir.path}${Platform.pathSeparator}$safeName';

    Exception? lastError;

    for (final downloadUrl in candidates) {
      try {
        final isCloud = downloadUrl.contains('cloudinary.com');
        final response = await dio.download(
          downloadUrl,
          filePath,
          options: Options(
            headers: {
              if (!isCloud && token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
              'Accept': 'application/pdf',
            },
            responseType: ResponseType.bytes,
          ),
          onReceiveProgress: onProgress,
        );

        if (response.statusCode == 200) {
          final file = File(filePath);
          if (await file.exists() && (await file.length()) > 0) {
            return filePath;
          }
        }
      } catch (err) {
        lastError = err is Exception ? err : Exception(err.toString());
      }
    }

    // Fallback: If Dio download failed, try standard http.get
    try {
      final fallbackUrl = candidates.first;
      final isCloud = fallbackUrl.contains('cloudinary.com');
      final httpResp = await http.get(
        Uri.parse(fallbackUrl),
        headers: {
          if (!isCloud && token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Accept': 'application/pdf',
        },
      ).timeout(const Duration(seconds: 45));

      if (httpResp.statusCode == 200 && httpResp.bodyBytes.isNotEmpty) {
        final file = File(filePath);
        await file.writeAsBytes(httpResp.bodyBytes, flush: true);
        if (await file.exists() && (await file.length()) > 0) {
          return filePath;
        }
      }
    } catch (httpErr) {
      lastError = httpErr is Exception ? httpErr : Exception(httpErr.toString());
    }

    throw AiResumeServiceException(
      'Failed to download resume PDF: ${lastError?.toString().replaceFirst("Exception: ", "") ?? "Server error"}',
    );
  }

  /// Build authenticated PDF URI for in-app viewer
  static Future<Map<String, String>> getPdfViewerHeaders() async {
    final token = await _getToken();
    return {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      'Accept': 'application/pdf',
    };
  }

  static String resolvePdfUrl(String sessionId, [String? rawUrl]) {
    if (rawUrl != null && rawUrl.isNotEmpty) {
      if (rawUrl.startsWith('http://') || rawUrl.startsWith('https://')) {
        return rawUrl;
      }
      return '$appBaseUrl${rawUrl.startsWith('/') ? '' : '/'}$rawUrl';
    }
    return '$aiResumeBaseUrl/download/$sessionId';
  }

  /// Get session details & results: GET /api/ai-resume/session/:sessionId
  static Future<Map<String, dynamic>> getSessionDetails(String sessionId) async {
    final uri = Uri.parse('$aiResumeBaseUrl/session/$sessionId');
    final headers = await _getHeaders();

    try {
      final response =
          await http.get(uri, headers: headers).timeout(_defaultTimeout);
      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
        if (decoded['data'] is Map<String, dynamic>) {
          return Map<String, dynamic>.from(decoded['data'] as Map);
        }
        return decoded;
      }

      throw AiResumeServiceException(
        _extractErrorMessage(response, decoded),
        statusCode: response.statusCode,
      );
    } catch (e) {
      if (e is AiResumeServiceException) rethrow;
      throw AiResumeServiceException(
          e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Get user's optimization sessions history: GET /api/ai-resume/history
  static Future<List<Map<String, dynamic>>> getOptimizationHistory() async {
    final uri = Uri.parse('$aiResumeBaseUrl/history');
    final headers = await _getHeaders();

    try {
      final response =
          await http.get(uri, headers: headers).timeout(_defaultTimeout);
      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
        if (decoded['data'] is List) {
          return (decoded['data'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching optimization history: $e');
      return [];
    }
  }
}
