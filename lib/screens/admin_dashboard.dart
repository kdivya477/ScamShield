import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'report_details.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<dynamic> reports = [];

  bool isLoading = true;
  String? errorMessage;

  int? processingReportId;

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF1F5FB);
  static const Color darkText = Color(0xFF172033);
  static const Color greyText = Color(0xFF718096);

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
          backgroundColor: Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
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
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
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
          backgroundColor: Color(0xFFF59E0B),
          behavior: SnackBarBehavior.floating,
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
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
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
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.verified_rounded,
                color: Color(0xFF16A34A),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Verify Report?',
                  style: TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to verify "$title"?\n\n'
            'This report will become visible as a verified scam report.',
            style: const TextStyle(
              color: greyText,
              height: 1.45,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            16,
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
                style: TextStyle(
                  color: greyText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text(
                'Verify',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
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
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.cancel_rounded,
                color: Color(0xFFDC2626),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Reject Report?',
                  style: TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to reject "$title"?',
            style: const TextStyle(
              color: greyText,
              height: 1.45,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            16,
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
                style: TextStyle(
                  color: greyText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text(
                'Reject',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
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
      return const Color(0xFFDC2626);
    }

    if (score >= 50) {
      return const Color(0xFFF97316);
    }

    if (score >= 25) {
      return const Color(0xFFF59E0B);
    }

    return const Color(0xFF16A34A);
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
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: darkText,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.admin_panel_settings_rounded,
              color: primaryBlue,
              size: 25,
            ),
            SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Review community reports',
                  style: TextStyle(
                    color: greyText,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: isLoading
                ? null
                : loadPendingReports,
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryBlue,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        color: primaryBlue,
        backgroundColor: Colors.white,
        onRefresh: loadPendingReports,
        child: buildBody(),
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget buildBody() {
    // ------------------------------------------------------------
    // LOADING
    // ------------------------------------------------------------

    if (isLoading && reports.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 170),
          _buildLoadingState(),
        ],
      );
    }

    // ------------------------------------------------------------
    // ERROR
    // ------------------------------------------------------------

    if (errorMessage != null && reports.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 90),
          _buildErrorState(),
        ],
      );
    }

    // ------------------------------------------------------------
    // NO PENDING REPORTS
    // ------------------------------------------------------------

    if (reports.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 85),
          _buildEmptyState(),
        ],
      );
    }

    // ------------------------------------------------------------
    // PENDING REPORTS
    // ------------------------------------------------------------

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        16,
        18,
        16,
        30,
      ),
      itemCount: reports.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildDashboardHeader();
        }

        final dynamic item = reports[index - 1];

        if (item is! Map) {
          return const SizedBox.shrink();
        }

        final Map<String, dynamic> report =
            Map<String, dynamic>.from(item);

        return _buildReportCard(report);
      },
    );
  }

  // ============================================================
  // DASHBOARD HEADER
  // ============================================================

  Widget _buildDashboardHeader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2563EB),
            Color(0xFF1D4ED8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Review Center',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Help keep the ScamShield community safe.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _buildHeaderStat(
                  icon: Icons.pending_actions_rounded,
                  value: '${reports.length}',
                  label: 'Pending',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildHeaderStat(
                  icon: Icons.security_rounded,
                  value: _getHighRiskCount().toString(),
                  label: 'High Risk',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getHighRiskCount() {
    int count = 0;

    for (final item in reports) {
      if (item is! Map) {
        continue;
      }

      final report = Map<String, dynamic>.from(item);

      final int score =
          int.tryParse(
                report['risk_score']?.toString() ?? '',
              ) ??
              0;

      if (score >= 50) {
        count++;
      }
    }

    return count;
  }

  // ============================================================
  // REPORT CARD
  // ============================================================

  Widget _buildReportCard(
    Map<String, dynamic> report,
  ) {
    final int reportId =
        int.tryParse(
              report['id']?.toString() ?? '',
            ) ??
            0;

    final int riskScore =
        int.tryParse(
              report['risk_score']?.toString() ?? '',
            ) ??
            0;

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

    final Color riskColor =
        getRiskColor(riskScore);

    final String riskLevel =
        getRiskLevel(riskScore);

    final bool isProcessing =
        processingReportId == reportId;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE5EAF1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --------------------------------------------------------
          // TITLE
          // --------------------------------------------------------

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.report_problem_rounded,
                  color: Color(0xFFF97316),
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: darkText,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: primaryBlue.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(
                          color: primaryBlue,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // --------------------------------------------------------
          // DESCRIPTION
          // --------------------------------------------------------

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: greyText,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),

          const SizedBox(height: 14),

          // --------------------------------------------------------
          // RISK CARD
          // --------------------------------------------------------

          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: riskColor.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: riskColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: riskColor,
                    size: 21,
                  ),
                ),

                const SizedBox(width: 11),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Risk Assessment',
                        style: TextStyle(
                          color: darkText,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                Text(
                  '$riskScore/100',
                  style: TextStyle(
                    color: riskColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(width: 7),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: riskColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    riskLevel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // --------------------------------------------------------
          // INFORMATION
          // --------------------------------------------------------

          if (city.isNotEmpty || state.isNotEmpty)
            _infoRow(
              Icons.location_on_rounded,
              'Location',
              _formatLocation(
                city,
                state,
              ),
            ),

          if (phone.isNotEmpty)
            _infoRow(
              Icons.phone_rounded,
              'Phone',
              phone,
            ),

          if (website.isNotEmpty)
            _infoRow(
              Icons.language_rounded,
              'Website',
              website,
            ),

          if (email.isNotEmpty)
            _infoRow(
              Icons.email_rounded,
              'Email',
              email,
            ),

          if (upi.isNotEmpty)
            _infoRow(
              Icons.account_balance_wallet_rounded,
              'UPI',
              upi,
            ),

          if (createdAt.isNotEmpty)
            _infoRow(
              Icons.access_time_rounded,
              'Submitted',
              createdAt,
            ),

          const SizedBox(height: 13),

          Container(
            height: 1,
            color: const Color(0xFFF0F2F6),
          ),

          const SizedBox(height: 14),

          // --------------------------------------------------------
          // ACTION BUTTONS
          // --------------------------------------------------------

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(
                    Icons.visibility_rounded,
                    size: 18,
                  ),
                  label: const Text(
                    'View',
                  ),
                  onPressed: reportId <= 0
                      ? null
                      : () {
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
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryBlue,
                    side: BorderSide(
                      color: primaryBlue.withValues(alpha: 0.35),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: ElevatedButton.icon(
                  icon: isProcessing
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.check_rounded,
                          size: 18,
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF86EFAC),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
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
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: BorderSide(
                      color: const Color(0xFFDC2626)
                          .withValues(alpha: 0.30),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
        bottom: 8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 17,
            color: greyText,
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              color: darkText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: greyText,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOCATION
  // ============================================================

  String _formatLocation(
    String city,
    String state,
  ) {
    if (city.isNotEmpty && state.isNotEmpty) {
      return '$city, $state';
    }

    if (city.isNotEmpty) {
      return city;
    }

    return state;
  }

  // ============================================================
  // LOADING STATE
  // ============================================================

  Widget _buildLoadingState() {
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: primaryBlue.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: const Padding(
            padding: EdgeInsets.all(21),
            child: CircularProgressIndicator(
              color: primaryBlue,
              strokeWidth: 3,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Loading pending reports',
          style: TextStyle(
            color: darkText,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Preparing the admin review center...',
          style: TextStyle(
            color: greyText,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFDC2626),
            size: 40,
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'Unable to load pending reports',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: darkText,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'We could not retrieve the reports right now.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: greyText,
            fontSize: 13,
            height: 1.4,
          ),
        ),

        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFE7ECF3),
            ),
          ),
          child: Text(
            errorMessage ?? 'Unknown error',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: greyText,
              fontSize: 11,
            ),
          ),
        ),

        const SizedBox(height: 20),

        ElevatedButton.icon(
          onPressed: loadPendingReports,
          icon: const Icon(
            Icons.refresh_rounded,
            size: 19,
          ),
          label: const Text(
            'Try Again',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 13,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF16A34A),
            size: 47,
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'No pending reports',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: darkText,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'All submitted reports have been reviewed.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: greyText,
            fontSize: 13,
            height: 1.4,
          ),
        ),

        const SizedBox(height: 22),

        OutlinedButton.icon(
          onPressed: loadPendingReports,
          icon: const Icon(
            Icons.refresh_rounded,
            size: 18,
          ),
          label: const Text(
            'Refresh',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryBlue,
            side: BorderSide(
              color: primaryBlue.withValues(alpha: 0.30),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}