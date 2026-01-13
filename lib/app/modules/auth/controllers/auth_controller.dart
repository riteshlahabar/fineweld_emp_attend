import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../utils/urls.dart';


class AuthController {
  static const _tokenKey = 'auth_token';
  static const _employeeIdKey = 'employee_id';
  static const _employeeNameKey = 'employee_name';

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse(Urls.login);
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        try {
          final js = jsonDecode(response.body);
          return {'success': false, 'message': js['message'] ?? 'Login failed', 'raw': js};
        } catch (_) {
          return {'success': false, 'message': 'Login failed (status ${response.statusCode})', 'raw': response.body};
        }
      }

      final json = jsonDecode(response.body);

      // Locate token and profile in common shapes
      String? token;
      Map<String, dynamic> profile = {};

      if (json.containsKey('data') && json['data'] is Map) {
        final data = Map<String, dynamic>.from(json['data']);
        if (data.containsKey('token')) token = data['token']?.toString();
        if (data.containsKey('user') && data['user'] is Map) {
          profile = Map<String, dynamic>.from(data['user']);
        } else {
          profile = data;
        }
      }

      if (token == null && json.containsKey('token')) token = json['token']?.toString();
      if (profile.isEmpty && json.containsKey('user') && json['user'] is Map) {
        profile = Map<String, dynamic>.from(json['user']);
      }

      if (profile.isEmpty && json.isNotEmpty) {
        profile = Map<String, dynamic>.from(json);
      }

      if (token != null && token.trim().isNotEmpty) {
        await saveAuthData(token, profile);
      }

      return {'success': json['status'] ?? true, 'message': json['message'] ?? '', 'data': json['data'] ?? json, 'raw': json};
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}', 'raw': null};
    }
  }

  Future<bool> isLoggedIn() async {
    return (await getToken()) != null;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<int?> getEmployeeId() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_employeeIdKey)) {
      return prefs.getInt(_employeeIdKey);
    }
    return null;
  }

  Future<String?> getEmployeeName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_employeeNameKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_employeeIdKey);
    await prefs.remove(_employeeNameKey);
  }

  /// Save token and profile info (call after successful login).
  /// Tries to extract employee id and name from common JSON shapes.
  Future<void> saveAuthData(String token, Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);

    int? empId;
    if (profile.containsKey('employee_id')) {
      final v = profile['employee_id'];
      empId = (v is int) ? v : int.tryParse(v.toString());
    } else if (profile.containsKey('id')) {
      final v = profile['id'];
      empId = (v is int) ? v : int.tryParse(v.toString());
    } else if (profile.containsKey('user') && profile['user'] is Map && profile['user']['id'] != null) {
      final v = profile['user']['id'];
      empId = (v is int) ? v : int.tryParse(v.toString());
    }

    if (empId != null) {
      await prefs.setInt(_employeeIdKey, empId);
    }

    String? name;
    if (profile.containsKey('name')) {
      name = profile['name']?.toString();
    } else if (profile.containsKey('user') && profile['user'] is Map && profile['user']['name'] != null) {
      name = profile['user']['name']?.toString();
    } else if (profile.containsKey('full_name')) {
      name = profile['full_name']?.toString();
    }

    if (name != null && name.trim().isNotEmpty) {
      await prefs.setString(_employeeNameKey, name.trim());
    }
  }
}
