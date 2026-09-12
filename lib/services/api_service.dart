import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl =
      'http://localhost:8888/scamshield-api/api';

  static String? authToken;

  // ==========================================================
  // AUTHORIZATION HEADER
  // ==========================================================

  static Map<String, String> get authHeaders {
    if (authToken == null || authToken!.isEmpty) {
      return {};
    }

    return {
      'Authorization': 'Bearer $authToken',
    };
  }

  // ==========================================================
  // CHECK AUTHENTICATION
  // ==========================================================

  static void _requireAuthentication() {
    if (authToken == null || authToken!.isEmpty) {
      throw Exception(
        'Authentication token is missing. Please login again.',
      );
    }
  }

  // ==========================================================
  // RESTORE AUTHENTICATION TOKEN
  // ==========================================================

  static Future<void> restoreAuthToken() async {
    final prefs =
        await SharedPreferences.getInstance();

    authToken = prefs.getString('auth_token');

    debugPrint(
      'AUTH TOKEN RESTORED: '
      '${authToken != null && authToken!.isNotEmpty}',
    );
  }

  // ==========================================================
  // LOGIN
  // ==========================================================

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$baseUrl/auth/login.php',
        ),
        body: {
          'email': email,
          'password': password,
        },
      );

      debugPrint(
        'LOGIN STATUS: ${response.statusCode}',
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ?? 'Login failed',
        );
      }

      final token = data['data']?['token'];

      if (token == null ||
          token.toString().isEmpty) {
        throw Exception(
          'Authentication token was not returned by server.',
        );
      }

      authToken = token.toString();

      final prefs =
          await SharedPreferences.getInstance();

      await prefs.setString(
        'auth_token',
        authToken!,
      );

      debugPrint(
        'LOGIN TOKEN SAVED: true',
      );

      return Map<String, dynamic>.from(data);
    } catch (e) {
      throw Exception(
        'Unable to login: $e',
      );
    }
  }

  // ==========================================================
  // LOGOUT
  // ==========================================================

  static Future<void> logout() async {
    authToken = null;

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
  }

  // ==========================================================
  // GET ALL VERIFIED SCAM REPORTS
  // ==========================================================

  static Future<List<dynamic>> getReports() async {
    try {
      _requireAuthentication();

      final response = await http.get(
        Uri.parse(
          '$baseUrl/reports/list.php',
        ),
        headers: authHeaders,
      );

      debugPrint(
        'REPORTS STATUS: ${response.statusCode}',
      );

      debugPrint(
        'REPORTS RESPONSE: ${response.body}',
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to load reports',
        );
      }

      final reports = data['data'];

      if (reports is! List) {
        throw Exception(
          'Invalid reports data received from server.',
        );
      }

      return List<dynamic>.from(reports);
    } catch (e) {
      throw Exception(
        'Unable to load reports: $e',
      );
    }
  }

  // ==========================================================
  // GET MY REPORTS
  // ==========================================================

  static Future<List<dynamic>> getMyReports() async {
    try {
      _requireAuthentication();

      final response = await http.get(
        Uri.parse(
          '$baseUrl/reports/my_reports.php',
        ),
        headers: authHeaders,
      );

      debugPrint(
        'MY REPORTS STATUS: ${response.statusCode}',
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to load your reports',
        );
      }

      final reports = data['data'];

      if (reports is! List) {
        return [];
      }

      return List<dynamic>.from(reports);
    } catch (e) {
      throw Exception(
        'Unable to load your reports: $e',
      );
    }
  }

  // ==========================================================
  // GET REPORT DETAILS
  // ==========================================================

  static Future<Map<String, dynamic>> getReportDetails(
    int reportId,
  ) async {
    try {
      _requireAuthentication();

      final response = await http.get(
        Uri.parse(
          '$baseUrl/reports/details.php?id=$reportId',
        ),
        headers: authHeaders,
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to load report details',
        );
      }

      return Map<String, dynamic>.from(
        data['data'] ?? {},
      );
    } catch (e) {
      throw Exception(
        'Unable to load report details: $e',
      );
    }
  }

  // ==========================================================
  // CREATE SCAM REPORT
  // ==========================================================

  static Future<Map<String, dynamic>> createReport({
    required int userId,
    required int categoryId,
    required String title,
    required String description,
    String? phoneNumber,
    String? website,
    String? email,
    String? upiId,
    String? city,
    String? state,
    double? lossAmount,
  }) async {
    try {
      _requireAuthentication();

      final response = await http.post(
        Uri.parse(
          '$baseUrl/reports/create.php',
        ),
        headers: {
          'Authorization': 'Bearer $authToken',
        },
        body: {
          'category_id': categoryId.toString(),
          'title': title,
          'description': description,
          'phone_number': phoneNumber ?? '',
          'website': website ?? '',
          'email': email ?? '',
          'upi_id': upiId ?? '',
          'city': city ?? '',
          'state': state ?? '',
          'loss_amount':
              lossAmount?.toString() ?? '',
        },
      );

      debugPrint(
        'CREATE REPORT STATUS: ${response.statusCode}',
      );

      debugPrint(
        'CREATE REPORT RESPONSE: ${response.body}',
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to submit report',
        );
      }

      return Map<String, dynamic>.from(data);
    } catch (e) {
      throw Exception(
        'Unable to submit report: $e',
      );
    }
  }

  // ==========================================================
  // GET PENDING REPORTS
  // ==========================================================

  static Future<List<dynamic>> getPendingReports() async {
    try {
      _requireAuthentication();

      final response = await http.get(
        Uri.parse(
          '$baseUrl/admin/pending_reports.php',
        ),
        headers: authHeaders,
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to load pending reports',
        );
      }

      return List<dynamic>.from(
        data['data'] ?? [],
      );
    } catch (e) {
      throw Exception(
        'Unable to load pending reports: $e',
      );
    }
  }

  // ==========================================================
  // VERIFY REPORT
  // ==========================================================

  static Future<Map<String, dynamic>> verifyReport(
    int reportId,
  ) async {
    try {
      _requireAuthentication();

      final response = await http.post(
        Uri.parse(
          '$baseUrl/admin/verify_report.php',
        ),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'report_id': reportId,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to verify report',
        );
      }

      return Map<String, dynamic>.from(data);
    } catch (e) {
      throw Exception(
        'Unable to verify report: $e',
      );
    }
  }

  // ==========================================================
  // REJECT REPORT
  // ==========================================================

  static Future<Map<String, dynamic>> rejectReport(
    int reportId,
  ) async {
    try {
      _requireAuthentication();

      final response = await http.post(
        Uri.parse(
          '$baseUrl/admin/reject_report.php',
        ),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'report_id': reportId,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to reject report',
        );
      }

      return Map<String, dynamic>.from(data);
    } catch (e) {
      throw Exception(
        'Unable to reject report: $e',
      );
    }
  }

  // ==========================================================
  // CHECK WEBSITE RISK
  // ==========================================================

  static Future<Map<String, dynamic>> checkWebsite(
    String url,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$baseUrl/website/check.php',
        ),
        body: {
          'url': url,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Website analysis failed',
        );
      }

      return Map<String, dynamic>.from(
        data['data'] ?? {},
      );
    } catch (e) {
      throw Exception(
        'Unable to check website: $e',
      );
    }
  }

  // ==========================================================
  // CHECK PHONE NUMBER RISK
  // ==========================================================

  static Future<Map<String, dynamic>> checkPhoneNumber(
    String phone,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$baseUrl/phone/check.php',
        ),
        body: {
          'phone': phone,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Phone number analysis failed',
        );
      }

      return Map<String, dynamic>.from(
        data['data'] ?? {},
      );
    } catch (e) {
      throw Exception(
        'Unable to check phone number: $e',
      );
    }
  }

  // ==========================================================
  // GET SCAM STATISTICS
  // ==========================================================

  static Future<Map<String, dynamic>> getStatistics() async {
    try {
      _requireAuthentication();

      final response = await http.get(
        Uri.parse(
          '$baseUrl/reports/statistics.php',
        ),
        headers: authHeaders,
      );

      debugPrint(
        'STATISTICS STATUS: ${response.statusCode}',
      );

      debugPrint(
        'STATISTICS RESPONSE: ${response.body}',
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to load statistics',
        );
      }

      final statistics = data['data'];

      if (statistics is! Map) {
        throw Exception(
          'Invalid statistics data received from server.',
        );
      }

      return Map<String, dynamic>.from(
        statistics,
      );
    } catch (e) {
      throw Exception(
        'Unable to load statistics: $e',
      );
    }
  }

  // ==========================================================
  // GET LOCATION STATISTICS
  // ==========================================================

  static Future<Map<String, dynamic>>
      getLocationStatistics() async {
    try {
      _requireAuthentication();

      final response = await http.get(
        Uri.parse(
          '$baseUrl/reports/location_statistics.php',
        ),
        headers: authHeaders,
      );

      debugPrint(
        'LOCATION STATUS: ${response.statusCode}',
      );

      debugPrint(
        'LOCATION RESPONSE: ${response.body}',
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to load location statistics',
        );
      }

      final locations = data['data'];

      if (locations is! Map) {
        throw Exception(
          'Invalid location data received from server.',
        );
      }

      return Map<String, dynamic>.from(
        locations,
      );
    } catch (e) {
      throw Exception(
        'Unable to load location statistics: $e',
      );
    }
  }

  // ==========================================================
  // GET LATEST SCAM ALERTS
  // ==========================================================

  static Future<List<dynamic>> getLatestAlerts() async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/alerts/latest.php',
        ),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP Error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['message'] ??
              'Failed to load scam alerts',
        );
      }

      return List<dynamic>.from(
        data['data'] ?? [],
      );
    } catch (e) {
      throw Exception(
        'Unable to load scam alerts: $e',
      );
    }
  }
}