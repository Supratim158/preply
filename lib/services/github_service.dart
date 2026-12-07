import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/links.dart';

class GitHubService {
  GitHubService._();

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Initiates GitHub OAuth by fetching the authorization URL and opening the external browser
  static Future<bool> connectGithub() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(githubConnectUrl),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final authUrl = data['authUrl']?.toString();
        if (authUrl != null && authUrl.isNotEmpty) {
          final uri = Uri.parse(authUrl);
          return await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
        }
      }
      throw Exception(data['message'] ?? 'Failed to get GitHub authorization URL');
    } catch (e) {
      debugPrint('GitHub connect error: $e');
      rethrow;
    }
  }

  /// Retrieves the current user's GitHub connection status
  static Future<Map<String, dynamic>> getGithubStatus() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(githubStatusUrl),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch GitHub status');
    }
  }

  /// Retrieves cached repositories for the connected user
  static Future<Map<String, dynamic>> getGithubRepositories({
    int page = 1,
    int limit = 50,
    bool includeForks = false,
  }) async {
    final headers = await _getHeaders();
    final uri = Uri.parse(githubReposUrl).replace(queryParameters: {
      'page': page.toString(),
      'limit': limit.toString(),
      'includeForks': includeForks.toString(),
    });

    final response = await http.get(uri, headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch repositories');
    }
  }

  /// Synchronizes repositories from GitHub REST API
  static Future<Map<String, dynamic>> syncGithubRepositories() async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse(githubSyncUrl),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['message'] ?? 'Failed to sync repositories');
    }
  }

  /// Runs deterministic domain analysis
  static Future<Map<String, dynamic>> analyzeGithubDomains() async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse(githubAnalyzeUrl),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['message'] ?? 'Failed to analyze GitHub domains');
    }
  }

  /// Retrieves career domain insights
  static Future<Map<String, dynamic>> getGithubInsights() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(githubInsightsUrl),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['message'] ?? 'Failed to load GitHub career insights');
    }
  }

  /// Disconnects GitHub account and deletes cached credentials & repos
  static Future<bool> disconnectGithub() async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse(githubDisconnectUrl),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return true;
    } else {
      throw Exception(data['message'] ?? 'Failed to disconnect GitHub account');
    }
  }
}
