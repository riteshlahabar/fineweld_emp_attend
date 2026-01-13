import 'dart:convert';


import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

import '../../../../utils/urls.dart';
import '../modules/auth/controllers/auth_controller.dart';
import 'location_controller.dart';




class AttendanceController {
  final LocationController _locationController = LocationController();
  final AuthController _authController = AuthController();

  /// Get current GPS position
  Future<Position?> getCurrentLocation() {
    return _locationController.getCurrentPosition();
  }

  /// Convert lat/long to address
  Future<String> getAddressFromCoordinates(double latitude, double longitude) {
    return _locationController.getAddressFromCoordinates(latitude, longitude);
  }

  /// Internal helper to safely parse HTTP responses
  Future<Map<String, dynamic>> _parseResponse(http.Response response) async {    

    if (response.statusCode < 200 || response.statusCode >= 300) {
      try {
        final json = jsonDecode(response.body);
        return {
          'success': json['status'] ?? false,
          'message': json['message'] ?? 'Server error ${response.statusCode}',
          'data': json['data'],
          'statusCode': response.statusCode,
          'raw': response.body,
        };
      } catch (e) {
        return {
          'success': false,
          'message': 'Server returned status ${response.statusCode}',
          'data': null,
          'statusCode': response.statusCode,
          'raw': response.body,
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
        'raw': response.body,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Invalid JSON response',
        'data': null,
        'statusCode': response.statusCode,
        'raw': response.body,
      };
    }
  }

  /// CHECK-IN (send employee_id, date, clock_in, location_in)
  Future<Map<String, dynamic>> checkIn() async {
    final position = await getCurrentLocation();
    if (position == null) {
      return {'success': false, 'message': 'Location permission denied'};
    }

    final address = await getAddressFromCoordinates(position.latitude, position.longitude);

    final token = await _authController.getToken();
    final employeeId = await _authController.getEmployeeId();

    

    if (token == null || token.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Authentication token not found. Please login.',
        'data': null,
        'statusCode': 401,
      };
    }
    if (employeeId == null) {
      return {
        'success': false,
        'message': 'Employee id not found. Please login.',
        'data': null,
        'statusCode': 400,
      };
    }

    final now = DateTime.now();
    final date =
        "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final time =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

    final url = Uri.parse(Urls.attendanceCheckIn);
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final bodyMap = {
      'employee_id': employeeId,
      'date': date,
      'clock_in': time,
      'location_in': address,
    };

    final response = await http.post(url, headers: headers, body: jsonEncode(bodyMap));
    return await _parseResponse(response);
  }

  /// CHECK-OUT (send employee_id, date, clock_out, location_out)
  Future<Map<String, dynamic>> checkOut() async {
    final position = await getCurrentLocation();
    if (position == null) {
      return {'success': false, 'message': 'Location permission denied'};
    }

    final address = await getAddressFromCoordinates(position.latitude, position.longitude);

    final token = await _authController.getToken();
    final employeeId = await _authController.getEmployeeId();

    

    if (token == null || token.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Authentication token not found. Please login.',
        'data': null,
        'statusCode': 401,
      };
    }
    if (employeeId == null) {
      return {
        'success': false,
        'message': 'Employee id not found. Please login.',
        'data': null,
        'statusCode': 400,
      };
    }

    final now = DateTime.now();
    final date =
        "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final time =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

    final url = Uri.parse(Urls.attendanceCheckOut);
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final bodyMap = {
      'employee_id': employeeId,
      'date': date,
      'clock_out': time,
      'location_out': address,
    };

    final response = await http.post(url, headers: headers, body: jsonEncode(bodyMap));
    return await _parseResponse(response);
  }

  /// GET ATTENDANCE STATUS
Future<Map<String, dynamic>> getStatus() async {
  final token = await _authController.getToken();
  final employeeId = await _authController.getEmployeeId();

  if (token == null || token.trim().isEmpty) {
    return {
      'success': false,
      'attendance_status': 'checked_out',
      'message': 'Authentication token not found. Please login.',
      'data': null,
      'statusCode': 401,
    };
  }
  
  if (employeeId == null) {
    return {
      'success': false,
      'attendance_status': 'checked_out',
      'message': 'Employee ID not found. Please login.',
      'data': null,
      'statusCode': 400,
    };
  }

  // Fix: Convert employeeId to String for query parameters
  final url = Uri.parse(Urls.attendanceStatus).replace(
    queryParameters: {
      'employee_id': employeeId.toString(),
    },
  );
  
  debugPrint('Request URL: $url');
  
  final headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

  try {
    final response = await http.get(url, headers: headers);
    debugPrint('Response Status: ${response.statusCode}');
    debugPrint('Response Body: ${response.body}');
    
    final parsed = await _parseResponse(response);
    
    return {
      'success': parsed['success'] ?? false,
      'attendance_status': parsed['data'] != null 
          ? (parsed['data']['status'] ?? 'checked_out') 
          : 'checked_out',
      'data': parsed['data'],
      'message': parsed['message'],
      'statusCode': parsed['statusCode'],
      'raw': parsed['raw'],
    };
  } catch (e, st) {
    debugPrint('Error in getStatus: $e\n$st');
    return {
      'success': false,
      'attendance_status': 'checked_out',
      'message': 'Error getting status: $e',
      'data': null,
      'statusCode': 500,
    };
  }
}

}
