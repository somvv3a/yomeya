import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:web/web.dart' as web;

import 'config.dart';

class ApiException implements Exception {
  final String message;
  final int? status;
  ApiException(this.message, [this.status]);
  @override
  String toString() => message;
}

/// A small, explicit Supabase client: auth (email + password) and PostgREST
/// reads/writes. Access is enforced by row level security in the database, so
/// this file never decides who may do what.
class Api {
  Api._();
  static final Api instance = Api._();

  static const _sessionKey = 'yomeya.session.v1';
  final _client = http.Client();

  String? _access;
  String? _refresh;
  DateTime? _expiresAt;

  bool get isSignedIn => _access != null;

  Map<String, String> _headers({bool json = true}) => {
        'apikey': AppConfig.supabaseAnonKey,
        'Authorization': 'Bearer ${_access ?? AppConfig.supabaseAnonKey}',
        if (json) 'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Uri _u(String path, [Map<String, String>? q]) => Uri.parse(
      '${AppConfig.supabaseUrl}$path${q == null || q.isEmpty ? '' : '?${_query(q)}'}');

  String _query(Map<String, String> q) => q.entries
      .map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
      .join('&');

  // ---------------------------------------------------------------- session

  void _storeSession(Map<String, dynamic> s) {
    _access = s['access_token'] as String?;
    _refresh = s['refresh_token'] as String?;
    final expiresIn = (s['expires_in'] as num?)?.toInt() ?? 3600;
    _expiresAt = DateTime.now().add(Duration(seconds: expiresIn - 60));
    try {
      web.window.localStorage
          .setItem(_sessionKey, jsonEncode({'access': _access, 'refresh': _refresh}));
    } catch (_) {}
  }

  void _clearSession() {
    _access = null;
    _refresh = null;
    _expiresAt = null;
    try {
      web.window.localStorage.removeItem(_sessionKey);
    } catch (_) {}
  }

  Future<bool> restoreSession() async {
    try {
      final raw = web.window.localStorage.getItem(_sessionKey);
      if (raw == null) return false;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      _access = m['access'] as String?;
      _refresh = m['refresh'] as String?;
      _expiresAt = DateTime.now().add(const Duration(seconds: 5));
      if (_access == null || _refresh == null) return false;
      await _refreshIfNeeded();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _refreshIfNeeded() async {
    final exp = _expiresAt;
    if (exp == null || DateTime.now().isBefore(exp)) return;
    final refresh = _refresh;
    if (refresh == null) return;
    try {
      final res = await _client
          .post(_u('/auth/v1/token', {'grant_type': 'refresh_token'}),
              headers: _headers(),
              body: jsonEncode({'refresh_token': refresh}))
          .timeout(const Duration(seconds: 20));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        _storeSession(jsonDecode(res.body) as Map<String, dynamic>);
      } else {
        _clearSession();
      }
    } catch (_) {
      // keep the old token; the next request will surface the real error
    }
  }

  Future<Map<String, dynamic>> signIn(String email, String password) async {
    final res = await _client
        .post(_u('/auth/v1/token', {'grant_type': 'password'}),
            headers: _headers(),
            body: jsonEncode({'email': email.trim(), 'password': password}))
        .timeout(const Duration(seconds: 25));
    final body = _decode(res.body);
    if (res.statusCode >= 300) {
      throw ApiException(_authMessage(body, res.statusCode), res.statusCode);
    }
    final map = body as Map<String, dynamic>;
    _storeSession(map);
    return map['user'] as Map<String, dynamic>? ?? {};
  }

  Future<Map<String, dynamic>> signUp(
      String email, String password, Map<String, dynamic> data) async {
    final res = await _client
        .post(_u('/auth/v1/signup'),
            headers: _headers(),
            body: jsonEncode({'email': email.trim(), 'password': password, 'data': data}))
        .timeout(const Duration(seconds: 25));
    final body = _decode(res.body);
    if (res.statusCode >= 300) {
      throw ApiException(_authMessage(body, res.statusCode), res.statusCode);
    }
    final map = body as Map<String, dynamic>;
    if (map['access_token'] != null) {
      _storeSession(map);
    }
    return map['user'] as Map<String, dynamic>? ?? map;
  }

  Future<void> signOut() async {
    try {
      await _client
          .post(_u('/auth/v1/logout'), headers: _headers())
          .timeout(const Duration(seconds: 10));
    } catch (_) {}
    _clearSession();
  }

  Future<String?> currentUserId() async {
    if (!isSignedIn) return null;
    await _refreshIfNeeded();
    final res = await _client
        .get(_u('/auth/v1/user'), headers: _headers())
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 300) {
      _clearSession();
      return null;
    }
    final body = _decode(res.body);
    if (body is Map<String, dynamic>) return body['id'] as String?;
    return null;
  }

  // ------------------------------------------------------------- rest calls

  Future<List<Map<String, dynamic>>> select(
      String table, Map<String, String> params) async {
    await _refreshIfNeeded();
    final res = await _client
        .get(_u('/rest/v1/$table', params), headers: _headers())
        .timeout(const Duration(seconds: 25));
    final body = _decode(res.body);
    if (res.statusCode >= 300) throw ApiException(_restMessage(body), res.statusCode);
    if (body is List) return body.cast<Map<String, dynamic>>();
    return const [];
  }

  Future<Map<String, dynamic>> insert(
      String table, Map<String, dynamic> row) async {
    await _refreshIfNeeded();
    final res = await _client
        .post(_u('/rest/v1/$table'),
            headers: {..._headers(), 'Prefer': 'return=representation'},
            body: jsonEncode(row))
        .timeout(const Duration(seconds: 25));
    final body = _decode(res.body);
    if (res.statusCode >= 300) throw ApiException(_restMessage(body), res.statusCode);
    if (body is List && body.isNotEmpty) {
      return body.first as Map<String, dynamic>;
    }
    return const {};
  }

  Future<void> update(
      String table, Map<String, String> filters, Map<String, dynamic> patch) async {
    await _refreshIfNeeded();
    final res = await _client
        .patch(_u('/rest/v1/$table', filters),
            headers: _headers(), body: jsonEncode(patch))
        .timeout(const Duration(seconds: 25));
    if (res.statusCode >= 300) {
      throw ApiException(_restMessage(_decode(res.body)), res.statusCode);
    }
  }

  Future<dynamic> rpc(String fn, Map<String, dynamic> args) async {
    await _refreshIfNeeded();
    final res = await _client
        .post(_u('/rest/v1/rpc/$fn'), headers: _headers(), body: jsonEncode(args))
        .timeout(const Duration(seconds: 25));
    final body = _decode(res.body);
    if (res.statusCode >= 300) throw ApiException(_restMessage(body), res.statusCode);
    return body;
  }

  // ------------------------------------------------------------------ parse

  dynamic _decode(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  String _restMessage(dynamic body) {
    if (body is Map) {
      return (body['message'] ?? body['details'] ?? body['hint'] ?? 'حصلت مشكلة في الاتصال')
          .toString();
    }
    return 'حصلت مشكلة في الاتصال';
  }

  String _authMessage(dynamic body, int status) {
    if (body is Map) {
      final msg = (body['msg'] ?? body['error_description'] ?? body['message'] ?? '')
          .toString();
      final code = (body['error_code'] ?? body['error'] ?? '').toString();
      if (code == 'invalid_credentials' || msg.contains('Invalid login')) {
        return 'الإيميل أو الباسورد غلط';
      }
      if (code == 'user_already_exists' || msg.contains('already registered')) {
        return 'الإيميل ده متسجل قبل كده، جرب تدخل بيه';
      }
      if (code == 'email_not_confirmed') {
        return 'لازم تأكد الإيميل الأول';
      }
      if (msg.isNotEmpty && !msg.startsWith('{')) return msg;
    }
    return 'مش عارفين ندخلك دلوقتي ($status)';
  }
}
