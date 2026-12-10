import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:http/http.dart' as http;

import 'package:binamarket/core/config/api_config.dart';

class ApiClient {
  static const Duration defaultTimeout = Duration(seconds: 8);

  final http.Client _client;
  final String _baseUrl;
  final String _apiKey;

  ApiClient({
    http.Client? client,
    String? baseUrl,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _baseUrl = (baseUrl ?? ApiConfig.baseUrl).trim(),
        _apiKey = (apiKey ?? ApiConfig.apiKey).trim();

  bool get isEnabled => _baseUrl.isNotEmpty;

  Uri _uri(String path) {
    final normalizedBase =
        _baseUrl.endsWith('/') ? _baseUrl.substring(0, _baseUrl.length - 1) : _baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Map<String, String> _headers({bool jsonBody = false}) {
    final headers = <String, String>{};
    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (_apiKey.isNotEmpty) {
      headers['X-API-Key'] = _apiKey;
    }
    return headers;
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    if (!isEnabled) {
      throw StateError('API_BASE_URL is not configured');
    }
    final uri = _uri(path);
    if (kDebugMode) {
      debugPrint('ApiClient GET $uri');
    }
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(defaultTimeout);
    if (kDebugMode) {
      debugPrint('ApiClient GET $uri -> ${response.statusCode}');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'GET $path failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected JSON object');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    if (!isEnabled) {
      throw StateError('API_BASE_URL is not configured');
    }
    final response = await _client
        .post(
          _uri(path),
          headers: _headers(jsonBody: true),
          body: jsonEncode(body),
        )
        .timeout(defaultTimeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'POST $path failed with status ${response.statusCode}: ${response.body}',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected JSON object');
    }
    return decoded;
  }
}

class HttpException implements Exception {
  final String message;
  final int statusCode;

  const HttpException(this.message, {required this.statusCode});

  @override
  String toString() => message;
}
