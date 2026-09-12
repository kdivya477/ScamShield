import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'report_details.dart';

class ScamAlertsScreen extends StatefulWidget {
  const ScamAlertsScreen({super.key});

  @override
  State<ScamAlertsScreen> createState() =>
      _ScamAlertsScreenState();
}

class _ScamAlertsScreenState extends State<ScamAlertsScreen> {
  late Future<List<dynamic>> _alertsFuture;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  // ============================================================
  // LOAD ALERTS
  // ============================================================

  void _loadAlerts() {
    _alertsFuture = ApiService.getLatestAlerts();
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refresh() async {
    setState(() {
      _loadAlerts();
    });

    try {
      await _alertsFuture;
    } catch (_) {
      // FutureBuilder will display the error.
    }
  }

  // ============================================================
  // OPEN REPORT DETAILS
  // ============================================================

  void _openReportDetails(int reportId) {
    if (reportId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open report details.'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportDetailsScreen(
          reportId: reportId,
        ),
      ),
    );
  }

  // ============================================================
  // RISK LEVEL
  // ============================================================

  String _getRiskLevel(int score) {
    if (score >= 75) {
      return 'Critical';
    } else if (score >= 50) {
      return 'High';
    } else if (score >= 25) {
      return 'Moderate';
    } else {
      return 'Low';
    }
  }

  // ============================================================
  // RISK COLOR
  // ============================================================

  Color _getRiskColor(int score) {
    if (score >= 75) {
      return Colors.red;
    } else if (score >= 50) {
      return Colors.orange;
    } else if (score >= 25) {
      return Colors.amber;
    } else {
      return Colors.green;
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Scam Alerts',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _loadAlerts();
              });
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _alertsFuture,
        builder: (context, snapshot) {
          // ======================================================
          // LOADING
          // ======================================================

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ======================================================
          // ERROR
          // ======================================================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Unable to load scam alerts',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _loadAlerts();
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          // ======================================================
          // GET ALERT DATA
          // ======================================================

          final alerts = snapshot.data ?? [];

          // ======================================================
          // EMPTY
          // ======================================================

          if (alerts.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.notifications_none,
                    size: 70,
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'No scam alerts available.',
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // ======================================================
          // ALERT LIST
          // ======================================================

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final rawAlert = alerts[index];

                if (rawAlert is! Map) {
                  return const SizedBox.shrink();
                }

                final alert = Map<String, dynamic>.from(rawAlert);

                final int reportId =
                    int.tryParse(
                      alert['id']?.toString() ?? '0',
                    ) ??
                    0;

                final String title =
                    alert['title']?.toString() ??
                    'Unknown Scam';

                final String description =
                    alert['description']?.toString() ??
                    '';

                final String category =
                    alert['category_name']?.toString() ??
                    'General';

                final int riskScore =
                    int.tryParse(
                      alert['risk_score']?.toString() ?? '0',
                    ) ??
                    0;

                final String riskLevel =
                    _getRiskLevel(riskScore);

                final String city =
                    alert['city']?.toString() ?? '';

                final String state =
                    alert['state']?.toString() ?? '';

                String location = '';

                if (city.isNotEmpty && state.isNotEmpty) {
                  location = '$city, $state';
                } else if (city.isNotEmpty) {
                  location = city;
                } else if (state.isNotEmpty) {
                  location = state;
                }

                final String createdAt =
                    alert['created_at']?.toString() ?? '';

                return _buildAlertCard(
                  reportId: reportId,
                  title: title,
                  description: description,
                  category: category,
                  riskScore: riskScore,
                  riskLevel: riskLevel,
                  location: location,
                  createdAt: createdAt,
                );
              },
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // ALERT CARD
  // ============================================================

  Widget _buildAlertCard({
    required int reportId,
    required String title,
    required String description,
    required String category,
    required int riskScore,
    required String riskLevel,
    required String location,
    required String createdAt,
  }) {
    final bool highRisk = riskScore >= 50;
    final Color riskColor = _getRiskColor(riskScore);

    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 3,
      child: InkWell(
        onTap: () {
          _openReportDetails(reportId);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================================
              // TITLE
              // ==================================================

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    highRisk
                        ? Icons.warning_rounded
                        : Icons.warning_amber_rounded,
                    size: 38,
                    color: riskColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ==================================================
              // DESCRIPTION
              // ==================================================

              Text(
                description.isEmpty
                    ? 'No description provided.'
                    : description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 12),

              // ==================================================
              // CATEGORY + RISK
              // ==================================================

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(
                      Icons.category,
                      size: 18,
                    ),
                    label: Text(category),
                  ),
                  Chip(
                    avatar: Icon(
                      Icons.warning,
                      size: 18,
                      color: riskColor,
                    ),
                    label: Text(
                      'Risk: $riskScore/100 • $riskLevel',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: riskColor,
                      ),
                    ),
                  ),
                ],
              ),

              // ==================================================
              // LOCATION
              // ==================================================

              if (location.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        location,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],

              // ==================================================
              // DATE
              // ==================================================

              if (createdAt.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        createdAt,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 10),

              // ==================================================
              // VERIFIED STATUS
              // ==================================================

              const Row(
                children: [
                  Icon(
                    Icons.verified,
                    size: 18,
                    color: Colors.green,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Verified Scam Alert',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    'View Details',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}