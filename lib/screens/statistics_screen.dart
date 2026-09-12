import 'package:flutter/material.dart';

import '../services/api_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() =>
      _StatisticsScreenState();
}

class _StatisticsScreenState
    extends State<StatisticsScreen> {
  late Future<Map<String, dynamic>> _statisticsFuture;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  void _loadStatistics() {
    _statisticsFuture =
        ApiService.getStatistics();
  }

  Future<void> _refreshStatistics() async {
    setState(() {
      _loadStatistics();
    });

    await _statisticsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Scam Statistics',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _statisticsFuture,
        builder: (context, snapshot) {
          // --------------------------------------------------
          // LOADING
          // --------------------------------------------------

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // --------------------------------------------------
          // ERROR
          // --------------------------------------------------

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
                      'Unable to load statistics',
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
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _loadStatistics();
                        });
                      },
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

          // --------------------------------------------------
          // DATA
          // --------------------------------------------------

          final data = snapshot.data ?? {};

          final int totalReports =
              int.tryParse(
                    data['total_reports']
                            ?.toString() ??
                        '0',
                  ) ??
                  0;

          final int pendingReports =
              int.tryParse(
                    data['pending_reports']
                            ?.toString() ??
                        '0',
                  ) ??
                  0;

          final int verifiedReports =
              int.tryParse(
                    data['verified_reports']
                            ?.toString() ??
                        '0',
                  ) ??
                  0;

          final int rejectedReports =
              int.tryParse(
                    data['rejected_reports']
                            ?.toString() ??
                        '0',
                  ) ??
                  0;

          final int highRiskReports =
              int.tryParse(
                    data['high_risk_reports']
                            ?.toString() ??
                        '0',
                  ) ??
                  0;

          final double totalLoss =
              double.tryParse(
                    data['total_loss']
                            ?.toString() ??
                        '0',
                  ) ??
                  0;

          final List<dynamic> categories =
              data['category_statistics'] is List
                  ? List<dynamic>.from(
                      data['category_statistics'],
                    )
                  : [];

          // --------------------------------------------------
          // SCREEN
          // --------------------------------------------------

          return RefreshIndicator(
            onRefresh: _refreshStatistics,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Scam Overview',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Overview of scam reports recorded '
                  'in the ScamShield system.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 25),

                // TOTAL REPORTS

                _buildStatisticCard(
                  icon: Icons.assessment,
                  title: 'Total Reports',
                  value: totalReports.toString(),
                ),

                const SizedBox(height: 12),

                // PENDING

                _buildStatisticCard(
                  icon: Icons.pending,
                  title: 'Pending Reports',
                  value: pendingReports.toString(),
                ),

                const SizedBox(height: 12),

                // VERIFIED

                _buildStatisticCard(
                  icon: Icons.verified,
                  title: 'Verified Reports',
                  value: verifiedReports.toString(),
                ),

                const SizedBox(height: 12),

                // REJECTED

                _buildStatisticCard(
                  icon: Icons.cancel,
                  title: 'Rejected Reports',
                  value: rejectedReports.toString(),
                ),

                const SizedBox(height: 12),

                // HIGH RISK

                _buildStatisticCard(
                  icon: Icons.warning,
                  title: 'High / Critical Risk',
                  value: highRiskReports.toString(),
                ),

                const SizedBox(height: 12),

                // LOSS

                _buildStatisticCard(
                  icon: Icons.currency_rupee,
                  title: 'Total Reported Loss',
                  value:
                      '₹${totalLoss.toStringAsFixed(2)}',
                ),

                const SizedBox(height: 30),

                // --------------------------------------------------
                // CATEGORY STATISTICS
                // --------------------------------------------------

                const Text(
                  'Reports by Category',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                if (categories.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No category statistics available.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...categories.map((item) {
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
                        int.tryParse(
                              category['report_count']
                                      ?.toString() ??
                                  '0',
                            ) ??
                            0;

                    return Card(
                      margin:
                          const EdgeInsets.only(
                        bottom: 10,
                      ),
                      child: ListTile(
                        leading:
                            const CircleAvatar(
                          child: Icon(
                            Icons.category,
                          ),
                        ),
                        title: Text(
                          name,
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        trailing: Text(
                          count.toString(),
                          style:
                              const TextStyle(
                            fontSize: 20,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 20),

                // --------------------------------------------------
                // INFORMATION
                // --------------------------------------------------

                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Statistics are calculated from '
                            'reports stored in the ScamShield database.',
                          ),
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

  // ============================================================
  // STATISTIC CARD
  // ============================================================

  Widget _buildStatisticCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(
              icon,
              size: 42,
            ),

            const SizedBox(width: 18),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}