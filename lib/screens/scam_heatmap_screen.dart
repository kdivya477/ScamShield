import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/api_service.dart';

class ScamHeatmapScreen extends StatefulWidget {
  const ScamHeatmapScreen({super.key});

  @override
  State<ScamHeatmapScreen> createState() =>
      _ScamHeatmapScreenState();
}

class _ScamHeatmapScreenState
    extends State<ScamHeatmapScreen> {
  late Future<Map<String, dynamic>> _locationFuture;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  void _loadLocations() {
    _locationFuture =
        ApiService.getLocationStatistics();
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

    return int.tryParse(
          value.toString(),
        ) ??
        double.tryParse(
              value.toString(),
            )?.toInt() ??
        0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Scam Heatmap',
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
      body: FutureBuilder<Map<String, dynamic>>(
        future: _locationFuture,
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

          final data =
              snapshot.data ?? {};

          final rawCities =
              data['city_statistics'];

          final List<Map<String, dynamic>> cities = [];

          if (rawCities is List) {
            for (final item in rawCities) {
              if (item is Map) {
                cities.add(
                  Map<String, dynamic>.from(
                    item,
                  ),
                );
              }
            }
          }

          if (cities.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Icon(
                    Icons.map_outlined,
                    size: 70,
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'No location data available.',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final markers = <Marker>[];
          final circles = <CircleMarker>[];

          for (final city in cities) {
            final cityName =
                city['city']?.toString() ?? '';

            final reportCount =
                _toInt(
              city['report_count'],
            );

            final location =
                _getCityLocation(cityName);

            // Ignore cities that don't have
            // coordinates yet.
            if (location == null) {
              continue;
            }

            markers.add(
              Marker(
                point: location,
                width: 120,
                height: 85,
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration:
                          BoxDecoration(
                        color: Colors.red,
                        borderRadius:
                            BorderRadius.circular(
                          8,
                        ),
                      ),
                      child: Text(
                        '$reportCount reports',
                        style:
                            const TextStyle(
                          color: Colors.white,
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 35,
                    ),
                  ],
                ),
              ),
            );

            double radius = 15;

            if (reportCount >= 10) {
              radius = 50;
            } else if (reportCount >= 5) {
              radius = 35;
            } else if (reportCount >= 3) {
              radius = 25;
            }

            circles.add(
              CircleMarker(
                point: location,
                radius: radius,
                useRadiusInMeter: false,
                borderStrokeWidth: 2,
                color:
                    Colors.red.withValues(
                  alpha: 0.35,
                ),
                borderColor: Colors.red,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(15),
                  child: const Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scam Report Map',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Red circles show the concentration '
                        'of scam reports.',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: FlutterMap(
                    options: const MapOptions(
                      initialCenter:
                          LatLng(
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

                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(15),
                  child: Card(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Heatmap Legend',
                            style: TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _legendItem(
                            '1–2 reports',
                          ),
                          _legendItem(
                            '3–4 reports',
                          ),
                          _legendItem(
                            '5–9 reports',
                          ),
                          _legendItem(
                            '10+ reports',
                          ),
                        ],
                      ),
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
              'Unable to load scam locations',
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
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(String text) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  Colors.red.withValues(
                alpha: 0.35,
              ),
              border: Border.all(
                color: Colors.red,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(text),
        ],
      ),
    );
  }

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