import 'dart:convert';

import 'package:flutter_application_1/configs/api_config.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthController {
  AuthController._();

  static const _tokenKey = 'auth_token';
  static const _usernameKey = 'auth_username';
  static const _emailKey = 'auth_email';
  static String? _token;
  static String? _username;
  static String? _email;

  static bool get isSignedIn => _token != null;
  static String? get token => _token;
  static String? get currentUsername => _username;
  static String? get currentEmail => _email;

  static Future<void> restoreSession() async {
    final preferences = await SharedPreferences.getInstance();
    _token = preferences.getString(_tokenKey);
    _username = preferences.getString(_usernameKey);
    _email = preferences.getString(_emailKey);
    if (_token == null) return;

    try {
      final response = await http
          .get(
            Uri.parse('$apiBaseUrl/auth.php'),
            headers: {'Authorization': 'Bearer $_token'},
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final body = _decodeResponse(response.body);
        await _saveUser(body['data']['user'] as Map<String, dynamic>);
      } else if (response.statusCode == 401) {
        await _clearSession();
      }
    } catch (_) {
      // Keep the cached session if the API is temporarily unreachable.
    }
  }

  static Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$apiBaseUrl/auth.php'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'action': 'register',
            'username': username.trim(),
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 12));
    await _acceptSessionResponse(response, expectedStatus: 201);
  }

  static Future<void> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$apiBaseUrl/auth.php'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'action': 'login',
            'username_or_email': usernameOrEmail.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 12));
    await _acceptSessionResponse(response, expectedStatus: 200);
  }

  static Future<void> logout() async {
    final token = _token;
    try {
      if (token != null) {
        await http
            .post(
              Uri.parse('$apiBaseUrl/auth.php'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode({'action': 'logout'}),
            )
            .timeout(const Duration(seconds: 8));
      }
    } catch (_) {
      // Always clear the local session even if the API is unavailable.
    } finally {
      await _clearSession();
    }
  }

  static Future<void> _acceptSessionResponse(
    http.Response response, {
    required int expectedStatus,
  }) async {
    final body = _decodeResponse(response.body);
    if (response.statusCode != expectedStatus) {
      throw Exception(body['error'] as String? ?? 'Authentication failed.');
    }

    final data = body['data'] as Map<String, dynamic>;
    _token = data['token'] as String;
    await _saveUser(data['user'] as Map<String, dynamic>);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_tokenKey, _token!);
  }

  static Future<void> _saveUser(Map<String, dynamic> user) async {
    _username = user['username'] as String;
    _email = user['email'] as String;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_usernameKey, _username!);
    await preferences.setString(_emailKey, _email!);
  }

  static Future<void> _clearSession() async {
    _token = null;
    _username = null;
    _email = null;
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tokenKey);
    await preferences.remove(_usernameKey);
    await preferences.remove(_emailKey);
  }

  static Map<String, dynamic> _decodeResponse(String responseBody) {
    try {
      return jsonDecode(responseBody) as Map<String, dynamic>;
    } on FormatException {
      throw Exception('The API returned an invalid response.');
    }
  }
}
