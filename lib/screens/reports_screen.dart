import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'report_details.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Future<List<dynamic>> _reportsFuture;

  final TextEditingController _searchController =
      TextEditingController();

  String _selectedStatus = 'All';
  String _selectedRisk = 'All';

  List<dynamic> _allReports = [];
  List<dynamic> _filteredReports = [];

  @override
  void initState() {
    super.initState();

    _loadReports();

    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD REPORTS
  // ============================================================

  void _loadReports() {
    _reportsFuture = ApiService.getReports();
  }

  void _setReports(List<dynamic> reports) {
    _allReports = List<dynamic>.from(reports);
    _applyFilters();
  }

  // ============================================================
  // FILTER REPORTS
  // ============================================================

  void _applyFilters() {
    final search = _searchController.text.trim().toLowerCase();

    final filtered = _allReports.where((report) {
      if (report is! Map) {
        return false;
      }

      final data = Map<String, dynamic>.from(report);

      final title =
          data['title']?.toString().toLowerCase() ?? '';

      final description =
          data['description']?.toString().toLowerCase() ?? '';

      final category =
          (data['category_name'] ?? data['category'] ?? '')
              .toString()
              .toLowerCase();

      final status =
          data['status']?.toString().toLowerCase() ?? '';

      final riskScore = _toInt(data['risk_score']);

      final matchesSearch =
          search.isEmpty ||
          title.contains(search) ||
          description.contains(search) ||
          category.contains(search);

      final matchesStatus =
          _selectedStatus == 'All' ||
          status == _selectedStatus.toLowerCase();

      final matchesRisk =
          _selectedRisk == 'All' ||
          _matchesRisk(riskScore, _selectedRisk);

      return matchesSearch && matchesStatus && matchesRisk;
    }).toList();

    if (!mounted) {
      _filteredReports = filtered;
      return;
    }

    setState(() {
      _filteredReports = filtered;
    });
  }

  int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ??
        double.tryParse(value.toString())?.toInt() ??
        0;
  }

  bool _matchesRisk(int score, String risk) {
    switch (risk) {
      case 'Low':
        return score < 25;

      case 'Moderate':
        return score >= 25 && score < 50;

      case 'High':
        return score >= 50 && score < 75;

      case 'Critical':
        return score >= 75;

      default:
        return true;
    }
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refresh() async {
    setState(() {
      _loadReports();
    });

    try {
      final reports = await _reportsFuture;

      if (!mounted) {
        return;
      }

      setState(() {
        _setReports(reports);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {});
    }
  }

  // ============================================================
  // OPEN REPORT DETAILS
  // ============================================================

  void _openReportDetails(int reportId) {
    if (reportId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Unable to open report details.',
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
  // STATUS HELPERS
  // ============================================================

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return 'Verified';

      case 'pending':
        return 'Pending';

      case 'rejected':
        return 'Rejected';

      default:
        return status;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return Icons.verified_rounded;

      case 'pending':
        return Icons.hourglass_top_rounded;

      case 'rejected':
        return Icons.cancel_rounded;

      default:
        return Icons.info_outline_rounded;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return const Color(0xFF16A34A);

      case 'pending':
        return const Color(0xFFD97706);

      case 'rejected':
        return const Color(0xFFDC2626);

      default:
        return const Color(0xFF64748B);
    }
  }

  // ============================================================
  // RISK HELPERS
  // ============================================================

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

  Color _getRiskColor(int score) {
    if (score >= 75) {
      return const Color(0xFFB91C1C);
    }

    if (score >= 50) {
      return const Color(0xFFDC2626);
    }

    if (score >= 25) {
      return const Color(0xFFD97706);
    }

    return const Color(0xFF16A34A);
  }

  Color _getRiskBackground(int score) {
    if (score >= 75) {
      return const Color(0xFFFEE2E2);
    }

    if (score >= 50) {
      return const Color(0xFFFEF2F2);
    }

    if (score >= 25) {
      return const Color(0xFFFFF7ED);
    }

    return const Color(0xFFF0FDF4);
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
        elevation: 0,
        surfaceTintColor: Colors.white,
        titleSpacing: 18,

        leading: Container(
          margin: const EdgeInsets.only(
            left: 12,
            top: 8,
            bottom: 8,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.shield_rounded,
            color: Color(0xFF2563EB),
          ),
        ),

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scam Reports',
              style: TextStyle(
                color: Color(0xFF172033),
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Community scam intelligence',
              style: TextStyle(
                color: Color(0xFF718096),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return _buildLoading();
          }

          if (snapshot.hasError) {
            return _buildError(
              snapshot.error.toString(),
            );
          }

          final reports = snapshot.data ?? [];

          if (_allReports.length != reports.length ||
              _allReports != reports) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) {
                return;
              }

              _setReports(reports);
            });
          }

          return Column(
            children: [
              _buildTopHeader(),
              _buildSearchAndFilters(),
              Expanded(
                child: _buildReportsList(),
              ),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // TOP HEADER
  // ============================================================

  Widget _buildTopHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        16,
        14,
        16,
        4,
      ),
      padding: const EdgeInsets.all(20),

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
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB)
                .withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),

            child: const Icon(
              Icons.report_problem_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),

          const SizedBox(width: 14),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stay informed. Stay protected.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  'Browse scam reports shared by the ScamShield community.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.35,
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
  // SEARCH + FILTERS
  // ============================================================

  Widget _buildSearchAndFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        8,
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),

            child: TextField(
              controller: _searchController,

              decoration: InputDecoration(
                hintText: 'Search reports...',

                hintStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                ),

                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF2563EB),
                ),

                suffixIcon:
                    _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                            },
                            icon: const Icon(
                              Icons.clear_rounded,
                              color: Color(0xFF64748B),
                            ),
                          )
                        : null,

                border: InputBorder.none,

                contentPadding:
                    const EdgeInsets.symmetric(
                  vertical: 17,
                  horizontal: 8,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildFilterDropdown(
                  label: 'Status',
                  icon: Icons.tune_rounded,
                  value: _selectedStatus,
                  items: const [
                    'All',
                    'Verified',
                    'Pending',
                    'Rejected',
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      _selectedStatus = value;
                    });

                    _applyFilters();
                  },
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _buildFilterDropdown(
                  label: 'Risk',
                  icon: Icons.warning_amber_rounded,
                  value: _selectedRisk,
                  items: const [
                    'All',
                    'Low',
                    'Moderate',
                    'High',
                    'Critical',
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      _selectedRisk = value;
                    });

                    _applyFilters();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),

      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,

        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Color(0xFF64748B),
        ),

        decoration: InputDecoration(
          labelText: label,

          prefixIcon: Icon(
            icon,
            color: const Color(0xFF2563EB),
            size: 20,
          ),

          border: InputBorder.none,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
        ),

        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,

            child: Text(
              item,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }).toList(),

        onChanged: onChanged,
      ),
    );
  }

  // ============================================================
  // REPORT LIST
  // ============================================================

  Widget _buildReportsList() {
    if (_allReports.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),

          children: [
            const SizedBox(height: 70),

            _buildEmptyState(
              icon: Icons.description_outlined,
              title: 'No scam reports yet',
              message:
                  'There are currently no reports available.',
            ),
          ],
        ),
      );
    }

    if (_filteredReports.isEmpty) {
      return ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        children: [
          const SizedBox(height: 60),

          _buildEmptyState(
            icon: Icons.search_off_rounded,
            title: 'No matching reports',
            message:
                'Try changing your search or filters.',
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,

      child: ListView.builder(
        physics:
            const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(
          16,
          6,
          16,
          24,
        ),

        itemCount: _filteredReports.length,

        itemBuilder: (context, index) {
          final report =
              Map<String, dynamic>.from(
            _filteredReports[index],
          );

          final reportId =
              _toInt(report['id']);

          final title =
              report['title']?.toString() ??
                  'Unknown Scam';

          final description =
              report['description']?.toString() ??
                  '';

          final category =
              (report['category_name'] ??
                      report['category'] ??
                      'General')
                  .toString();

          final status =
              report['status']?.toString() ??
                  'unknown';

          final riskScore =
              _toInt(report['risk_score']);

          return _buildReportCard(
            reportId: reportId,
            title: title,
            description: description,
            category: category,
            status: status,
            riskScore: riskScore,
          );
        },
      ),
    );
  }

  // ============================================================
  // REPORT CARD
  // ============================================================

  Widget _buildReportCard({
    required int reportId,
    required String title,
    required String description,
    required String category,
    required String status,
    required int riskScore,
  }) {
    final statusColor =
        _getStatusColor(status);

    final riskColor =
        _getRiskColor(riskScore);

    final riskBackground =
        _getRiskBackground(riskScore);

    final riskLevel =
        _getRiskLevel(riskScore);

    return Container(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE5EAF2),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.045,
            ),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),

        child: InkWell(
          onTap: () {
            _openReportDetails(reportId);
          },

          borderRadius: BorderRadius.circular(20),

          child: Padding(
            padding: const EdgeInsets.all(17),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                // =================================================
                // TOP ROW
                // =================================================

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Container(
                      width: 48,
                      height: 48,

                      decoration: BoxDecoration(
                        color:
                            const Color(0xFFEFF6FF),
                        borderRadius:
                            BorderRadius.circular(14),
                      ),

                      child: const Icon(
                        Icons.report_problem_rounded,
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
                              fontWeight:
                                  FontWeight.w800,
                              color:
                                  Color(0xFF172033),
                              height: 1.25,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  FontWeight.w600,
                              color:
                                  Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF94A3B8),
                      size: 25,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // =================================================
                // DESCRIPTION
                // =================================================

                Text(
                  description.isEmpty
                      ? 'No description provided.'
                      : description,

                  maxLines: 3,
                  overflow:
                      TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: Color(0xFF64748B),
                  ),
                ),

                const SizedBox(height: 14),

                // =================================================
                // RISK + STATUS
                // =================================================

                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 9,
                        ),

                        decoration: BoxDecoration(
                          color: riskBackground,
                          borderRadius:
                              BorderRadius.circular(12),
                        ),

                        child: Row(
                          children: [
                            Icon(
                              Icons
                                  .warning_amber_rounded,
                              size: 18,
                              color: riskColor,
                            ),

                            const SizedBox(width: 7),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    'Risk',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: riskColor,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),

                                  Text(
                                    '$riskLevel • $riskScore',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: riskColor,
                                      fontWeight:
                                          FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 9),

                    Expanded(
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 9,
                        ),

                        decoration: BoxDecoration(
                          color:
                              statusColor.withValues(
                            alpha: 0.08,
                          ),
                          borderRadius:
                              BorderRadius.circular(12),
                        ),

                        child: Row(
                          children: [
                            Icon(
                              _getStatusIcon(status),
                              size: 18,
                              color: statusColor,
                            ),

                            const SizedBox(width: 7),

                            Expanded(
                              child: Text(
                                _getStatusText(status),
                                overflow:
                                    TextOverflow.ellipsis,

                                style: TextStyle(
                                  fontSize: 12,
                                  color: statusColor,
                                  fontWeight:
                                      FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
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
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 30,
      ),

      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,

            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),

            child: Icon(
              icon,
              size: 40,
              color: const Color(0xFF2563EB),
            ),
          ),

          const SizedBox(height: 18),

          Text(
            title,
            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172033),
            ),
          ),

          const SizedBox(height: 7),

          Text(
            message,
            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize:
            MainAxisSize.min,

        children: [
          Container(
            width: 68,
            height: 68,

            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius:
                  BorderRadius.circular(20),
            ),

            child: const Padding(
              padding: EdgeInsets.all(21),

              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: Color(0xFF2563EB),
              ),
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Loading scam reports...',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildError(String message) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(22),

            border: Border.all(
              color: const Color(0xFFE5EAF2),
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: 0.05,
                ),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),

          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,

                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius:
                      BorderRadius.circular(20),
                ),

                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 38,
                  color: Color(0xFFDC2626),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Unable to load reports',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF172033),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Something went wrong while connecting to ScamShield.',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF718096),
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                message,
                maxLines: 3,
                overflow:
                    TextOverflow.ellipsis,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF94A3B8),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 48,

                child: FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _loadReports();
                    });
                  },

                  style:
                      FilledButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF2563EB),

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(13),
                    ),
                  ),

                  icon: const Icon(
                    Icons.refresh_rounded,
                  ),

                  label: const Text(
                    'Try Again',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}