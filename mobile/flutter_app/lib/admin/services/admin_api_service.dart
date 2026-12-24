import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AdminApiService {
  static const String defaultBaseUrl = 'https://www.ksrcoconuts.online';

  String baseUrl;
  String? sessionCookie;
  void Function()? onUnauthorized;
  void Function()? onMutation;

  AdminApiService({
    String? baseUrl,
    this.sessionCookie,
    this.onUnauthorized,
    this.onMutation,
  }) : baseUrl = (baseUrl == null || baseUrl.trim().isEmpty)
            ? defaultBaseUrl
            : baseUrl.trim().replaceAll(RegExp(r'/$'), '');

  bool get hasSession => sessionCookie != null && sessionCookie!.isNotEmpty;

  Map<String, String> _headers({bool jsonBody = true}) {
    final headers = <String, String>{};
    if (jsonBody) headers['Content-Type'] = 'application/json';
    if (sessionCookie != null && sessionCookie!.isNotEmpty) {
      headers['Cookie'] = sessionCookie!;
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final clean = path.startsWith('/') ? path : '/$path';
    final u = Uri.parse('$baseUrl$clean');
    if (query == null || query.isEmpty) return u;
    return u.replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http
        .post(
          _uri('/api/admin/auth/login'),
          headers: _headers(),
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    final data = _decodeMap(res.body);
    if (res.statusCode != 200) {
      throw ApiException(
        (data['error'] ?? 'Login failed (${res.statusCode})').toString(),
        statusCode: res.statusCode,
      );
    }

    final rawSetCookie = res.headers['set-cookie'];
    if (rawSetCookie != null && rawSetCookie.isNotEmpty) {
      final match = RegExp(r'ksr_admin_session=[^;]+').firstMatch(rawSetCookie);
      if (match != null) {
        sessionCookie = match.group(0);
      } else {
        sessionCookie = rawSetCookie.split(';').first;
      }
    }
    return data;
  }

  Future<void> logout() async {
    try {
      await http
          .post(_uri('/api/admin/auth/logout'), headers: _headers())
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // Ignore network error on logout
    } finally {
      sessionCookie = null;
    }
  }

  Future<Map<String, dynamic>?> checkMe() async {
    if (!hasSession) return null;
    final res = await http
        .get(_uri('/api/admin/auth/me'), headers: _headers(jsonBody: false))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 401) {
      sessionCookie = null;
      return null;
    }
    if (res.statusCode != 200) {
      throw ApiException('Session check failed (${res.statusCode})', statusCode: res.statusCode);
    }
    return _decodeMap(res.body);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
  }) async {
    final res = await http
        .get(_uri(path, query), headers: _headers(jsonBody: false))
        .timeout(const Duration(seconds: 15));
    return _handleResponse(res);
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final res = await http
        .post(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    final data = _handleResponse(res);
    onMutation?.call();
    return data;
  }

  Future<Map<String, dynamic>> putJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final res = await http
        .put(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    final data = _handleResponse(res);
    onMutation?.call();
    return data;
  }

  Future<Map<String, dynamic>> patchJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final res = await http
        .patch(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    final data = _handleResponse(res);
    onMutation?.call();
    return data;
  }

  Future<Map<String, dynamic>> deleteJson(String path) async {
    final res = await http
        .delete(_uri(path), headers: _headers(jsonBody: false))
        .timeout(const Duration(seconds: 15));
    final data = _handleResponse(res);
    onMutation?.call();
    return data;
  }

  Map<String, dynamic> _handleResponse(http.Response res) {
    if (res.statusCode == 401) {
      sessionCookie = null;
      onUnauthorized?.call();
      throw ApiException('Session expired. Please sign in again.', statusCode: 401);
    }
    final data = _decodeMap(res.body);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        (data['error'] ?? 'Request failed (${res.statusCode})').toString(),
        statusCode: res.statusCode,
      );
    }
    return data;
  }

  Map<String, dynamic> _decodeMap(String body) {
    if (body.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is List) return {'items': decoded};
      return {};
    } catch (_) {
      return {};
    }
  }
}
