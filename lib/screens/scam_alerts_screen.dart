import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'report_details.dart';

class ScamAlertsScreen extends StatefulWidget {
  const ScamAlertsScreen({super.key});

  @override
  State<ScamAlertsScreen> createState() => _ScamAlertsScreenState();
}

class _ScamAlertsScreenState extends State<ScamAlertsScreen> {
  late Future<List<dynamic>> _alertsFuture;

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF1F5FB);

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

  Future<void> _refreshAlerts() async {
    setState(() {
      _loadAlerts();
    });

    try {
      await _alertsFuture;
    } catch (_) {}
  }

  // ============================================================
  // RISK LEVEL
  // ============================================================

  String _getRiskLevel(dynamic score) {
    final int riskScore =
        int.tryParse(score?.toString() ?? '0') ?? 0;

    if (riskScore >= 75) {
      return 'Critical';
    }

    if (riskScore >= 50) {
      return 'High';
    }

    if (riskScore >= 25) {
      return 'Moderate';
    }

    return 'Low';
  }

  Color _getRiskColor(String level) {
    switch (level.toLowerCase()) {
      case 'critical':
        return Colors.red.shade700;

      case 'high':
        return Colors.deepOrange.shade600;

      case 'moderate':
        return Colors.orange.shade700;

      default:
        return Colors.green.shade600;
    }
  }

  IconData _getRiskIcon(String level) {
    switch (level.toLowerCase()) {
      case 'critical':
        return Icons.dangerous_rounded;

      case 'high':
        return Icons.warning_rounded;

      case 'moderate':
        return Icons.error_outline_rounded;

      default:
        return Icons.check_circle_outline_rounded;
    }
  }

  // ============================================================
  // OPEN REPORT DETAILS
  // ============================================================

  void _openReportDetails(dynamic alert) {
    final int reportId =
        int.tryParse(alert['id']?.toString() ?? '0') ?? 0;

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
  // DATE FORMAT
  // ============================================================

  String _formatDate(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Recently';
    }

    try {
      final DateTime date =
          DateTime.parse(value.toString()).toLocal();

      const List<String> months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      return '${months[date.month - 1]} '
          '${date.day}, '
          '${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  // ============================================================
  // LOCATION
  // ============================================================

  String _getLocation(Map<String, dynamic> alert) {
    final String city =
        alert['city']?.toString().trim() ?? '';

    final String state =
        alert['state']?.toString().trim() ?? '';

    if (city.isNotEmpty && state.isNotEmpty) {
      return '$city, $state';
    }

    if (city.isNotEmpty) {
      return city;
    }

    if (state.isNotEmpty) {
      return state;
    }

    return 'Location unavailable';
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
            color: Color(0xFF172033),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: primaryBlue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.notifications_active_rounded,
                color: primaryBlue,
                size: 21,
              ),
            ),

            const SizedBox(width: 12),

            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scam Alerts',
                  style: TextStyle(
                    color: Color(0xFF172033),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Latest verified warnings',
                  style: TextStyle(
                    color: Color(0xFF7A8497),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: _alertsFuture,

          builder: (context, snapshot) {
            // ==================================================
            // LOADING
            // ==================================================

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: primaryBlue,
                ),
              );
            }

            // ==================================================
            // ERROR
            // ==================================================

            if (snapshot.hasError) {
              return _buildErrorState();
            }

            // ==================================================
            // DATA
            // ==================================================

            final List<dynamic> alerts =
                snapshot.data ?? [];

            if (alerts.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              color: primaryBlue,
              onRefresh: _refreshAlerts,

              child: ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),

                padding: const EdgeInsets.fromLTRB(
                  18,
                  18,
                  18,
                  30,
                ),

                children: [
                  // ==========================================
                  // HEADER
                  // ==========================================

                  _buildHeader(alerts.length),

                  const SizedBox(height: 20),

                  // ==========================================
                  // ALERT LIST
                  // ==========================================

                  ...alerts.map(
                    (item) {
                      final Map<String, dynamic> alert =
                          Map<String, dynamic>.from(item);

                      return Padding(
                        padding:
                            const EdgeInsets.only(bottom: 14),
                        child: _buildAlertCard(alert),
                      );
                    },
                  ),

                  const SizedBox(height: 8),

                  // ==========================================
                  // FOOTER
                  // ==========================================

                  _buildFooter(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(int alertCount) {
    return Container(
      padding: const EdgeInsets.all(22),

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
            color: primaryBlue.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
            ),

            child: const Icon(
              Icons.shield_rounded,
              color: Colors.white,
              size: 31,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text(
                  'Stay informed. Stay protected.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  '$alertCount recent scam '
                  '${alertCount == 1 ? 'alert' : 'alerts'} '
                  'from ScamShield.',
                  style: TextStyle(
                    color: Colors.white
                        .withValues(alpha: 0.82),
                    fontSize: 13,
                    height: 1.4,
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
  // ALERT CARD
  // ============================================================

  Widget _buildAlertCard(
    Map<String, dynamic> alert,
  ) {
    final String title =
        alert['title']?.toString() ??
            'Scam Alert';

    final String description =
        alert['description']?.toString() ??
            'No additional information available.';

    final String category =
        alert['category_name']?.toString() ??
            alert['category']?.toString() ??
            'Scam';

    final int riskScore =
        int.tryParse(
              alert['risk_score']?.toString() ?? '0',
            ) ??
            0;

    final String riskLevel =
        _getRiskLevel(riskScore);

    final Color riskColor =
        _getRiskColor(riskLevel);

    final IconData riskIcon =
        _getRiskIcon(riskLevel);

    final String location =
        _getLocation(alert);

    final String date =
        _formatDate(
          alert['created_at'],
        );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),

        border: Border.all(
          color: const Color(0xFFE5EAF2),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            // ==========================================
            // TOP ROW
            // ==========================================

            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Container(
                  width: 46,
                  height: 46,

                  decoration: BoxDecoration(
                    color:
                        riskColor.withValues(alpha: 0.10),
                    borderRadius:
                        BorderRadius.circular(14),
                  ),

                  child: Icon(
                    riskIcon,
                    color: riskColor,
                    size: 24,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow:
                            TextOverflow.ellipsis,

                        style: const TextStyle(
                          color: Color(0xFF172033),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        date,
                        style: const TextStyle(
                          color: Color(0xFF8A94A6),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // ONLY THIS ARROW OPENS DETAILS
                IconButton(
                  tooltip: 'View report',
                  onPressed: () {
                    _openReportDetails(alert);
                  },

                  icon: const Icon(
                    Icons.chevron_right_rounded,
                    color: primaryBlue,
                    size: 30,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ==========================================
            // RISK BADGE
            // ==========================================

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 7,
              ),

              decoration: BoxDecoration(
                color:
                    riskColor.withValues(alpha: 0.09),
                borderRadius:
                    BorderRadius.circular(10),
              ),

              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    riskIcon,
                    color: riskColor,
                    size: 15,
                  ),

                  const SizedBox(width: 6),

                  Text(
                    '$riskLevel Risk',
                    style: TextStyle(
                      color: riskColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(width: 7),

                  Container(
                    width: 4,
                    height: 4,

                    decoration: BoxDecoration(
                      color: riskColor,
                      shape: BoxShape.circle,
                    ),
                  ),

                  const SizedBox(width: 7),

                  Text(
                    'Score $riskScore',
                    style: TextStyle(
                      color: riskColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ==========================================
            // DESCRIPTION
            // ==========================================

            Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                color: Color(0xFF5F6B7C),
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 16),

            // ==========================================
            // CATEGORY + LOCATION
            // ==========================================

            Wrap(
              spacing: 8,
              runSpacing: 8,

              children: [
                _buildInfoChip(
                  icon: Icons.category_outlined,
                  text: category,
                ),

                if (location != 'Location unavailable')
                  _buildInfoChip(
                    icon: Icons.location_on_outlined,
                    text: location,
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // ==========================================
            // VERIFIED LABEL
            // ==========================================

            Row(
              children: [
                Container(
                  width: 25,
                  height: 25,

                  decoration: BoxDecoration(
                    color: Colors.green
                        .withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),

                  child: const Icon(
                    Icons.verified_rounded,
                    color: Colors.green,
                    size: 15,
                  ),
                ),

                const SizedBox(width: 8),

                const Text(
                  'Verified ScamShield Alert',
                  style: TextStyle(
                    color: Color(0xFF657084),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const Spacer(),

                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFFB2BAC8),
                  size: 17,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INFO CHIP
  // ============================================================

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),

      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(9),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(
            icon,
            size: 14,
            color: const Color(0xFF68758A),
          ),

          const SizedBox(width: 5),

          ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: 180),

            child: Text(
              text,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                color: Color(0xFF68758A),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryBlue,
      onRefresh: _refreshAlerts,

      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(24),

        children: [
          const SizedBox(height: 110),

          Container(
            width: 90,
            height: 90,

            decoration: BoxDecoration(
              color:
                  primaryBlue.withValues(alpha: 0.09),
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.notifications_none_rounded,
              color: primaryBlue,
              size: 45,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'No Scam Alerts',
            textAlign: TextAlign.center,

            style: TextStyle(
              color: Color(0xFF172033),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'There are no recent verified scam alerts right now.',
            textAlign: TextAlign.center,

            style: TextStyle(
              color: Color(0xFF7A8497),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return RefreshIndicator(
      color: primaryBlue,
      onRefresh: _refreshAlerts,

      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(24),

        children: [
          const SizedBox(height: 100),

          Container(
            width: 90,
            height: 90,

            decoration: BoxDecoration(
              color: Colors.red
                  .withValues(alpha: 0.09),
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.cloud_off_rounded,
              color: Colors.red,
              size: 42,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Unable to Load Alerts',
            textAlign: TextAlign.center,

            style: TextStyle(
              color: Color(0xFF172033),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'We could not retrieve the latest scam alerts. '
            'Pull down to try again.',
            textAlign: TextAlign.center,

            style: TextStyle(
              color: Color(0xFF7A8497),
              fontSize: 14,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 22),

          Center(
            child: FilledButton.icon(
              onPressed: _refreshAlerts,

              icon: const Icon(
                Icons.refresh_rounded,
              ),

              label: const Text(
                'Try Again',
              ),

              style: FilledButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: primaryBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: primaryBlue.withValues(alpha: 0.10),
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.security_rounded,
            color: primaryBlue,
            size: 21,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              'ScamShield alerts help you stay aware of '
              'verified scam activity. Always verify '
              'unexpected messages, calls and payment requests.',
              style: TextStyle(
                color: const Color(0xFF526078)
                    .withValues(alpha: 0.95),
                fontSize: 11.5,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}