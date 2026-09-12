import 'package:flutter/material.dart';

import '../services/api_service.dart';

class LocationStatisticsScreen extends StatefulWidget {
  const LocationStatisticsScreen({super.key});

  @override
  State<LocationStatisticsScreen> createState() =>
      _LocationStatisticsScreenState();
}

class _LocationStatisticsScreenState
    extends State<LocationStatisticsScreen> {
  late Future<Map<String, dynamic>> _locationFuture;

  @override
  void initState() {
    super.initState();
    _loadLocationStatistics();
  }

  void _loadLocationStatistics() {
    _locationFuture = ApiService.getLocationStatistics();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadLocationStatistics();
    });

    await _locationFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Location Statistics',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _locationFuture,
        builder: (context, snapshot) {
          // --------------------------------------------------
          // LOADING
          // --------------------------------------------------

          if (snapshot.connectionState == ConnectionState.waiting) {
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Unable to load location statistics',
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
                          _loadLocationStatistics();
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

          // --------------------------------------------------
          // DATA
          // --------------------------------------------------

          final data = snapshot.data ?? {};

          final List<dynamic> cities =
              data['city_statistics'] is List
                  ? List<dynamic>.from(
                      data['city_statistics'],
                    )
                  : [];

          final List<dynamic> states =
              data['state_statistics'] is List
                  ? List<dynamic>.from(
                      data['state_statistics'],
                    )
                  : [];

          // --------------------------------------------------
          // UI
          // --------------------------------------------------

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // --------------------------------------------------
                // HEADER
                // --------------------------------------------------

                const Text(
                  'Scam Locations',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'See where scam reports are being submitted.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 30),

                // --------------------------------------------------
                // STATE SECTION
                // --------------------------------------------------

                const Text(
                  'Reports by State',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                if (states.isEmpty)
                  _buildEmptyCard(
                    'No state statistics available.',
                  )
                else
                  ...states.map((item) {
                    final Map<String, dynamic> state =
                        Map<String, dynamic>.from(item);

                    final String stateName =
                        state['state']?.toString() ?? 'Unknown';

                    final int reportCount =
                        int.tryParse(
                              state['report_count']?.toString() ?? '0',
                            ) ??
                            0;

                    final double totalLoss =
                        double.tryParse(
                              state['total_loss']?.toString() ?? '0',
                            ) ??
                            0;

                    final int highRisk =
                        int.tryParse(
                              state['high_risk_reports']?.toString() ?? '0',
                            ) ??
                            0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 30,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    stateName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$reportCount reports',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            Text(
                              'Reported Loss: '
                              '₹${totalLoss.toStringAsFixed(2)}',
                            ),

                            const SizedBox(height: 6),

                            Text(
                              'High/Critical Risk: $highRisk',
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 25),

                // --------------------------------------------------
                // CITY SECTION
                // --------------------------------------------------

                const Text(
                  'Reports by City',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                if (cities.isEmpty)
                  _buildEmptyCard(
                    'No city statistics available.',
                  )
                else
                  ...cities.map((item) {
                    final Map<String, dynamic> city =
                        Map<String, dynamic>.from(item);

                    final String cityName =
                        city['city']?.toString() ?? 'Unknown';

                    final String stateName =
                        city['state']?.toString() ?? '';

                    final int reportCount =
                        int.tryParse(
                              city['report_count']?.toString() ?? '0',
                            ) ??
                            0;

                    final double totalLoss =
                        double.tryParse(
                              city['total_loss']?.toString() ?? '0',
                            ) ??
                            0;

                    final int highRisk =
                        int.tryParse(
                              city['high_risk_reports']?.toString() ?? '0',
                            ) ??
                            0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // CITY ICON
                            const CircleAvatar(
                              child: Icon(
                                Icons.location_city,
                              ),
                            ),

                            const SizedBox(width: 14),

                            // CITY INFORMATION
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    cityName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  Text(
                                    stateName,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    'Loss: '
                                    '₹${totalLoss.toStringAsFixed(2)}',
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    'High Risk: $highRisk',
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 12),

                            // REPORT COUNT
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$reportCount',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Reports',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 20),

                // --------------------------------------------------
                // INFORMATION CARD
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
                            'Location statistics are calculated '
                            'from scam reports stored in the '
                            'ScamShield database.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY CARD
  // --------------------------------------------------

  Widget _buildEmptyCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}