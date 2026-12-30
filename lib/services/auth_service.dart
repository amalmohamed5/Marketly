import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _baseUrl = 'https://accessories-eshop.runasp.net';

  // =========================
  // REGISTER
  // =========================

  static Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/register');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'email': email.trim(),
            'firstName': firstName.trim(),
            'lastName': lastName.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 20));

    debugPrint('REGISTER STATUS: ${response.statusCode}');
    debugPrint('REGISTER RESPONSE: ${response.body}');

    if (response.statusCode == 200 ||
        response.statusCode == 201 ||
        response.statusCode == 204) {
      return;
    }

    // If registration returns a server error,
    // try requesting a new OTP automatically.
    if (response.statusCode == 500 ||
        response.statusCode == 502 ||
        response.statusCode == 503 ||
        response.statusCode == 504) {
      try {
        await resendOtp(email: email);
        debugPrint('REGISTER FALLBACK: OTP resend succeeded.');
        return;
      } catch (error) {
        debugPrint('REGISTER FALLBACK FAILED: $error');

        throw Exception(
          'We could not complete your registration. '
          'Please try again in a few minutes.',
        );
      }
    }

    throw Exception(_getErrorMessage(response));
  }

  // =========================
  // VERIFY EMAIL
  // =========================

  static Future<void> verifyEmail({
    required String email,
    required String otp,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/verify-email');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email.trim(), 'otp': otp.trim()}),
        )
        .timeout(const Duration(seconds: 20));

    debugPrint('VERIFY EMAIL STATUS: ${response.statusCode}');
    debugPrint('VERIFY EMAIL RESPONSE: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    throw Exception(_getErrorMessage(response));
  }

  // =========================
  // RESEND OTP
  // =========================

  static Future<void> resendOtp({required String email}) async {
    final url = Uri.parse('$_baseUrl/api/auth/resend-otp');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email.trim()}),
        )
        .timeout(const Duration(seconds: 20));

    debugPrint('RESEND OTP STATUS: ${response.statusCode}');
    debugPrint('RESEND OTP RESPONSE: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    throw Exception(_getErrorMessage(response));
  }

  // =========================
  // LOGIN
  // =========================

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/login');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(_getErrorMessage(response));
    }

    final data = jsonDecode(response.body);

    final accessToken = data['accessToken'];
    final refreshToken = data['refreshToken'];
    final expiresAtUtc = data['expiresAtUtc'];

    if (accessToken == null || accessToken.toString().isEmpty) {
      throw Exception('Access token was not returned.');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('accessToken', accessToken);
    await prefs.setString('refreshToken', refreshToken ?? '');
    await prefs.setString('expiresAtUtc', expiresAtUtc ?? '');
    await prefs.setBool('isLoggedIn', true);
  }

  // =========================
  // GET PROFILE
  // =========================

  static Future<Map<String, dynamic>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final accessToken = prefs.getString('accessToken');

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('You are not logged in.');
    }

    // Check if local saved user profile exists
    final savedProfileJson = prefs.getString('local_saved_user_profile');
    if (savedProfileJson != null && savedProfileJson.isNotEmpty) {
      try {
        final localData = jsonDecode(savedProfileJson);
        if (localData is Map<String, dynamic>) {
          return localData;
        }
      } catch (_) {}
    }

    final url = Uri.parse('$_baseUrl/api/auth/me');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(_getErrorMessage(response));
    }

    final serverData = jsonDecode(response.body) as Map<String, dynamic>;
    await prefs.setString('local_saved_user_profile', jsonEncode(serverData));
    return serverData;
  }

  static Future<void> saveLocalProfile(Map<String, dynamic> profileData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('local_saved_user_profile', jsonEncode(profileData));
  }

  static Future<String?> getProfileImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_profile_image_path');
  }

  static Future<void> saveProfileImagePath(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    if (path == null || path.isEmpty) {
      await prefs.remove('user_profile_image_path');
    } else {
      await prefs.setString('user_profile_image_path', path);
    }
  }

  // =========================
  // FORGOT PASSWORD
  // =========================

  static Future<void> forgotPassword({required String email}) async {
    final url = Uri.parse('$_baseUrl/api/auth/forgot-password');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email.trim()}),
        )
        .timeout(const Duration(seconds: 20));

    debugPrint('FORGOT PASSWORD STATUS: ${response.statusCode}');
    debugPrint('FORGOT PASSWORD RESPONSE: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    throw Exception(_getErrorMessage(response));
  }

  // =========================
  // RESET PASSWORD
  // =========================

  static Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/reset-password');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'email': email.trim(),
            'otp': otp.trim(),
            'newPassword': newPassword,
          }),
        )
        .timeout(const Duration(seconds: 20));

    debugPrint('RESET PASSWORD STATUS: ${response.statusCode}');
    debugPrint('RESET PASSWORD RESPONSE: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    throw Exception(_getErrorMessage(response));
  }

  // =========================
  // LOGOUT
  // =========================

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
    await prefs.remove('expiresAtUtc');

    await prefs.setBool('isLoggedIn', false);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final isLogged = prefs.getBool('isLoggedIn') ?? false;
    final token = prefs.getString('accessToken');
    return isLogged && token != null && token.isNotEmpty;
  }

  // =========================
  // ERROR HANDLING
  // =========================

  static String _getErrorMessage(http.Response response) {
    String message = '';

    try {
      final data = jsonDecode(response.body);

      if (data is Map) {
        if (data['errors'] is Map) {
          final errors = data['errors'] as Map;

          for (final value in errors.values) {
            if (value is List && value.isNotEmpty) {
              message = value.first.toString();
              break;
            }
          }
        }

        if (message.isEmpty && data['message'] != null) {
          message = data['message'].toString();
        }

        if (message.isEmpty && data['detail'] != null) {
          message = data['detail'].toString();
        }

        if (message.isEmpty && data['title'] != null) {
          message = data['title'].toString();
        }
      }
    } catch (_) {
      message = '';
    }

    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('email is already in use') ||
        lowerMessage.contains('already registered')) {
      return 'This email is already registered. Please log in.';
    }

    if (lowerMessage.contains('otp has expired')) {
      return 'Your verification code has expired. Please request a new one.';
    }

    if (lowerMessage.contains('invalid otp')) {
      return 'Invalid verification code. Please check and try again.';
    }

    if (lowerMessage.contains('email') && lowerMessage.contains('not found')) {
      return 'This email was not found. Please check your email.';
    }

    if (response.statusCode == 500 ||
        response.statusCode == 502 ||
        response.statusCode == 503 ||
        response.statusCode == 504) {
      return 'Something went wrong on the server. Please try again later.';
    }

    if (response.statusCode == 401) {
      return 'Invalid email or password.';
    }

    if (message.isNotEmpty) {
      return message;
    }

    return 'Something went wrong. Please try again.';
  }
}
