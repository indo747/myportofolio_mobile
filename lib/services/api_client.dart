import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/experience.dart';

/// Thrown when the backend answers with a status outside the 2xx range.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Every call to the Django REST Framework backend goes through here, so the
/// screens never touch package:http themselves.
class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  // plain string keys, HttpHeaders comes from dart:io and would break the web build
  static const Map<String, String> _readHeaders = {
    'Accept': 'application/json',
  };

  /// Reading is public, so this request carries no token.
  Future<List<Experience>> getExperiences({String title = ''}) async {
    final response = await _client.get(
      // experience_list filters on title__icontains when the parameter is there
      _uri('/api/v1/experience/', title.isEmpty ? const {} : {'title': title}),
      headers: _readHeaders,
    );
    return _decodeList(response, Experience.fromJson);
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/experience/'),
      headers: _writeHeaders(token),
      body: jsonEncode(experience.toJson()),
    );
    return _decodeObject(response, Experience.fromJson);
  }

  /// Public as well, education is readable without an account.
  Future<List<Education>> getEducation({String degree = ''}) async {
    final response = await _client.get(
      // education_list filters on degree__icontains when the parameter is there
      _uri(
        '/api/v1/education/',
        degree.isEmpty ? const {} : {'degree': degree},
      ),
      headers: _readHeaders,
    );
    return _decodeList(response, Education.fromJson);
  }

  Future<Education> createEducation(
    Education education, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/education/'),
      headers: _writeHeaders(token),
      body: jsonEncode(education.toJson()),
    );
    return _decodeObject(response, Education.fromJson);
  }

  Future<String> obtainToken(String username, String password) async {
    final response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(_body(response)) as Map<String, dynamic>;
    return decoded['token'] as String;
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: _writeHeaders(token),
    );
    _ensureSuccess(response);
  }

  Uri _uri(String path, [Map<String, String> query = const {}]) {
    final uri = Uri.parse('$baseUrl$path');
    // replacing with an empty map would still leave a bare "?" on the URL
    return query.isEmpty ? uri : uri.replace(queryParameters: query);
  }

  // DRF only accepts the literal scheme word "Token", not "Bearer"
  Map<String, String> _writeHeaders(String token) => {
    ..._readHeaders,
    'Content-Type': 'application/json; charset=UTF-8',
    'Authorization': 'Token $token',
  };

  /// DRF answers without a charset and http then falls back to latin-1, which
  /// mangles every non-ASCII character in a title or a description.
  String _body(http.Response response) => utf8.decode(response.bodyBytes);

  List<T> _decodeList<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    _ensureSuccess(response);
    final decoded = jsonDecode(_body(response)) as List<dynamic>;
    return decoded
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }

  T _decodeObject<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    _ensureSuccess(response);
    return fromJson(jsonDecode(_body(response)) as Map<String, dynamic>);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, _body(response));
  }
}
