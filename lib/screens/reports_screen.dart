import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'report_details.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() =>
      _ReportsScreenState();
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

    _searchController.addListener(
      _applyFilters,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadReports() {
    _reportsFuture = ApiService.getReports();
  }

  void _setReports(List<dynamic> reports) {
    _allReports = List<dynamic>.from(reports);
    _applyFilters();
  }

  void _applyFilters() {
    final search =
        _searchController.text.trim().toLowerCase();

    final filtered = _allReports.where((report) {
      if (report is! Map) {
        return false;
      }

      final data =
          Map<String, dynamic>.from(report);

      final title =
          data['title']
                  ?.toString()
                  .toLowerCase() ??
              '';

      final description =
          data['description']
                  ?.toString()
                  .toLowerCase() ??
              '';

      final category =
          (data['category_name'] ??
                  data['category'] ??
                  '')
              .toString()
              .toLowerCase();

      final status =
          data['status']
                  ?.toString()
                  .toLowerCase() ??
              '';

      final riskScore = _toInt(
        data['risk_score'],
      );

      final matchesSearch =
          search.isEmpty ||
          title.contains(search) ||
          description.contains(search) ||
          category.contains(search);

      final matchesStatus =
          _selectedStatus == 'All' ||
          status ==
              _selectedStatus.toLowerCase();

      final matchesRisk =
          _selectedRisk == 'All' ||
          _matchesRisk(
            riskScore,
            _selectedRisk,
          );

      return matchesSearch &&
          matchesStatus &&
          matchesRisk;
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

    return int.tryParse(
          value.toString(),
        ) ??
        double.tryParse(
              value.toString(),
            )?.toInt() ??
        0;
  }

  Future<void> _refresh() async {
    setState(() {
      _loadReports();
    });

    try {
      final reports = await _reportsFuture;

      if (!mounted) return;

      setState(() {
        _setReports(reports);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {});
    }
  }

  void _openReportDetails(int reportId) {
    if (reportId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to open report details.',
          ),
        ),
      );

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
  }

  bool _matchesRisk(
    int score,
    String risk,
  ) {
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
        return Icons.verified;

      case 'pending':
        return Icons.hourglass_top;

      case 'rejected':
        return Icons.cancel;

      default:
        return Icons.info_outline;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return Colors.green;

      case 'pending':
        return Colors.orange;

      case 'rejected':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Scam Reports',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _buildError(
              snapshot.error.toString(),
            );
          }

          final reports =
              snapshot.data ?? [];

          // IMPORTANT:
          // Always update the filtered list
          // when fresh API data arrives.
          if (_allReports.length != reports.length ||
              _allReports != reports) {
            WidgetsBinding.instance
                .addPostFrameCallback((_) {
              if (!mounted) return;

              _setReports(reports);
            });
          }

          return Column(
            children: [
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

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to load reports',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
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

  Widget _buildSearchAndFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        8,
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search scam reports...',
              prefixIcon:
                  const Icon(Icons.search),
              suffixIcon:
                  _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                          },
                          icon:
                              const Icon(Icons.clear),
                        )
                      : null,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child:
                    DropdownButtonFormField<String>(
                  initialValue: _selectedStatus,
                  decoration:
                      const InputDecoration(
                    labelText: 'Status',
                    border:
                        OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'All',
                      child: Text('All'),
                    ),
                    DropdownMenuItem(
                      value: 'Verified',
                      child: Text('Verified'),
                    ),
                    DropdownMenuItem(
                      value: 'Pending',
                      child: Text('Pending'),
                    ),
                    DropdownMenuItem(
                      value: 'Rejected',
                      child: Text('Rejected'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      _selectedStatus = value;
                    });

                    _applyFilters();
                  },
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child:
                    DropdownButtonFormField<String>(
                  initialValue: _selectedRisk,
                  decoration:
                      const InputDecoration(
                    labelText: 'Risk',
                    border:
                        OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'All',
                      child: Text('All'),
                    ),
                    DropdownMenuItem(
                      value: 'Low',
                      child: Text('Low'),
                    ),
                    DropdownMenuItem(
                      value: 'Moderate',
                      child: Text('Moderate'),
                    ),
                    DropdownMenuItem(
                      value: 'High',
                      child: Text('High'),
                    ),
                    DropdownMenuItem(
                      value: 'Critical',
                      child: Text('Critical'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;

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

  Widget _buildReportsList() {
    if (_allReports.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 150),
            Icon(
              Icons.description_outlined,
              size: 70,
            ),
            SizedBox(height: 15),
            Center(
              child: Text(
                'No scam reports available.',
                style: TextStyle(
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_filteredReports.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 100),
          Icon(
            Icons.search_off,
            size: 70,
          ),
          SizedBox(height: 15),
          Center(
            child: Text(
              'No matching reports found.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              'Try changing your search or filters.',
            ),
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
          8,
          16,
          16,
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
              report['description']
                      ?.toString() ??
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

    return Card(
      margin:
          const EdgeInsets.only(bottom: 15),
      elevation: 3,
      child: InkWell(
        onTap: () {
          _openReportDetails(reportId);
        },
        borderRadius:
            BorderRadius.circular(12),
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
                  const Icon(
                    Icons.report_problem,
                    size: 38,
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
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                description.isEmpty
                    ? 'No description provided.'
                    : description,
                maxLines: 3,
                overflow:
                    TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar:
                        const Icon(
                      Icons.category,
                      size: 18,
                    ),
                    label:
                        Text(category),
                  ),
                  Chip(
                    avatar:
                        const Icon(
                      Icons.warning,
                      size: 18,
                    ),
                    label:
                        Text(
                      'Risk: $riskScore',
                    ),
                  ),
                  Chip(
                    avatar: Icon(
                      _getStatusIcon(status),
                      size: 18,
                      color: statusColor,
                    ),
                    label:
                        Text(
                      _getStatusText(status),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              const Row(
                children: [
                  Icon(
                    Icons.touch_app,
                    size: 18,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Tap to view full details',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                  Spacer(),
                  Icon(
                    Icons.arrow_forward,
                    size: 18,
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