import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../services/api_service.dart';

class ReportDetailsScreen extends StatefulWidget {
  final int reportId;

  const ReportDetailsScreen({
    super.key,
    required this.reportId,
  });

  @override
  State<ReportDetailsScreen> createState() =>
      _ReportDetailsScreenState();
}

class _ReportDetailsScreenState
    extends State<ReportDetailsScreen> {
  late Future<Map<String, dynamic>> reportFuture;

  @override
  void initState() {
    super.initState();

    reportFuture =
        ApiService.getReportDetails(widget.reportId);
  }

  String _getRiskLevel(int score) {
    if (score >= 75) {
      return 'Critical';
    }

    if (score >= 50) {
      return 'High';
    }

    if (score >= 25) {
      return 'Moderate';
    }

    return 'Low';
  }

  Color _getRiskColor(String level) {
    switch (level) {
      case 'Critical':
        return Colors.red;

      case 'High':
        return Colors.deepOrange;

      case 'Moderate':
        return Colors.orange;

      default:
        return Colors.green;
    }
  }

  IconData _getRiskIcon(String level) {
    switch (level) {
      case 'Critical':
        return Icons.dangerous;

      case 'High':
        return Icons.warning;

      case 'Moderate':
        return Icons.error_outline;

      default:
        return Icons.check_circle;
    }
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon,
  ) {
    if (value.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(
        bottom: 16,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 22,
            color: Colors.blueGrey,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SHARE REPORT
  // ============================================================

  Future<void> _shareReport(
    Map<String, dynamic> report,
  ) async {
    final String title =
        report['title']?.toString() ??
            'Unknown Scam';

    final String description =
        report['description']?.toString() ??
            '';

    final String category =
        report['category']?.toString() ??
            report['category_name']?.toString() ??
            'Unknown Category';

    final String phone =
        report['phone_number']?.toString() ??
            '';

    final String website =
        report['website']?.toString() ??
            '';

    final String email =
        report['email']?.toString() ??
            '';

    final String upi =
        report['upi_id']?.toString() ??
            '';

    final String city =
        report['city']?.toString() ??
            '';

    final String state =
        report['state']?.toString() ??
            '';

    final String loss =
        report['loss_amount']?.toString() ??
            '0';

    final int riskScore =
        int.tryParse(
              report['risk_score']
                      ?.toString() ??
                  '0',
            ) ??
            0;

    final String status =
        report['status']?.toString() ??
            'unknown';

    final String riskLevel =
        _getRiskLevel(riskScore);

    String location = '';

    if (city.isNotEmpty &&
        state.isNotEmpty) {
      location = '$city, $state';
    } else if (city.isNotEmpty) {
      location = city;
    } else if (state.isNotEmpty) {
      location = state;
    }

    final StringBuffer message =
        StringBuffer();

    message.writeln(
      '🚨 ScamShield Scam Alert',
    );
    message.writeln();
    message.writeln(
      'Title: $title',
    );
    message.writeln(
      'Category: $category',
    );
    message.writeln(
      'Risk: $riskLevel ($riskScore/100)',
    );
    message.writeln(
      'Status: ${status.toUpperCase()}',
    );

    if (description.isNotEmpty) {
      message.writeln();
      message.writeln(
        'Description:',
      );
      message.writeln(
        description,
      );
    }

    if (phone.isNotEmpty) {
      message.writeln();
      message.writeln(
        'Phone: $phone',
      );
    }

    if (website.isNotEmpty) {
      message.writeln(
        'Website: $website',
      );
    }

    if (email.isNotEmpty) {
      message.writeln(
        'Email: $email',
      );
    }

    if (upi.isNotEmpty) {
      message.writeln(
        'UPI ID: $upi',
      );
    }

    if (location.isNotEmpty) {
      message.writeln(
        'Location: $location',
      );
    }

    if (loss != '0' &&
        loss.isNotEmpty) {
      message.writeln(
        'Financial Loss: ₹$loss',
      );
    }

    message.writeln();
    message.writeln(
      'Shared from ScamShield',
    );

    await SharePlus.instance.share(
      ShareParams(
        text: message.toString(),
        subject:
            'ScamShield Alert: $title',
      ),
    );
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> refreshReport() async {
    setState(() {
      reportFuture =
          ApiService.getReportDetails(
        widget.reportId,
      );
    });

    await reportFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh,
            ),
            tooltip: 'Refresh',
            onPressed: refreshReport,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 70,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Unable to load report details',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: refreshReport,
                      icon: const Icon(
                        Icons.refresh,
                      ),
                      label: const Text(
                        'Try Again',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final report =
              snapshot.data ?? {};

          if (report.isEmpty) {
            return const Center(
              child: Text(
                'Report details not found.',
                style: TextStyle(
                  fontSize: 18,
                ),
              ),
            );
          }

          final String title =
              report['title']?.toString() ??
                  'Unknown Title';

          final String description =
              report['description']
                      ?.toString() ??
                  '';

          final String category =
              report['category']?.toString() ??
                  report['category_name']
                      ?.toString() ??
                  'Unknown Category';

          final String phone =
              report['phone_number']
                      ?.toString() ??
                  '';

          final String website =
              report['website']?.toString() ??
                  '';

          final String email =
              report['email']?.toString() ??
                  '';

          final String upi =
              report['upi_id']?.toString() ??
                  '';

          final String city =
              report['city']?.toString() ??
                  '';

          final String state =
              report['state']?.toString() ??
                  '';

          final String loss =
              report['loss_amount']
                      ?.toString() ??
                  '0';

          final int riskScore =
              int.tryParse(
                    report['risk_score']
                            ?.toString() ??
                        '0',
                  ) ??
                  0;

          final String status =
              report['status']?.toString() ??
                  'unknown';

          final String createdAt =
              report['created_at']
                      ?.toString() ??
                  '';

          final String riskLevel =
              _getRiskLevel(riskScore);

          final Color riskColor =
              _getRiskColor(riskLevel);

          final IconData riskIcon =
              _getRiskIcon(riskLevel);

          String location = '';

          if (city.isNotEmpty &&
              state.isNotEmpty) {
            location = '$city, $state';
          } else if (city.isNotEmpty) {
            location = city;
          } else if (state.isNotEmpty) {
            location = state;
          }

          return RefreshIndicator(
            onRefresh: refreshReport,
            child: ListView(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.all(16),
              children: [
                // ==================================================
                // REPORT HEADER
                // ==================================================

                Card(
                  elevation: 3,
                  child: Padding(
                    padding:
                        const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style:
                                    const TextStyle(
                                  fontSize: 24,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),

                            IconButton(
                              tooltip:
                                  'Share Report',
                              icon: const Icon(
                                Icons.share,
                              ),
                              onPressed: () {
                                _shareReport(
                                  report,
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Chip(
                          avatar:
                              const Icon(
                            Icons.category,
                            size: 18,
                          ),
                          label:
                              Text(category),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Description',
                          style:
                              TextStyle(
                            fontSize: 17,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          description.isEmpty
                              ? 'No description provided.'
                              : description,
                          style:
                              const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          width:
                              double.infinity,
                          child:
                              ElevatedButton.icon(
                            onPressed: () {
                              _shareReport(
                                report,
                              );
                            },
                            icon:
                                const Icon(
                              Icons.share,
                            ),
                            label:
                                const Text(
                              'Share Report',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ==================================================
                // RISK ASSESSMENT
                // ==================================================

                Card(
                  elevation: 3,
                  child: Padding(
                    padding:
                        const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Risk Assessment',
                          style:
                              TextStyle(
                            fontSize: 20,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Icon(
                              riskIcon,
                              color:
                                  riskColor,
                              size: 40,
                            ),
                            const SizedBox(
                              width: 16,
                            ),
                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                Text(
                                  '$riskScore / 100',
                                  style:
                                      TextStyle(
                                    fontSize: 28,
                                    fontWeight:
                                        FontWeight.bold,
                                    color:
                                        riskColor,
                                  ),
                                ),
                                Text(
                                  '$riskLevel Risk',
                                  style:
                                      TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                        FontWeight.w600,
                                    color:
                                        riskColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        LinearProgressIndicator(
                          value:
                              (riskScore /
                                      100)
                                  .clamp(
                            0.0,
                            1.0,
                          ),
                          minHeight: 10,
                          borderRadius:
                              BorderRadius
                                  .circular(
                            10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ==================================================
                // REPORT INFORMATION
                // ==================================================

                Card(
                  elevation: 3,
                  child: Padding(
                    padding:
                        const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Report Information',
                          style:
                              TextStyle(
                            fontSize: 20,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        _buildDetailRow(
                          'Phone Number',
                          phone,
                          Icons.phone,
                        ),

                        _buildDetailRow(
                          'Website',
                          website,
                          Icons.language,
                        ),

                        _buildDetailRow(
                          'Email',
                          email,
                          Icons.email,
                        ),

                        _buildDetailRow(
                          'UPI ID',
                          upi,
                          Icons.account_balance,
                        ),

                        _buildDetailRow(
                          'Location',
                          location,
                          Icons.location_on,
                        ),

                        _buildDetailRow(
                          'Financial Loss',
                          '₹$loss',
                          Icons.currency_rupee,
                        ),

                        _buildDetailRow(
                          'Created At',
                          createdAt,
                          Icons.calendar_today,
                        ),

                        _buildDetailRow(
                          'Verification Status',
                          status.toUpperCase(),
                          Icons.verified,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}