import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'report_details.dart';

class MyReports extends StatefulWidget {
  final int userId;

  const MyReports({
    super.key,
    required this.userId,
  });

  @override
  State<MyReports> createState() => _MyReportsState();
}

class _MyReportsState extends State<MyReports> {
  List<dynamic> reports = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  // ============================================================
  // LOAD REPORTS
  // ============================================================

  Future<void> _loadReports() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
     final data = await ApiService.getMyReports();

      if (!mounted) return;

      setState(() {
        reports = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // ============================================================
  // OPEN DETAILS
  // ============================================================

  void _openDetails(dynamic report) {
    final reportId =
        int.tryParse(report['id']?.toString() ?? '');

    if (reportId == null || reportId <= 0) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportDetailsScreen(
          reportId: reportId,
        ),
      ),
    );
  }

  // ============================================================
  // RISK LEVEL
  // ============================================================

  String _riskLevel(int score) {
    if (score >= 75) return 'Critical';
    if (score >= 50) return 'High';
    if (score >= 25) return 'Moderate';
    return 'Low';
  }

  Color _riskColor(int score) {
    if (score >= 75) {
      return const Color(0xFF991B1B);
    }

    if (score >= 50) {
      return const Color(0xFFDC2626);
    }

    if (score >= 25) {
      return const Color(0xFFD97706);
    }

    return const Color(0xFF16A34A);
  }

  Color _riskBackground(int score) {
    if (score >= 75) {
      return const Color(0xFFFEE2E2);
    }

    if (score >= 50) {
      return const Color(0xFFFFF0F0);
    }

    if (score >= 25) {
      return const Color(0xFFFFF7E8);
    }

    return const Color(0xFFECFDF3);
  }

  // ============================================================
  // STATUS COLOR
  // ============================================================

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return const Color(0xFF16A34A);

      case 'rejected':
        return const Color(0xFFDC2626);

      case 'pending':
        return const Color(0xFFD97706);

      default:
        return const Color(0xFF64748B);
    }
  }

  Color _statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return const Color(0xFFECFDF3);

      case 'rejected':
        return const Color(0xFFFFF0F0);

      case 'pending':
        return const Color(0xFFFFF7E8);

      default:
        return const Color(0xFFF1F5F9);
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5FB),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.folder_shared_rounded,
                color: Color(0xFF2563EB),
                size: 23,
              ),
            ),

            const SizedBox(width: 11),

            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Reports',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172033),
                  ),
                ),

                Text(
                  'Reports submitted by you',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF718096),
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
            onPressed: isLoading ? null : _loadReports,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFF2563EB),
            ),
          ),

          const SizedBox(width: 6),
        ],
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF2563EB),
          onRefresh: _loadReports,

          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),

            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  18,
                  18,
                  30,
                ),

                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _headerCard(),

                      const SizedBox(height: 22),

                      if (isLoading)
                        _loadingCard(),

                      if (!isLoading &&
                          errorMessage != null)
                        _errorCard(),

                      if (!isLoading &&
                          errorMessage == null &&
                          reports.isEmpty)
                        _emptyCard(),

                      if (!isLoading &&
                          errorMessage == null &&
                          reports.isNotEmpty)
                        _reportsList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _headerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1D4ED8),
            Color(0xFF2563EB),
            Color(0xFF3B82F6),
          ],
        ),

        borderRadius: BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
            ),

            child: const Icon(
              Icons.folder_special_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text(
                  'Your Scam Reports',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Track the reports you have submitted '
                  'and their current status.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: const Text(
                    'COMMUNITY PROTECTION',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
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
  // REPORTS LIST
  // ============================================================

  Widget _reportsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,

          children: [
            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text(
                  'Submitted Reports',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172033),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  '${reports.length} report'
                  '${reports.length == 1 ? '' : 's'} submitted',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 7,
              ),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFE3E8F2),
                ),
              ),

              child: Row(
                children: [
                  const Icon(
                    Icons.assignment_rounded,
                    size: 16,
                    color: Color(0xFF2563EB),
                  ),

                  const SizedBox(width: 6),

                  Text(
                    '${reports.length}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        for (final report in reports)
          _reportCard(
            Map<String, dynamic>.from(report),
          ),
      ],
    );
  }

  // ============================================================
  // REPORT CARD
  // ============================================================

  Widget _reportCard(
    Map<String, dynamic> report,
  ) {
    final title =
        report['title']?.toString() ??
            'Untitled Report';

    final category =
        report['category_name']?.toString() ??
            report['category']?.toString() ??
            'General';

    final status =
        report['status']?.toString() ??
            'Pending';

    final city =
        report['city']?.toString() ?? '';

    final state =
        report['state']?.toString() ?? '';

    final score =
        int.tryParse(
              report['risk_score']?.toString() ?? '0',
            ) ??
            0;

    String location = '';

    if (city.isNotEmpty && state.isNotEmpty) {
      location = '$city, $state';
    } else if (city.isNotEmpty) {
      location = city;
    } else if (state.isNotEmpty) {
      location = state;
    }

    final risk = _riskLevel(score);
    final riskColor = _riskColor(score);
    final riskBg = _riskBackground(score);
    final statusColor = _statusColor(status);
    final statusBg = _statusBackground(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),

        border: Border.all(
          color: const Color(0xFFE3E8F2),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Material(
        color: Colors.transparent,

        child: InkWell(
          borderRadius: BorderRadius.circular(19),

          onTap: () => _openDetails(report),

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Container(
                      width: 50,
                      height: 50,

                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF1FF),
                        borderRadius:
                            BorderRadius.circular(14),
                      ),

                      child: const Icon(
                        Icons.description_rounded,
                        color: Color(0xFF2563EB),
                        size: 25,
                      ),
                    ),

                    const SizedBox(width: 13),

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
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF172033),
                              height: 1.25,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Wrap(
                            spacing: 7,
                            runSpacing: 6,

                            children: [
                              _chip(
                                category,
                                Icons.category_outlined,
                              ),

                              if (location.isNotEmpty)
                                _chip(
                                  location,
                                  Icons.location_on_outlined,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF94A3B8),
                      size: 27,
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                const Divider(
                  height: 1,
                  color: Color(0xFFEFF2F7),
                ),

                const SizedBox(height: 13),

                Row(
                  children: [
                    Expanded(
                      child: _infoPill(
                        icon: Icons.verified_outlined,
                        label: status.toUpperCase(),
                        color: statusColor,
                        background: statusBg,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: _infoPill(
                        icon: Icons.shield_outlined,
                        label: '$risk • $score',
                        color: riskColor,
                        background: riskBg,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CHIP
  // ============================================================

  Widget _chip(
    String text,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color: const Color(0xFFF4F6FA),
        borderRadius: BorderRadius.circular(9),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(
            icon,
            size: 13,
            color: const Color(0xFF64748B),
          ),

          const SizedBox(width: 4),

          ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: 150),

            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFO PILL
  // ============================================================

  Widget _infoPill({
    required IconData icon,
    required String label,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          Icon(
            icon,
            size: 15,
            color: color,
          ),

          const SizedBox(width: 6),

          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _loadingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE3E8F2),
        ),
      ),

      child: const Column(
        children: [
          SizedBox(
            width: 34,
            height: 34,

            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Color(0xFF2563EB),
            ),
          ),

          SizedBox(height: 16),

          Text(
            'Loading your reports...',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Please wait while we retrieve your submissions.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY
  // ============================================================

  Widget _emptyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        24,
        35,
        24,
        35,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE3E8F2),
        ),
      ),

      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,

            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(22),
            ),

            child: const Icon(
              Icons.folder_open_rounded,
              size: 35,
              color: Color(0xFF2563EB),
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'No Reports Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172033),
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'You have not submitted any scam reports yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF718096),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),

            decoration: BoxDecoration(
              color: const Color(0xFFF1F5FF),
              borderRadius: BorderRadius.circular(12),
            ),

            child: const Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: Color(0xFF2563EB),
                ),

                SizedBox(width: 7),

                Text(
                  'Use Report Scam to submit a report.',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2563EB),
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
  // ERROR
  // ============================================================

  Widget _errorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF1D5D5),
        ),
      ),

      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,

            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F0),
              borderRadius: BorderRadius.circular(18),
            ),

            child: const Icon(
              Icons.cloud_off_rounded,
              color: Color(0xFFDC2626),
              size: 31,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Unable to Load Reports',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172033),
            ),
          ),

          const SizedBox(height: 7),

          Text(
            errorMessage ??
                'Something went wrong while loading your reports.',
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF718096),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 18),

          FilledButton.icon(
            onPressed: _loadReports,

            style: FilledButton.styleFrom(
              backgroundColor:
                  const Color(0xFF2563EB),

              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            icon: const Icon(
              Icons.refresh_rounded,
              size: 18,
            ),

            label: const Text(
              'Try Again',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}