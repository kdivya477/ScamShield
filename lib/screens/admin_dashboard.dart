import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'report_details.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<dynamic> reports = [];

  bool isLoading = true;
  String? errorMessage;

  int? processingReportId;

  @override
  void initState() {
    super.initState();
    loadPendingReports();
  }

  // ============================================================
  // LOAD PENDING REPORTS
  // ============================================================

  Future<void> loadPendingReports() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final data = await ApiService.getPendingReports();

      if (!mounted) {
        return;
      }

      setState(() {
        reports = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // ============================================================
  // VERIFY REPORT
  // ============================================================

  Future<void> verifyReport(int reportId) async {
    if (reportId <= 0 || processingReportId != null) {
      return;
    }

    setState(() {
      processingReportId = reportId;
    });

    try {
      await ApiService.verifyReport(reportId);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Report verified successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );

      await loadPendingReports();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Verification failed: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          processingReportId = null;
        });
      }
    }
  }

  // ============================================================
  // REJECT REPORT
  // ============================================================

  Future<void> rejectReport(int reportId) async {
    if (reportId <= 0 || processingReportId != null) {
      return;
    }

    setState(() {
      processingReportId = reportId;
    });

    try {
      await ApiService.rejectReport(reportId);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Report rejected successfully',
          ),
          backgroundColor: Colors.orange,
        ),
      );

      await loadPendingReports();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Rejection failed: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          processingReportId = null;
        });
      }
    }
  }

  // ============================================================
  // CONFIRM VERIFY
  // ============================================================

  Future<void> confirmVerify(
    int reportId,
    String title,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Verify Report?',
          ),
          content: Text(
            'Are you sure you want to verify "$title"?\n\n'
            'This report will become visible as a verified scam report.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Verify',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await verifyReport(reportId);
    }
  }

  // ============================================================
  // CONFIRM REJECT
  // ============================================================

  Future<void> confirmReject(
    int reportId,
    String title,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Reject Report?',
          ),
          content: Text(
            'Are you sure you want to reject "$title"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Reject',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await rejectReport(reportId);
    }
  }

  // ============================================================
  // RISK COLOR
  // ============================================================

  Color getRiskColor(int score) {
    if (score >= 75) {
      return Colors.red;
    }

    if (score >= 50) {
      return Colors.orange;
    }

    if (score >= 25) {
      return Colors.amber.shade700;
    }

    return Colors.green;
  }

  // ============================================================
  // RISK LEVEL
  // ============================================================

  String getRiskLevel(int score) {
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

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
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
            onPressed: isLoading
                ? null
                : loadPendingReports,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadPendingReports,
        child: buildBody(),
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget buildBody() {
    // ==========================================================
    // LOADING
    // ==========================================================

    if (isLoading && reports.isEmpty) {
      return ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 250),
          Center(
            child: CircularProgressIndicator(),
          ),
        ],
      );
    }

    // ==========================================================
    // ERROR
    // ==========================================================

    if (errorMessage != null && reports.isEmpty) {
      return ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 120),
          const Icon(
            Icons.error_outline,
            size: 70,
          ),
          const SizedBox(height: 20),
          const Text(
            'Unable to load pending reports',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            errorMessage!,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 25),
          Center(
            child: ElevatedButton.icon(
              onPressed: loadPendingReports,
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text(
                'Try Again',
              ),
            ),
          ),
        ],
      );
    }

    // ==========================================================
    // NO PENDING REPORTS
    // ==========================================================

    if (reports.isEmpty) {
      return ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 170),
          Center(
            child: Icon(
              Icons.check_circle_outline,
              size: 70,
            ),
          ),
          SizedBox(height: 20),
          Center(
            child: Text(
              'No pending reports',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              'All reports have been reviewed.',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),
        ],
      );
    }

    // ==========================================================
    // PENDING REPORTS
    // ==========================================================

    return ListView.builder(
      physics:
          const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final dynamic item = reports[index];

        if (item is! Map) {
          return const SizedBox.shrink();
        }

        final Map<String, dynamic> report =
            Map<String, dynamic>.from(item);

        // ------------------------------------------------------
        // REPORT ID
        // ------------------------------------------------------

        final int reportId =
            int.tryParse(
                  report['id']?.toString() ?? '',
                ) ??
                0;

        // ------------------------------------------------------
        // RISK SCORE
        // ------------------------------------------------------

        final int riskScore =
            int.tryParse(
                  report['risk_score']?.toString() ?? '',
                ) ??
                0;

        // ------------------------------------------------------
        // BASIC DETAILS
        // ------------------------------------------------------

        final String title =
            report['title']?.toString() ??
                'Untitled Report';

        final String category =
            report['category']?.toString() ??
                report['category_name']?.toString() ??
                'Unknown Category';

        final String description =
            report['description']?.toString() ??
                'No description';

        final String city =
            report['city']?.toString() ?? '';

        final String state =
            report['state']?.toString() ?? '';

        final String phone =
            report['phone_number']?.toString() ?? '';

        final String website =
            report['website']?.toString() ?? '';

        final String email =
            report['email']?.toString() ?? '';

        final String upi =
            report['upi_id']?.toString() ?? '';

        final String createdAt =
            report['created_at']?.toString() ?? '';

        // ------------------------------------------------------
        // RISK
        // ------------------------------------------------------

        final Color riskColor =
            getRiskColor(riskScore);

        final String riskLevel =
            getRiskLevel(riskScore);

        // ------------------------------------------------------
        // PROCESSING
        // ------------------------------------------------------

        final bool isProcessing =
            processingReportId == reportId;

        return Card(
          margin: const EdgeInsets.only(
            bottom: 16,
          ),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                // ==================================================
                // TITLE
                // ==================================================

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.report_problem,
                      size: 32,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // ==================================================
                // CATEGORY
                // ==================================================

                Row(
                  children: [
                    const Icon(
                      Icons.category,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      category,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ==================================================
                // DESCRIPTION
                // ==================================================

                Text(
                  description,
                  maxLines: 3,
                  overflow:
                      TextOverflow.ellipsis,
                ),

                const SizedBox(height: 14),

                // ==================================================
                // RISK
                // ==================================================

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: riskColor,
                    ),
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize:
                        MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning,
                        size: 20,
                        color: riskColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Risk: $riskScore/100',
                        style: TextStyle(
                          color: riskColor,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '($riskLevel)',
                        style: TextStyle(
                          color: riskColor,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ==================================================
                // INFORMATION
                // ==================================================

                if (city.isNotEmpty ||
                    state.isNotEmpty)
                  _infoRow(
                    Icons.location_on,
                    'Location',
                    _formatLocation(
                      city,
                      state,
                    ),
                  ),

                if (phone.isNotEmpty)
                  _infoRow(
                    Icons.phone,
                    'Phone',
                    phone,
                  ),

                if (website.isNotEmpty)
                  _infoRow(
                    Icons.language,
                    'Website',
                    website,
                  ),

                if (email.isNotEmpty)
                  _infoRow(
                    Icons.email,
                    'Email',
                    email,
                  ),

                if (upi.isNotEmpty)
                  _infoRow(
                    Icons.account_balance_wallet,
                    'UPI',
                    upi,
                  ),

                if (createdAt.isNotEmpty)
                  _infoRow(
                    Icons.access_time,
                    'Submitted',
                    createdAt,
                  ),

                const SizedBox(height: 16),

                // ==================================================
                // BUTTONS
                // ==================================================

                Row(
                  children: [
                    // ==================================================
                    // VIEW
                    // ==================================================

                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(
                          Icons.visibility,
                        ),
                        label: const Text(
                          'View',
                        ),

                        // IMPORTANT:
                        // View is disabled ONLY if reportId is invalid.
                        // It is NOT disabled while Verify/Reject is processing.
                        onPressed: reportId <= 0
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            ReportDetailsScreen(
                                      reportId:
                                          reportId,
                                    ),
                                  ),
                                );
                              },
                      ),
                    ),

                    const SizedBox(width: 8),

                    // ==================================================
                    // VERIFY
                    // ==================================================

                    Expanded(
                      child: ElevatedButton.icon(
                        icon: isProcessing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.check,
                              ),
                        label: Text(
                          isProcessing
                              ? 'Processing'
                              : 'Verify',
                        ),
                        onPressed:
                            isProcessing ||
                                    reportId <= 0
                                ? null
                                : () {
                                    confirmVerify(
                                      reportId,
                                      title,
                                    );
                                  },
                      ),
                    ),

                    const SizedBox(width: 8),

                    // ==================================================
                    // REJECT
                    // ==================================================

                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(
                          Icons.close,
                        ),
                        label: const Text(
                          'Reject',
                        ),
                        onPressed:
                            isProcessing ||
                                    reportId <= 0
                                ? null
                                : () {
                                    confirmReject(
                                      reportId,
                                      title,
                                    );
                                  },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // INFORMATION ROW
  // ============================================================

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 7,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
          ),
          const SizedBox(width: 7),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              overflow:
                  TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FORMAT LOCATION
  // ============================================================

  String _formatLocation(
    String city,
    String state,
  ) {
    if (city.isNotEmpty &&
        state.isNotEmpty) {
      return '$city, $state';
    }

    if (city.isNotEmpty) {
      return city;
    }

    return state;
  }
}