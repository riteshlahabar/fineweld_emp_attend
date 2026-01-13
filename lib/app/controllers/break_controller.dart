import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../../utils/urls.dart';
import '../modules/auth/controllers/auth_controller.dart';


class BreakController {
  final AuthController _authController = AuthController();

  /// Start a break
  Future<Map<String, dynamic>> startBreak() async {
    final token = await _authController.getToken();
    final employeeId = await _authController.getEmployeeId();

    if (token == null || token.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Authentication token not found. Please login.',
        'statusCode': 401,
      };
    }

    if (employeeId == null) {
      return {
        'success': false,
        'message': 'Employee ID not found. Please login.',
        'statusCode': 400,
      };
    }

    try {
      final now = DateTime.now();
      final date = "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final time = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

      final url = Uri.parse(Urls.breakStart);
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final bodyMap = {
        'employee_id': employeeId,
        'date': date,
        'break_start': time,
      };

      debugPrint('Starting break: ${jsonEncode(bodyMap)}');

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(bodyMap),
      );

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      return _parseResponse(response);
    } catch (e, st) {
      debugPrint('Error starting break: $e\n$st');
      return {
        'success': false,
        'message': 'Error starting break: $e',
        'statusCode': 500,
      };
    }
  }

  /// End a break (resume work)
  Future<Map<String, dynamic>> endBreak() async {
    final token = await _authController.getToken();
    final employeeId = await _authController.getEmployeeId();

    if (token == null || token.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Authentication token not found. Please login.',
        'statusCode': 401,
      };
    }

    if (employeeId == null) {
      return {
        'success': false,
        'message': 'Employee ID not found. Please login.',
        'statusCode': 400,
      };
    }

    try {
      final now = DateTime.now();
      final time = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

      final url = Uri.parse(Urls.breakEnd);
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final bodyMap = {
        'employee_id': employeeId,
        'break_end': time,
      };

      debugPrint('Ending break: ${jsonEncode(bodyMap)}');

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(bodyMap),
      );

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      return _parseResponse(response);
    } catch (e, st) {
      debugPrint('Error ending break: $e\n$st');
      return {
        'success': false,
        'message': 'Error ending break: $e',
        'statusCode': 500,
      };
    }
  }

  /// Get break status (check if on break)
  Future<Map<String, dynamic>> getBreakStatus() async {
    final token = await _authController.getToken();
    final employeeId = await _authController.getEmployeeId();

    if (token == null || token.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Authentication token not found.',
        'statusCode': 401,
      };
    }

    if (employeeId == null) {
      return {
        'success': false,
        'message': 'Employee ID not found.',
        'statusCode': 400,
      };
    }

    try {
      final url = Uri.parse('${Urls.breakStatus}?employee_id=$employeeId');
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);
      return _parseResponse(response);
    } catch (e, st) {
      debugPrint('Error getting break status: $e\n$st');
      return {
        'success': false,
        'message': 'Error getting break status: $e',
        'statusCode': 500,
      };
    }
  }

  /// Parse HTTP response
  Future<Map<String, dynamic>> _parseResponse(http.Response response) async {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      try {
        final json = jsonDecode(response.body);
        return {
          'success': json['status'] ?? false,
          'message': json['message'] ?? 'Server error ${response.statusCode}',
          'data': json['data'],
          'statusCode': response.statusCode,
        };
      } catch (e) {
        return {
          'success': false,
          'message': 'Server returned status ${response.statusCode}',
          'data': null,
          'statusCode': response.statusCode,
        };
      }
    }

    try {
      final data = jsonDecode(response.body);
      return {
        'success': data['status'] ?? false,
        'message': data['message'] ?? '',
        'data': data['data'],
        'statusCode': response.statusCode,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Invalid JSON response',
        'data': null,
        'statusCode': response.statusCode,
      };
    }
  }
}
