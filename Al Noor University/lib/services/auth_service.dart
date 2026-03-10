import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../utils/constants.dart';

class AuthService {
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  // ── Login ──────────────────────────────────────────────────
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // Save token and user locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, data['token']);
        await prefs.setString(_userKey, jsonEncode(data['user']));
        return {'success': true, 'user': UserModel.fromJson(data['user'])};
      } else {
        return {'success': false, 'message': data['message'] ?? 'خطأ في تسجيل الدخول'};
      }
    } catch (e) {
      return {'success': false, 'message': 'تعذر الاتصال بالخادم. تأكد من تشغيل الـ Backend.'};
    }
  }

  // ── Logout ─────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // ── Get saved token ────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // ── Get saved user ─────────────────────────────────────────
  Future<UserModel?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;
    return UserModel.fromJson(jsonDecode(userJson));
  }

  // ── Check if logged in ─────────────────────────────────────
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ── Register (admin only) ──────────────────────────────────
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String role = 'student',
  }) async {
    try {
      final token = await getToken();
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'name': name, 'email': email, 'password': password, 'role': role}),
      );

      final data = jsonDecode(response.body);
      return {'success': data['success'] ?? false, 'message': data['message'] ?? ''};
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الاتصال بالخادم.'};
    }
  }

  // ── Update profile (name / password) ──────────────────────
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? currentPassword,
    String? newPassword,
  }) async {
    try {
      final token = await getToken();
      final body = <String, dynamic>{};
      if (name != null && name.isNotEmpty) body['name'] = name;
      if (currentPassword != null && currentPassword.isNotEmpty) body['currentPassword'] = currentPassword;
      if (newPassword != null && newPassword.isNotEmpty) body['newPassword'] = newPassword;

      final response = await http.put(
        Uri.parse('${AppConfig.baseUrl}/auth/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        // Refresh locally cached user
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userKey, jsonEncode(data['user']));
        return {'success': true, 'message': data['message'] ?? 'تم التحديث'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'حدث خطأ'};
      }
    } catch (e) {
      return {'success': false, 'message': 'تعذر الاتصال بالخادم.'};
    }
  }
}
