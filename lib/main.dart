import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/website_checker.dart';
import 'screens/phone_checker.dart';
import 'screens/report_scam.dart';
import 'screens/reports_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/login_screen.dart';
import 'screens/my_reports.dart';
import 'screens/statistics_screen.dart';
import 'screens/location_statistics_screen.dart';
import 'screens/scam_heatmap_screen.dart';
import 'screens/scam_alerts_screen.dart';
import 'screens/report_details.dart';
import 'services/api_service.dart';

void main() {
  runApp(const ScamShieldApp());
}

// ============================================================
// SCAMSHIELD APP
// ============================================================

class ScamShieldApp extends StatefulWidget {
  const ScamShieldApp({super.key});

  @override
  State<ScamShieldApp> createState() => _ScamShieldAppState();
}

class _ScamShieldAppState extends State<ScamShieldApp> {
  bool _isLoading = true;

  int? _userId;

  String _userRole = 'user';

  @override
  void initState() {
    super.initState();

    _checkLoginSession();
  }

  // ==========================================================
  // CHECK SAVED LOGIN SESSION
  // ==========================================================

  Future<void> _checkLoginSession() async {
    final prefs = await SharedPreferences.getInstance();

    // Restore authentication token first.
    await ApiService.restoreAuthToken();

    final int? savedUserId =
        prefs.getInt('user_id');

    final String savedRole =
        prefs.getString('user_role') ?? 'user';

    // If there is a saved user but no token,
    // force the user to login again.
    if (savedUserId != null &&
        (ApiService.authToken == null ||
            ApiService.authToken!.isEmpty)) {
      await prefs.remove('user_id');
      await prefs.remove('user_role');
      await prefs.remove('user_name');
      await prefs.remove('user_email');

      if (!mounted) return;

      setState(() {
        _userId = null;
        _userRole = 'user';
        _isLoading = false;
      });

      return;
    }

    if (!mounted) return;

    setState(() {
      _userId = savedUserId;
      _userRole = savedRole;
      _isLoading = false;
    });
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ScamShield',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: _isLoading
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : _userId != null
              ? HomePage(
                  userId: _userId!,
                  userRole: _userRole,
                )
              : const LoginScreen(),
    );
  }
}

// ============================================================
// HOME PAGE
// ============================================================

class HomePage extends StatefulWidget {
  final int userId;

  final String userRole;

  const HomePage({
    super.key,
    required this.userId,
    this.userRole = 'user',
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<dynamic>> _alertsFuture;

  int _unreadCount = 0;

  Timer? _alertTimer;

  @override
  void initState() {
    super.initState();

    _loadAlerts();

    _alertTimer = Timer.periodic(
      const Duration(seconds: 30),
      (timer) {
        _checkForNewAlerts();
      },
    );
  }

  // ==========================================================
  // LOAD ALERTS
  // ==========================================================

  void _loadAlerts() {
    _alertsFuture =
        ApiService.getLatestAlerts();

    _alertsFuture.then((alerts) {
      if (!mounted) return;

      _calculateUnreadAlerts(alerts);
    }).catchError((error) {
      // Error handled by FutureBuilder.
    });
  }

  // ==========================================================
  // CHECK FOR NEW ALERTS
  // ==========================================================

  Future<void> _checkForNewAlerts() async {
    try {
      final alerts =
          await ApiService.getLatestAlerts();

      if (!mounted) return;

      setState(() {
        _alertsFuture =
            Future.value(alerts);
      });

      await _calculateUnreadAlerts(
        alerts,
      );
    } catch (_) {
      // Ignore background polling errors.
    }
  }

  // ==========================================================
  // CALCULATE UNREAD ALERTS
  // ==========================================================

  Future<void> _calculateUnreadAlerts(
    List<dynamic> alerts,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final int lastSeenId =
        prefs.getInt('last_seen_alert_id') ?? 0;

    int unread = 0;

    for (final item in alerts) {
      final Map<String, dynamic> alert =
          Map<String, dynamic>.from(item);

      final int alertId =
          int.tryParse(
                alert['id']?.toString() ?? '0',
              ) ??
              0;

      if (alertId > lastSeenId) {
        unread++;
      }
    }

    if (!mounted) return;

    setState(() {
      _unreadCount = unread;
    });
  }

  // ==========================================================
  // OPEN SCAM ALERTS
  // ==========================================================

  Future<void> _openAlerts() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const ScamAlertsScreen(),
      ),
    );

    await _markAlertsAsSeen();

    if (!mounted) return;

    setState(() {
      _loadAlerts();
    });
  }

  // ==========================================================
  // MARK ALERTS AS SEEN
  // ==========================================================

  Future<void> _markAlertsAsSeen() async {
    try {
      final alerts = await _alertsFuture;

      if (alerts.isEmpty) {
        return;
      }

      int highestId = 0;

      for (final item in alerts) {
        final Map<String, dynamic> alert =
            Map<String, dynamic>.from(item);

        final int alertId =
            int.tryParse(
                  alert['id']?.toString() ?? '0',
                ) ??
                0;

        if (alertId > highestId) {
          highestId = alertId;
        }
      }

      if (highestId > 0) {
        final prefs =
            await SharedPreferences.getInstance();

        await prefs.setInt(
          'last_seen_alert_id',
          highestId,
        );
      }

      if (!mounted) return;

      setState(() {
        _unreadCount = 0;
      });
    } catch (_) {
      // Ignore notification state errors.
    }
  }

  // ==========================================================
  // LOGOUT
  // ==========================================================

  Future<void> _logout() async {
    final bool? shouldLogout =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    // Clear authentication token.
    await ApiService.logout();

    // Clear saved user session.
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove('user_id');
    await prefs.remove('user_role');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('last_seen_alert_id');

    if (!mounted) {
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // ==========================================================
  // VIEW ALL ALERTS
  // ==========================================================

  Future<void> _viewAllAlerts() async {
    await _openAlerts();
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    _alertTimer?.cancel();

    super.dispose();
  }

  // ==========================================================
  // BUILD HOME PAGE
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final bool isAdmin =
        widget.userRole.toLowerCase() == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ScamShield',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_active,
                ),
                tooltip: 'Scam Alerts',
                onPressed: _openAlerts,
              ),
              if (_unreadCount > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                    constraints:
                        const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      _unreadCount > 99
                          ? '99+'
                          : '$_unreadCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              isAdmin
                  ? 'Welcome, Admin!'
                  : 'Stay Safe. Detect Scams.',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              isAdmin
                  ? 'Manage scam reports and help keep ScamShield users safe.'
                  : 'Check suspicious websites, phone numbers, '
                    'and report scams to protect yourself and others.',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 30),

            _buildActionCard(
              icon: Icons.language,
              title: 'Check Website',
              description:
                  'Check whether a website looks suspicious.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const WebsiteChecker(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildActionCard(
              icon: Icons.phone,
              title: 'Check Phone Number',
              description:
                  'Check a suspicious phone number.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const PhoneChecker(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildActionCard(
              icon: Icons.report_problem,
              title: 'Report a Scam',
              description:
                  'Report a scam and help protect others.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportScam(
                      userId: widget.userId,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildActionCard(
              icon: Icons.list_alt,
              title: 'Scam Reports',
              description:
                  'View verified scam reports and risk information.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const ReportsScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildActionCard(
              icon: Icons.folder_shared,
              title: 'My Reports',
              description:
                  'View the scam reports you have submitted.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const MyReports(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildActionCard(
              icon: Icons.bar_chart,
              title: 'Scam Statistics',
              description:
                  'View scam reports, risk levels, and financial loss statistics.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const StatisticsScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildActionCard(
              icon: Icons.location_on,
              title: 'Scam Locations',
              description:
                  'View scam reports by city and state.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const LocationStatisticsScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildActionCard(
              icon: Icons.map,
              title: 'Scam Heatmap',
              description:
                  'Visualize scam reports across different cities.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const ScamHeatmapScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildActionCard(
              icon: Icons.notifications_active,
              title: 'Scam Alerts',
              description:
                  'View verified scam alerts reported by the community.',
              onTap: _openAlerts,
            ),

            if (isAdmin) ...[
              const SizedBox(height: 15),

              _buildActionCard(
                icon: Icons.admin_panel_settings,
                title: 'Admin Dashboard',
                description:
                    'Review, verify, or reject pending scam reports.',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const AdminDashboard(),
                    ),
                  );
                },
              ),
            ],

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Scam Alerts',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _viewAllAlerts,
                  child: const Text('View All'),
                ),
              ],
            ),

            const SizedBox(height: 10),

            FutureBuilder<List<dynamic>>(
              future: _alertsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: Center(
                        child:
                            CircularProgressIndicator(),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Unable to load recent alerts.',
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _loadAlerts();
                              });
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final alerts =
                    snapshot.data ?? [];

                if (alerts.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No scam alerts available.',
                        ),
                      ),
                    ),
                  );
                }

                final int displayCount =
                    alerts.length > 3
                        ? 3
                        : alerts.length;

                return Column(
                  children: [
                    for (
                      int i = 0;
                      i < displayCount;
                      i++
                    )
                      _buildRecentAlertCard(
                        Map<String, dynamic>.from(
                          alerts[i],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // RECENT ALERT CARD
  // ==========================================================

  Widget _buildRecentAlertCard(
    Map<String, dynamic> alert,
  ) {
    final String title =
        alert['title']?.toString() ??
            'Unknown Scam';

    final String category =
        alert['category_name']?.toString() ??
            'General';

    final String city =
        alert['city']?.toString() ?? '';

    final String state =
        alert['state']?.toString() ?? '';

    final int reportId =
        int.tryParse(
              alert['id']?.toString() ?? '0',
            ) ??
            0;

    final int riskScore =
        int.tryParse(
              alert['risk_score']?.toString() ?? '0',
            ) ??
            0;

    final bool highRisk = riskScore >= 50;

    String location = '';

    if (city.isNotEmpty && state.isNotEmpty) {
      location = '$city, $state';
    } else if (city.isNotEmpty) {
      location = city;
    } else if (state.isNotEmpty) {
      location = state;
    }

    return Card(
      margin:
          const EdgeInsets.only(bottom: 12),
      elevation: 3,
      child: ListTile(
        contentPadding:
            const EdgeInsets.all(14),
        leading: Icon(
          highRisk
              ? Icons.warning_rounded
              : Icons.notifications_active,
          size: 38,
        ),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        subtitle: Padding(
          padding:
              const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                category,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              if (location.isNotEmpty)
                Text(
                  location,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                ),
              const SizedBox(height: 4),
              Text(
                'Risk Score: $riskScore',
              ),
            ],
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: reportId == 0
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ReportDetailsScreen(
                      reportId: reportId,
                    ),
                  ),
                );
              },
      ),
    );
  }

  // ==========================================================
  // ACTION CARD
  // ==========================================================

  static Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(12),
        child: Padding(
          padding:
              const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(
                icon,
                size: 40,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}