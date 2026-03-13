import 'dart:convert';
import 'package:http/http.dart' as http;

/// Centralized HTTP client. All network access goes through here.
/// Features use this instead of importing package:http directly.
///
/// From the talk: "the check script verifies no feature imports
/// package:http directly — they go through core_network."
class ApiClient {
  final String baseUrl;
  final http.Client _httpClient;
  final Future<String> Function()? _tokenProvider;

  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    Future<String> Function()? tokenProvider,
  })  : _httpClient = httpClient ?? http.Client(),
        _tokenProvider = tokenProvider;

  Future<Map<String, String>> get _headers async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (_tokenProvider != null) {
      headers['Authorization'] = 'Bearer ${await _tokenProvider!()}';
    }
    return headers;
  }

  Future<T> get<T>(
    String path, {
    required T Function(dynamic json) fromJson,
  }) async {
    final response = await _httpClient.get(
      Uri.parse('$baseUrl$path'),
      headers: await _headers,
    );
    _checkResponse(response);
    return fromJson(jsonDecode(response.body));
  }

  Future<T> post<T>(
    String path, {
    required Map<String, dynamic> body,
    required T Function(dynamic json) fromJson,
  }) async {
    final response = await _httpClient.post(
      Uri.parse('$baseUrl$path'),
      headers: await _headers,
      body: jsonEncode(body),
    );
    _checkResponse(response);
    return fromJson(jsonDecode(response.body));
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode == 401) {
      throw UnauthorizedException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String body;
  const ApiException(this.statusCode, this.body);

  @override
  String toString() => 'ApiException($statusCode): $body';
}

class UnauthorizedException implements Exception {}
