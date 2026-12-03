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

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF1F5FB);
  static const Color darkText = Color(0xFF172033);
  static const Color greyText = Color(0xFF718096);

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
              Icons.location_on_rounded,
              color: primaryBlue,
              size: 25,
            ),
            SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Location Statistics',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Scam activity by location',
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
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryBlue,
            ),
            onPressed: () {
              setState(() {
                _loadLocationStatistics();
              });
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _locationFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }

          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          }

          final data = snapshot.data ?? {};

          final List<dynamic> cities =
              data['city_statistics'] is List
                  ? List<dynamic>.from(data['city_statistics'])
                  : [];

          final List<dynamic> states =
              data['state_statistics'] is List
                  ? List<dynamic>.from(data['state_statistics'])
                  : [];

          return RefreshIndicator(
            color: primaryBlue,
            backgroundColor: Colors.white,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
              children: [
                _buildHeroHeader(
                  stateCount: states.length,
                  cityCount: cities.length,
                ),

                const SizedBox(height: 22),

                _buildSectionHeader(
                  icon: Icons.map_rounded,
                  title: 'Reports by State',
                  subtitle: 'State-wise scam activity',
                  count: states.length,
                ),

                const SizedBox(height: 12),

                if (states.isEmpty)
                  _buildEmptyCard(
                    icon: Icons.map_outlined,
                    title: 'No state data available',
                    message: 'State statistics will appear here when reports are available.',
                  )
                else
                  ...states.map((item) {
                    final Map<String, dynamic> state =
                        Map<String, dynamic>.from(item);

                    final String stateName =
                        state['state']?.toString() ?? 'Unknown';

                    final int reportCount = int.tryParse(
                          state['report_count']?.toString() ?? '0',
                        ) ??
                        0;

                    final double totalLoss = double.tryParse(
                          state['total_loss']?.toString() ?? '0',
                        ) ??
                        0;

                    final int highRisk = int.tryParse(
                          state['high_risk_reports']?.toString() ?? '0',
                        ) ??
                        0;

                    return _buildStateCard(
                      stateName: stateName,
                      reportCount: reportCount,
                      totalLoss: totalLoss,
                      highRisk: highRisk,
                    );
                  }),

                const SizedBox(height: 28),

                _buildSectionHeader(
                  icon: Icons.location_city_rounded,
                  title: 'Reports by City',
                  subtitle: 'City-wise scam activity',
                  count: cities.length,
                ),

                const SizedBox(height: 12),

                if (cities.isEmpty)
                  _buildEmptyCard(
                    icon: Icons.location_city_outlined,
                    title: 'No city data available',
                    message: 'City statistics will appear here when reports are available.',
                  )
                else
                  ...cities.map((item) {
                    final Map<String, dynamic> city =
                        Map<String, dynamic>.from(item);

                    final String cityName =
                        city['city']?.toString() ?? 'Unknown';

                    final String stateName =
                        city['state']?.toString() ?? '';

                    final int reportCount = int.tryParse(
                          city['report_count']?.toString() ?? '0',
                        ) ??
                        0;

                    final double totalLoss = double.tryParse(
                          city['total_loss']?.toString() ?? '0',
                        ) ??
                        0;

                    final int highRisk = int.tryParse(
                          city['high_risk_reports']?.toString() ?? '0',
                        ) ??
                        0;

                    return _buildCityCard(
                      cityName: cityName,
                      stateName: stateName,
                      reportCount: reportCount,
                      totalLoss: totalLoss,
                      highRisk: highRisk,
                    );
                  }),

                const SizedBox(height: 22),

                _buildInformationCard(),

                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  // --------------------------------------------------
  // HERO HEADER
  // --------------------------------------------------

  Widget _buildHeroHeader({
    required int stateCount,
    required int cityCount,
  }) {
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
            color: primaryBlue.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Scam Locations',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Understand where scam reports are being submitted across different locations.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.86),
              fontSize: 14,
              height: 1.45,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _buildHeroStat(
                  icon: Icons.map_rounded,
                  value: '$stateCount',
                  label: 'States',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildHeroStat(
                  icon: Icons.location_city_rounded,
                  value: '$cityCount',
                  label: 'Cities',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 21,
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SECTION HEADER
  // --------------------------------------------------

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required int count,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: primaryBlue.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: primaryBlue,
            size: 22,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: greyText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        if (count > 0)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: darkText,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  // --------------------------------------------------
  // STATE CARD
  // --------------------------------------------------

  Widget _buildStateCard({
    required String stateName,
    required int reportCount,
    required double totalLoss,
    required int highRisk,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE7ECF3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.map_rounded,
                  color: primaryBlue,
                  size: 24,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Text(
                  stateName,
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$reportCount reports',
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            height: 1,
            color: const Color(0xFFF0F2F6),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  icon: Icons.currency_rupee_rounded,
                  label: 'Reported Loss',
                  value: '₹${totalLoss.toStringAsFixed(2)}',
                  iconColor: const Color(0xFF0F9D8A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetric(
                  icon: Icons.warning_amber_rounded,
                  label: 'High Risk',
                  value: '$highRisk',
                  iconColor: const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // CITY CARD
  // --------------------------------------------------

  Widget _buildCityCard({
    required String cityName,
    required String stateName,
    required int reportCount,
    required double totalLoss,
    required int highRisk,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE7ECF3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.location_city_rounded,
                  color: primaryBlue,
                  size: 25,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cityName,
                      style: const TextStyle(
                        color: darkText,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (stateName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.map_outlined,
                            size: 14,
                            color: greyText,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              stateName,
                              style: const TextStyle(
                                color: greyText,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$reportCount',
                      style: const TextStyle(
                        color: primaryBlue,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'Reports',
                      style: TextStyle(
                        color: greyText,
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  icon: Icons.currency_rupee_rounded,
                  label: 'Loss',
                  value: '₹${totalLoss.toStringAsFixed(2)}',
                  iconColor: const Color(0xFF0F9D8A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetric(
                  icon: Icons.warning_amber_rounded,
                  label: 'High Risk',
                  value: '$highRisk',
                  iconColor: const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // METRIC
  // --------------------------------------------------

  Widget _buildMetric({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: greyText,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY CARD
  // --------------------------------------------------

  Widget _buildEmptyCard({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE7ECF3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF94A3B8),
            size: 40,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: darkText,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: greyText,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // INFORMATION CARD
  // --------------------------------------------------

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFD8E8FF),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primaryBlue.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: primaryBlue,
              size: 21,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About these statistics',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Location statistics are calculated from scam reports stored in the ScamShield database.',
                  style: TextStyle(
                    color: greyText,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // LOADING
  // --------------------------------------------------

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: primaryBlue.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Padding(
                padding: EdgeInsets.all(19),
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: primaryBlue,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Loading location statistics',
              style: TextStyle(
                color: darkText,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Please wait...',
              style: TextStyle(
                color: greyText,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ERROR
  // --------------------------------------------------

  Widget _buildErrorState(String error) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.location_off_rounded,
                color: Color(0xFFDC2626),
                size: 38,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Unable to load statistics',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: darkText,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'We could not retrieve the location data right now.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: greyText,
                fontSize: 13,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFE7ECF3),
                ),
              ),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: greyText,
                  fontSize: 11,
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _loadLocationStatistics();
                });
              },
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
        ),
      ),
    );
  }
}