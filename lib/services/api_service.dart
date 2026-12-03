import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  // GET ALL VERIFIED SCAM REPORTS
  // ==========================================================

  static Future<List<dynamic>> getReports() async {
    try {
      final client = Supabase.instance.client;
      if (client.auth.currentUser == null) {
        throw Exception('Please login to view reports.');
      }

      final rows = await client
          .from('scam_reports')
          .select('*, scam_categories(name)')
          .eq('status', 'verified')
          .order('created_at', ascending: false);

      return rows.map((row) {
        final category = row['scam_categories'];
        return {
          ...row,
          'category_name': category is Map ? category['name'] : 'Unknown',
        };
      }).toList();
    } catch (e) {
      throw Exception('Unable to load reports: $e');
    }
  }

  // ==========================================================
  // GET MY REPORTS
  // ==========================================================

  static Future<List<dynamic>> getMyReports() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        throw Exception('Please login to view your reports.');
      }

      final rows = await client
          .from('scam_reports')
          .select('*, scam_categories(name)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return rows.map((row) {
        final category = row['scam_categories'];
        return {
          ...row,
          'category_name': category is Map ? category['name'] : 'Unknown',
        };
      }).toList();
    } catch (e) {
      throw Exception('Unable to load your reports: $e');
    }
  }

  // ==========================================================
  // GET REPORT DETAILS
  // ==========================================================

  static Future<Map<String, dynamic>> getReportDetails(int reportId) async {
    try {
      final client = Supabase.instance.client;
      if (client.auth.currentUser == null) {
        throw Exception('Please login to view report details.');
      }

      final row = await client
          .from('scam_reports')
          .select('*, scam_categories(name)')
          .eq('id', reportId)
          .maybeSingle();

      if (row == null) {
        throw Exception('Report not found or access denied.');
      }

      final category = row['scam_categories'];
      return {
        ...row,
        'category_name': category is Map ? category['name'] : 'Unknown',
      };
    } catch (e) {
      throw Exception('Unable to load report details: $e');
    }
  }

  // ==========================================================
  // CREATE SCAM REPORT
  // ==========================================================

  static Future<Map<String, dynamic>> createReport({
    required String userId,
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
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      if (user == null) {
        throw Exception('Please login before submitting a report.');
      }

      final inserted = await client
          .from('scam_reports')
          .insert({
            'user_id': user.id,
            'category_id': categoryId,
            'title': title,
            'description': description,
            'phone_number': phoneNumber,
            'website': website,
            'email': email,
            'upi_id': upiId,
            'city': city,
            'state': state,
            'loss_amount': lossAmount,
            'status': 'pending',
          })
          .select('id')
          .single();

      return {
        'success': true,
        'data': {'report_id': inserted['id']},
      };
    } catch (e) {
      throw Exception('Unable to submit report: $e');
    }
  }

  // ==========================================================
  // GET PENDING REPORTS
  // ==========================================================

  static Future<List<dynamic>> getPendingReports() async {
    try {
      final client = Supabase.instance.client;
      if (client.auth.currentUser == null) {
        throw Exception('Please login first.');
      }

      final rows = await client
          .from('scam_reports')
          .select('*, scam_categories(name)')
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return rows.map((row) {
        final category = row['scam_categories'];
        return {
          ...row,
          'category_name': category is Map ? category['name'] : 'Unknown',
        };
      }).toList();
    } catch (e) {
      throw Exception('Unable to load pending reports: $e');
    }
  }

  // ==========================================================
  // VERIFY REPORT
  // ==========================================================

  static Future<Map<String, dynamic>> verifyReport(int reportId) async {
    try {
      final client = Supabase.instance.client;
      if (client.auth.currentUser == null) {
        throw Exception('Please login first.');
      }

      final row = await client
          .from('scam_reports')
          .update({'status': 'verified'})
          .eq('id', reportId)
          .eq('status', 'pending')
          .select()
          .maybeSingle();

      if (row == null) {
        throw Exception(
          'Report not found, already processed, or admin access denied.',
        );
      }

      return {'success': true, 'data': row};
    } catch (e) {
      throw Exception('Unable to verify report: $e');
    }
  }

  // ==========================================================
  // REJECT REPORT
  // ==========================================================

  static Future<Map<String, dynamic>> rejectReport(int reportId) async {
    try {
      final client = Supabase.instance.client;
      if (client.auth.currentUser == null) {
        throw Exception('Please login first.');
      }

      final row = await client
          .from('scam_reports')
          .update({'status': 'rejected'})
          .eq('id', reportId)
          .eq('status', 'pending')
          .select()
          .maybeSingle();

      if (row == null) {
        throw Exception(
          'Report not found, already processed, or admin access denied.',
        );
      }

      return {'success': true, 'data': row};
    } catch (e) {
      throw Exception('Unable to reject report: $e');
    }
  }

  // ==========================================================
  // CHECK WEBSITE RISK
  // ==========================================================

  static Future<Map<String, dynamic>> checkWebsite(String url) async {
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'check-website',
        body: {'url': url},
      );

      final result = Map<String, dynamic>.from(response.data);

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Website analysis failed');
      }

      return Map<String, dynamic>.from(result['data'] ?? {});
    } catch (e) {
      throw Exception('Unable to check website: $e');
    }
  }

  // ==========================================================
  // CHECK PHONE NUMBER RISK
  // ==========================================================

  static Future<Map<String, dynamic>> checkPhoneNumber(String phone) async {
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'check-phone',
        body: {'phone': phone},
      );

      final result = Map<String, dynamic>.from(response.data);

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Phone number analysis failed');
      }

      return Map<String, dynamic>.from(result['data'] ?? {});
    } catch (e) {
      throw Exception('Unable to check phone number: $e');
    }
  }

  // ==========================================================
  // GET SCAM STATISTICS
  // ==========================================================

  static Future<Map<String, dynamic>> getStatistics() async {
    try {
      final client = Supabase.instance.client;

      if (client.auth.currentUser == null) {
        throw Exception('Authentication required.');
      }

      final reports = await client
          .from('scam_reports')
          .select('category_id,status,risk_score,loss_amount');

      final categories = await client.from('scam_categories').select('id,name');

      int toInt(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

      double toDouble(dynamic value) =>
          double.tryParse(value?.toString() ?? '') ?? 0.0;

      int total = 0;
      int pending = 0;
      int verified = 0;
      int rejected = 0;
      int highRisk = 0;
      double totalLoss = 0;

      final categoryCounts = <String, int>{};

      for (final item in reports) {
        final row = Map<String, dynamic>.from(item as Map);

        total++;

        final status = row['status']?.toString() ?? '';
        if (status == 'pending') pending++;
        if (status == 'verified') verified++;
        if (status == 'rejected') rejected++;

        if (toInt(row['risk_score']) >= 70) {
          highRisk++;
        }

        totalLoss += toDouble(row['loss_amount']);

        final categoryId = row['category_id']?.toString();
        if (categoryId != null) {
          categoryCounts[categoryId] = (categoryCounts[categoryId] ?? 0) + 1;
        }
      }

      final categoryStatistics = <Map<String, dynamic>>[];

      for (final item in categories) {
        final category = Map<String, dynamic>.from(item as Map);
        final id = category['id']?.toString() ?? '';
        final count = categoryCounts[id] ?? 0;

        if (count > 0) {
          categoryStatistics.add({
            'category': category['name']?.toString() ?? 'Unknown',
            'report_count': count,
          });
        }
      }

      categoryStatistics.sort(
        (a, b) =>
            (b['report_count'] as int).compareTo(a['report_count'] as int),
      );

      return {
        'total_reports': total,
        'pending_reports': pending,
        'verified_reports': verified,
        'rejected_reports': rejected,
        'high_risk_reports': highRisk,
        'total_loss': totalLoss,
        'category_statistics': categoryStatistics,
        'status_statistics': {
          'pending': pending,
          'verified': verified,
          'rejected': rejected,
        },
      };
    } catch (e) {
      throw Exception('Unable to load statistics: $e');
    }
  }

  // ==========================================================
  // GET LOCATION STATISTICS
  // ==========================================================

  static Future<Map<String, dynamic>> getLocationStatistics() async {
    try {
      final client = Supabase.instance.client;

      if (client.auth.currentUser == null) {
        throw Exception('Authentication required.');
      }

      final reports = await client
          .from('scam_reports')
          .select('city,state,risk_score,loss_amount');

      int toInt(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

      double toDouble(dynamic value) =>
          double.tryParse(value?.toString() ?? '') ?? 0.0;

      final cityGroups = <String, Map<String, dynamic>>{};
      final stateGroups = <String, Map<String, dynamic>>{};

      for (final item in reports) {
        final row = Map<String, dynamic>.from(item as Map);

        final city = row['city']?.toString().trim() ?? '';
        final state = row['state']?.toString().trim() ?? '';
        final loss = toDouble(row['loss_amount']);
        final highRisk = toInt(row['risk_score']) >= 70 ? 1 : 0;

        if (city.isNotEmpty) {
          final key = '$city|||$state';
          final group = cityGroups.putIfAbsent(
            key,
            () => {
              'city': city,
              'state': state,
              'report_count': 0,
              'total_loss': 0.0,
              'high_risk_reports': 0,
            },
          );

          group['report_count'] = (group['report_count'] as int) + 1;
          group['total_loss'] = (group['total_loss'] as double) + loss;
          group['high_risk_reports'] =
              (group['high_risk_reports'] as int) + highRisk;
        }

        if (state.isNotEmpty) {
          final group = stateGroups.putIfAbsent(
            state,
            () => {
              'state': state,
              'report_count': 0,
              'total_loss': 0.0,
              'high_risk_reports': 0,
            },
          );

          group['report_count'] = (group['report_count'] as int) + 1;
          group['total_loss'] = (group['total_loss'] as double) + loss;
          group['high_risk_reports'] =
              (group['high_risk_reports'] as int) + highRisk;
        }
      }

      final cityStatistics = cityGroups.values.toList()
        ..sort(
          (a, b) =>
              (b['report_count'] as int).compareTo(a['report_count'] as int),
        );

      final stateStatistics = stateGroups.values.toList()
        ..sort(
          (a, b) =>
              (b['report_count'] as int).compareTo(a['report_count'] as int),
        );

      return {
        'city_statistics': cityStatistics,
        'state_statistics': stateStatistics,
      };
    } catch (e) {
      throw Exception('Unable to load location statistics: $e');
    }
  }

  // ==========================================================
  // GET LATEST SCAM ALERTS
  // ==========================================================

  static Future<List<dynamic>> getLatestAlerts() async {
    try {
      final client = Supabase.instance.client;

      if (client.auth.currentUser == null) {
        throw Exception('Authentication required.');
      }

      final response = await client
          .from('scam_reports')
          .select(
            'id,title,description,phone_number,website,email,upi_id,'
            'city,state,risk_score,status,created_at,scam_categories(name)',
          )
          .eq('status', 'verified')
          .order('id', ascending: false)
          .limit(20);

      return response.map((item) {
        final row = Map<String, dynamic>.from(item);
        final category = row['scam_categories'];

        row['category_name'] = category is Map
            ? category['name']?.toString() ?? 'Unknown'
            : 'Unknown';

        return row;
      }).toList();
    } catch (e) {
      throw Exception('Unable to load scam alerts: $e');
    }
  }
}
