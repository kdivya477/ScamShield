import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'report_details.dart';

class MyReports extends StatefulWidget {
  const MyReports({
    super.key,
  });

  @override
  State<MyReports> createState() => _MyReportsState();
}

class _MyReportsState extends State<MyReports> {
  late Future<List<dynamic>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    _reportsFuture = ApiService.getMyReports();
  }

  Future<void> _refreshReports() async {
    setState(() {
      _loadReports();
    });

    await _reportsFuture;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return Colors.green;

      case 'rejected':
        return Colors.red;

      case 'pending':
        return Colors.orange;

      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return Icons.verified;

      case 'rejected':
        return Icons.cancel;

      case 'pending':
        return Icons.pending;

      default:
        return Icons.help;
    }
  }

  String _getRiskLevel(dynamic score) {
    final int riskScore =
        int.tryParse(score.toString()) ?? 0;

    if (riskScore >= 75) {
      return 'Critical';
    } else if (riskScore >= 50) {
      return 'High';
    } else if (riskScore >= 25) {
      return 'Moderate';
    }

    return 'Low';
  }

  Color _getRiskColor(dynamic score) {
    final int riskScore =
        int.tryParse(score.toString()) ?? 0;

    if (riskScore >= 75) {
      return Colors.red;
    } else if (riskScore >= 50) {
      return Colors.orange;
    } else if (riskScore >= 25) {
      return Colors.amber;
    }

    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Reports',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Unable to load your reports',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _loadReports();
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

          // Get reports
          final reports = snapshot.data ?? [];

          // No reports
          if (reports.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshReports,
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Icon(
                    Icons.report_off,
                    size: 70,
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: Text(
                      'You have not submitted any reports yet.',
                      style: TextStyle(
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          // Display reports
          return RefreshIndicator(
            onRefresh: _refreshReports,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report =
                    Map<String, dynamic>.from(
                  reports[index],
                );

                // Report ID
                final int reportId =
                    int.tryParse(
                          report['id']?.toString() ?? '0',
                        ) ??
                        0;

                // Title
                final String title =
                    report['title']?.toString() ??
                        'Untitled Report';

                // Category
                final String category =
                    report['category_name']?.toString() ??
                        'Unknown Category';

                // Status
                final String status =
                    report['status']?.toString() ??
                        'unknown';

                // Risk score
                final dynamic riskScore =
                    report['risk_score'] ?? 0;

                // Created date
                final String createdAt =
                    report['created_at']?.toString() ??
                        '';

                final Color statusColor =
                    _getStatusColor(status);

                final IconData statusIcon =
                    _getStatusIcon(status);

                final Color riskColor =
                    _getRiskColor(riskScore);

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(
                    bottom: 15,
                  ),
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(12),
                    onTap: () {
                      if (reportId <= 0) {
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ReportDetailsScreen(
                            reportId: reportId,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding:
                          const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          // Title
                          Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.report_problem,
                                size: 35,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  title,
                                  style:
                                      const TextStyle(
                                    fontSize: 18,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Category
                          Row(
                            children: [
                              const Icon(
                                Icons.category,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  category,
                                  style:
                                      const TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Status + Risk Score
                          Row(
                            children: [
                              Icon(
                                statusIcon,
                                size: 20,
                                color: statusColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                status.toUpperCase(),
                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'Risk: $riskScore/100',
                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                  color: riskColor,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          // Risk Level + Date
                          Row(
                            children: [
                              const Icon(
                                Icons.analytics,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _getRiskLevel(
                                  riskScore,
                                ),
                                style: TextStyle(
                                  color: riskColor,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              if (createdAt.isNotEmpty)
                                Flexible(
                                  child: Text(
                                    createdAt,
                                    style:
                                        const TextStyle(
                                      fontSize: 12,
                                      color:
                                          Colors.grey,
                                    ),
                                    textAlign:
                                        TextAlign.right,
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Open details
                          const Align(
                            alignment:
                                Alignment.centerRight,
                            child: Icon(
                              Icons.arrow_forward_ios,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}