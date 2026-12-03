import 'package:flutter/material.dart';

import '../services/api_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() =>
      _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late Future<Map<String, dynamic>> _statisticsFuture;

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF1F5FB);
  static const Color textDark = Color(0xFF172033);
  static const Color textGrey = Color(0xFF718096);

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  void _loadStatistics() {
    _statisticsFuture = ApiService.getStatistics();
  }

  Future<void> _refreshStatistics() async {
    setState(() {
      _loadStatistics();
    });

    try {
      await _statisticsFuture;
    } catch (_) {}
  }

  int _toInt(dynamic value) {
    return int.tryParse(value?.toString() ?? '0') ?? 0;
  }

  double _toDouble(dynamic value) {
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: textDark,
          ),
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
                Icons.bar_chart_rounded,
                color: primaryBlue,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scam Statistics',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'ScamShield overview',
                  style: TextStyle(
                    color: textGrey,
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
            onPressed: () {
              setState(() {
                _loadStatistics();
              });
            },
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryBlue,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _statisticsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: primaryBlue,
                ),
              );
            }

            if (snapshot.hasError) {
              return _buildErrorState();
            }

            final Map<String, dynamic> data =
                snapshot.data ?? {};

            final int totalReports =
                _toInt(data['total_reports']);

            final int pendingReports =
                _toInt(data['pending_reports']);

            final int verifiedReports =
                _toInt(data['verified_reports']);

            final int rejectedReports =
                _toInt(data['rejected_reports']);

            final int highRiskReports =
                _toInt(data['high_risk_reports']);

            final double totalLoss =
                _toDouble(data['total_loss']);

            final List<dynamic> categories =
                data['category_statistics'] is List
                    ? List<dynamic>.from(
                        data['category_statistics'],
                      )
                    : [];

            return RefreshIndicator(
              color: primaryBlue,
              onRefresh: _refreshStatistics,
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
                  _buildOverviewHeader(totalReports),
                  const SizedBox(height: 20),

                  _buildSummaryGrid(
                    totalReports: totalReports,
                    pendingReports: pendingReports,
                    verifiedReports: verifiedReports,
                    rejectedReports: rejectedReports,
                  ),

                  const SizedBox(height: 14),

                  _buildRiskCard(highRiskReports),

                  const SizedBox(height: 14),

                  _buildLossCard(totalLoss),

                  const SizedBox(height: 28),

                  _buildSectionTitle(
                    'Reports by Category',
                    'Distribution of reported scams',
                  ),

                  const SizedBox(height: 14),

                  if (categories.isEmpty)
                    _buildEmptyCategoryCard()
                  else
                    ...categories.map(
                      (item) {
                        if (item is! Map) {
                          return const SizedBox.shrink();
                        }

                        final Map<String, dynamic>
                            category =
                            Map<String, dynamic>.from(
                          item,
                        );

                        final String name =
                            category['category']
                                    ?.toString() ??
                                'Unknown';

                        final int count =
                            _toInt(
                          category['report_count'],
                        );

                        return Padding(
                          padding:
                              const EdgeInsets.only(
                            bottom: 10,
                          ),
                          child: _buildCategoryCard(
                            name: name,
                            count: count,
                            total: totalReports,
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 18),

                  _buildInfoCard(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // OVERVIEW HEADER
  // ============================================================

  Widget _buildOverviewHeader(int totalReports) {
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
              Icons.insights_rounded,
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
                  'Scam Overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'ScamShield has recorded '
                  '$totalReports '
                  '${totalReports == 1 ? 'report' : 'reports'} '
                  'in the system.',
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
  // SUMMARY GRID
  // ============================================================

  Widget _buildSummaryGrid({
    required int totalReports,
    required int pendingReports,
    required int verifiedReports,
    required int rejectedReports,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool wide =
            constraints.maxWidth >= 600;

        final double cardWidth = wide
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildSummaryCard(
                icon: Icons.assessment_rounded,
                title: 'Total Reports',
                value: totalReports.toString(),
                iconColor: primaryBlue,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildSummaryCard(
                icon: Icons.pending_actions_rounded,
                title: 'Pending',
                value: pendingReports.toString(),
                iconColor: Colors.orange.shade700,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildSummaryCard(
                icon: Icons.verified_rounded,
                title: 'Verified',
                value: verifiedReports.toString(),
                iconColor: Colors.green.shade600,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildSummaryCard(
                icon: Icons.cancel_rounded,
                title: 'Rejected',
                value: rejectedReports.toString(),
                iconColor: Colors.red.shade600,
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // SUMMARY CARD
  // ============================================================

  Widget _buildSummaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: textGrey,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: textDark,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HIGH RISK CARD
  // ============================================================

  Widget _buildRiskCard(int highRiskReports) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.warning_rounded,
              color: Colors.red.shade600,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'High / Critical Risk',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Reports with elevated scam risk',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Text(
            highRiskReports.toString(),
            style: TextStyle(
              color: Colors.red.shade600,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TOTAL LOSS CARD
  // ============================================================

  Widget _buildLossCard(double totalLoss) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F766E),
            Color(0xFF0D9488),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.currency_rupee_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Reported Loss',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Financial loss reported by users',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '₹${totalLoss.toStringAsFixed(2)}',
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _buildSectionTitle(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: textDark,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: textGrey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CATEGORY CARD
  // ============================================================

  Widget _buildCategoryCard({
    required String name,
    required int count,
    required int total,
  }) {
    final double percentage =
        total > 0 ? count / total : 0;

    final int percentageValue =
        (percentage * 100).round();

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE5EAF2),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color:
                      primaryBlue.withValues(alpha: 0.09),
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.category_rounded,
                  color: primaryBlue,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                count.toString(),
                style: const TextStyle(
                  color: textDark,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 7,
              backgroundColor:
                  const Color(0xFFE9EEF6),
              color: primaryBlue,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '$percentageValue% of all reports',
            style: const TextStyle(
              color: textGrey,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY CATEGORY
  // ============================================================

  Widget _buildEmptyCategoryCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE5EAF2),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.bar_chart_rounded,
            color: Color(0xFF94A3B8),
            size: 42,
          ),
          SizedBox(height: 10),
          Text(
            'No category statistics available.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textGrey,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFORMATION CARD
  // ============================================================

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(17),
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
            Icons.info_outline_rounded,
            color: primaryBlue,
            size: 21,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Statistics are calculated from scam reports '
              'stored in the ScamShield database. '
              'Pull down to refresh the latest information.',
              style: TextStyle(
                color: Color(0xFF526078),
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

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return RefreshIndicator(
      color: primaryBlue,
      onRefresh: _refreshStatistics,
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
              color: Colors.red.withValues(alpha: 0.09),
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
            'Unable to Load Statistics',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textDark,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'We could not retrieve the latest statistics. '
            'Please try again.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textGrey,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: FilledButton.icon(
              onPressed: () {
                setState(() {
                  _loadStatistics();
                });
              },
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
}