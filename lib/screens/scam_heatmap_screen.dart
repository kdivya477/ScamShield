import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/api_service.dart';

class ScamHeatmapScreen extends StatefulWidget {
  const ScamHeatmapScreen({super.key});

  @override
  State<ScamHeatmapScreen> createState() => _ScamHeatmapScreenState();
}

class _ScamHeatmapScreenState extends State<ScamHeatmapScreen> {
  late Future<Map<String, dynamic>> _locationFuture;

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF1F5FB);
  static const Color darkText = Color(0xFF172033);
  static const Color greyText = Color(0xFF718096);

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  void _loadLocations() {
    _locationFuture = ApiService.getLocationStatistics();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadLocations();
    });

    await _locationFuture;
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is int) return value;

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ??
        double.tryParse(value.toString())?.toInt() ??
        0;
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
              Icons.map_rounded,
              color: primaryBlue,
              size: 24,
            ),
            SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scam Heatmap',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Scam activity across India',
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
            onPressed: _refresh,
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryBlue,
            ),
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
            return _buildError(snapshot.error.toString());
          }

          final data = snapshot.data ?? {};

          final rawCities = data['city_statistics'];

          final List<Map<String, dynamic>> cities = [];

          if (rawCities is List) {
            for (final item in rawCities) {
              if (item is Map) {
                cities.add(
                  Map<String, dynamic>.from(item),
                );
              }
            }
          }

          if (cities.isEmpty) {
            return RefreshIndicator(
              color: primaryBlue,
              backgroundColor: Colors.white,
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 150),
                  _buildEmptyState(),
                  const SizedBox(height: 40),
                ],
              ),
            );
          }

          final markers = <Marker>[];
          final circles = <CircleMarker>[];

          int mappedCities = 0;
          int totalReports = 0;

          for (final city in cities) {
            final cityName = city['city']?.toString() ?? '';

            final reportCount = _toInt(
              city['report_count'],
            );

            totalReports += reportCount;

            final location = _getCityLocation(cityName);

            if (location == null) {
              continue;
            }

            mappedCities++;

            markers.add(
              Marker(
                point: location,
                width: 125,
                height: 92,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _getHeatColor(reportCount),
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: 0.15,
                            ),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '$reportCount reports',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.location_on_rounded,
                      color: _getHeatColor(reportCount),
                      size: 37,
                    ),
                  ],
                ),
              ),
            );

            final double radius = _getCircleRadius(reportCount);
            final Color heatColor = _getHeatColor(reportCount);

            circles.add(
              CircleMarker(
                point: location,
                radius: radius,
                useRadiusInMeter: false,
                borderStrokeWidth: 2,
                color: heatColor.withValues(
                  alpha: 0.24,
                ),
                borderColor: heatColor,
              ),
            );
          }

          return RefreshIndicator(
            color: primaryBlue,
            backgroundColor: Colors.white,
            onRefresh: _refresh,
            child: Column(
              children: [
                _buildMapHeader(
                  totalCities: cities.length,
                  mappedCities: mappedCities,
                  totalReports: totalReports,
                ),

                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(22),
                      topRight: Radius.circular(22),
                    ),
                    child: FlutterMap(
                      options: const MapOptions(
                        initialCenter: LatLng(
                          20.5937,
                          78.9629,
                        ),
                        initialZoom: 5,
                        minZoom: 3,
                        maxZoom: 18,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/'
                              '{z}/{x}/{y}.png',
                          userAgentPackageName:
                              'com.example.scamshield',
                        ),

                        if (circles.isNotEmpty)
                          CircleLayer(
                            circles: circles,
                          ),

                        if (markers.isNotEmpty)
                          MarkerLayer(
                            markers: markers,
                          ),
                      ],
                    ),
                  ),
                ),

                _buildLegend(),
              ],
            ),
          );
        },
      ),
    );
  }

  // --------------------------------------------------
  // MAP HEADER
  // --------------------------------------------------

  Widget _buildMapHeader({
    required int totalCities,
    required int mappedCities,
    required int totalReports,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        16,
        15,
        16,
        14,
      ),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(
                    alpha: 0.10,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scam Report Map',
                      style: TextStyle(
                        color: darkText,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Explore scam concentration by city.',
                      style: TextStyle(
                        color: greyText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: _buildHeaderStat(
                  icon: Icons.location_city_rounded,
                  value: '$totalCities',
                  label: 'Cities',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHeaderStat(
                  icon: Icons.pin_drop_rounded,
                  value: '$mappedCities',
                  label: 'Mapped',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHeaderStat(
                  icon: Icons.description_rounded,
                  value: '$totalReports',
                  label: 'Reports',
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
        horizontal: 8,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: primaryBlue,
            size: 18,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: darkText,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: const TextStyle(
              color: greyText,
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // LEGEND
  // --------------------------------------------------

  Widget _buildLegend() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.05,
            ),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.layers_rounded,
                color: darkText,
                size: 18,
              ),
              SizedBox(width: 7),
              Text(
                'Heatmap Legend',
                style: TextStyle(
                  color: darkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              Expanded(
                child: _legendItem(
                  color: const Color(0xFF22C55E),
                  text: '1–2',
                ),
              ),
              Expanded(
                child: _legendItem(
                  color: const Color(0xFFF59E0B),
                  text: '3–4',
                ),
              ),
              Expanded(
                child: _legendItem(
                  color: const Color(0xFFF97316),
                  text: '5–9',
                ),
              ),
              Expanded(
                child: _legendItem(
                  color: const Color(0xFFDC2626),
                  text: '10+',
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          const Text(
            'Number of reported scams',
            style: TextStyle(
              color: greyText,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem({
    required Color color,
    required String text,
  }) {
    return Row(
      children: [
        Container(
          width: 17,
          height: 17,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(
              alpha: 0.28,
            ),
            border: Border.all(
              color: color,
              width: 1.5,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: darkText,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // HEAT COLORS
  // --------------------------------------------------

  Color _getHeatColor(int reportCount) {
    if (reportCount >= 10) {
      return const Color(0xFFDC2626);
    }

    if (reportCount >= 5) {
      return const Color(0xFFF97316);
    }

    if (reportCount >= 3) {
      return const Color(0xFFF59E0B);
    }

    return const Color(0xFF22C55E);
  }

  double _getCircleRadius(int reportCount) {
    if (reportCount >= 10) {
      return 50;
    }

    if (reportCount >= 5) {
      return 35;
    }

    if (reportCount >= 3) {
      return 25;
    }

    return 15;
  }

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: primaryBlue.withValues(
                alpha: 0.10,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.map_outlined,
              color: primaryBlue,
              size: 42,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'No location data available',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'The scam map will appear here when location-based reports are available.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: greyText,
              fontSize: 13,
              height: 1.45,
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: primaryBlue.withValues(
                alpha: 0.10,
              ),
              shape: BoxShape.circle,
            ),
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(
                color: primaryBlue,
                strokeWidth: 3,
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Loading scam map',
            style: TextStyle(
              color: darkText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Preparing location data...',
            style: TextStyle(
              color: greyText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // ERROR
  // --------------------------------------------------

  Widget _buildError(String message) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.map_outlined,
                color: Color(0xFFDC2626),
                size: 40,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Unable to load scam locations',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: darkText,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'We could not retrieve the map data right now.',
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
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: greyText,
                  fontSize: 11,
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _refresh,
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

  // --------------------------------------------------
  // CITY COORDINATES
  // --------------------------------------------------

  LatLng? _getCityLocation(String city) {
    switch (city.trim().toLowerCase()) {
      case 'vijayawada':
        return const LatLng(
          16.5062,
          80.6480,
        );

      case 'guntur':
        return const LatLng(
          16.3067,
          80.4365,
        );

      case 'chilakaluripet':
        return const LatLng(
          16.0896,
          80.1676,
        );

      case 'chirala':
        return const LatLng(
          15.8246,
          80.3521,
        );

      case 'hyderabad':
        return const LatLng(
          17.3850,
          78.4867,
        );

      case 'visakhapatnam':
        return const LatLng(
          17.6868,
          83.2185,
        );

      case 'chennai':
        return const LatLng(
          13.0827,
          80.2707,
        );

      case 'bangalore':
      case 'bengaluru':
        return const LatLng(
          12.9716,
          77.5946,
        );

      case 'mumbai':
        return const LatLng(
          19.0760,
          72.8777,
        );

      case 'delhi':
      case 'new delhi':
        return const LatLng(
          28.6139,
          77.2090,
        );

      case 'pune':
        return const LatLng(
          18.5204,
          73.8567,
        );

      case 'kolkata':
        return const LatLng(
          22.5726,
          88.3639,
        );

      case 'ahmedabad':
        return const LatLng(
          23.0225,
          72.5714,
        );

      case 'jaipur':
        return const LatLng(
          26.9124,
          75.7873,
        );

      case 'kochi':
        return const LatLng(
          9.9312,
          76.2673,
        );

      default:
        return null;
    }
  }
}