import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../../utils/urls.dart';
import '../../../models/client_visit_model.dart';
import '../../auth/controllers/auth_controller.dart';


class ClientVisitController {
  final AuthController _authController = AuthController();

  /// Save multiple client visits
  Future<Map<String, dynamic>> saveVisits(List<ClientVisit> visits) async {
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

    // Filter only valid visits
    final validVisits = visits.where((v) => v.isValid()).toList();

    if (validVisits.isEmpty) {
      return {
        'success': false,
        'message': 'No valid visits to save.',
        'statusCode': 400,
      };
    }

    try {
      final url = Uri.parse(Urls.clientVisitSave);
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final bodyMap = {
        'employee_id': employeeId,
        'visits': validVisits.map((v) => v.toJson()).toList(),
      };

      debugPrint('Saving visits: ${jsonEncode(bodyMap)}');

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(bodyMap),
      );

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      return _parseResponse(response);
    } catch (e, st) {
      debugPrint('Error saving visits: $e\n$st');
      return {
        'success': false,
        'message': 'Error saving visits: $e',
        'statusCode': 500,
      };
    }
  }

  /// Get visit history for employee
  Future<Map<String, dynamic>> getVisitHistory() async {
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
      final url = Uri.parse('${Urls.clientVisitList}?employee_id=$employeeId');
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);
      return _parseResponse(response);
    } catch (e, st) {
      debugPrint('Error getting visit history: $e\n$st');
      return {
        'success': false,
        'message': 'Error getting visit history: $e',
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
