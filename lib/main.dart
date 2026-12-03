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

  Future<void> _checkLoginSession() async {
    final prefs = await SharedPreferences.getInstance();

    await ApiService.restoreAuthToken();

    final int? savedUserId = prefs.getInt('user_id');

    final String savedRole =
        prefs.getString('user_role') ?? 'user';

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

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2563EB);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ScamShield',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor:
            const Color(0xFFF6F8FC),
        fontFamily: 'Roboto',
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
  // ALERTS
  // ==========================================================

  void _loadAlerts() {
    _alertsFuture = ApiService.getLatestAlerts();

    _alertsFuture.then((alerts) {
      if (!mounted) return;

      _calculateUnreadAlerts(alerts);
    }).catchError((error) {});
  }

  Future<void> _checkForNewAlerts() async {
    try {
      final alerts =
          await ApiService.getLatestAlerts();

      if (!mounted) return;

      setState(() {
        _alertsFuture = Future.value(alerts);
      });

      await _calculateUnreadAlerts(alerts);
    } catch (_) {}
  }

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
    } catch (_) {}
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
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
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

    await ApiService.logout();

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove('user_id');
    await prefs.remove('user_role');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('last_seen_alert_id');

    if (!mounted) return;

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
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final bool isAdmin =
        widget.userRole.toLowerCase() == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 76,
        titleSpacing: 18,
        title: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F3CC9),
                    Color(0xFF4F8DF7),
                  ],
                ),
                borderRadius:
                    BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB)
                        .withValues(alpha: 0.20),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Text(
                  'ScamShield',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF172033),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Your digital safety companion',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding:
                const EdgeInsets.only(right: 4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE1E8F5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF172033)
                            .withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    tooltip: 'Scam Alerts',
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF334155),
                      size: 24,
                    ),
                    onPressed: _openAlerts,
                  ),
                ),
                if (_unreadCount > 0)
                  Positioned(
                    right: -2,
                    top: -3,
                    child: Container(
                      constraints:
                          const BoxConstraints(
                        minWidth: 19,
                        minHeight: 19,
                      ),
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color:
                            const Color(0xFFDC2626),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                              const Color(0xFFF6F8FC),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        _unreadCount > 9
                            ? '9+'
                            : '$_unreadCount',
                        textAlign:
                            TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight:
                              FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Padding(
            padding:
                const EdgeInsets.only(right: 14),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFE1E8F5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF172033)
                        .withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                tooltip: 'Logout',
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFF475569),
                  size: 22,
                ),
                onPressed: _logout,
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            18,
            20,
            18,
            30,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildHeroSection(isAdmin),

              const SizedBox(height: 26),

              _buildSectionTitle(
                'Quick Protection',
                'Check suspicious activity quickly',
              ),

              const SizedBox(height: 14),

              LayoutBuilder(
                builder: (context, constraints) {
                  final bool wide =
                      constraints.maxWidth >= 650;

                  if (wide) {
                    return Row(
                      children: [
                        Expanded(
                          child:
                              _buildPrimaryAction(
                            icon:
                                Icons.language_rounded,
                            title:
                                'Check Website',
                            description:
                                'Analyze a suspicious website',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          const WebsiteChecker(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child:
                              _buildPrimaryAction(
                            icon:
                                Icons.phone_rounded,
                            title: 'Check Phone',
                            description:
                                'Check a suspicious number',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          const PhoneChecker(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child:
                              _buildPrimaryAction(
                            icon: Icons
                                .report_problem_rounded,
                            title: 'Report Scam',
                            description:
                                'Report suspicious activity',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          ReportScam(
                                    userId:
                                        widget.userId,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      _buildPrimaryAction(
                        icon:
                            Icons.language_rounded,
                        title: 'Check Website',
                        description:
                            'Analyze a suspicious website',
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
                      const SizedBox(height: 12),
                      _buildPrimaryAction(
                        icon:
                            Icons.phone_rounded,
                        title: 'Check Phone',
                        description:
                            'Check a suspicious number',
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
                      const SizedBox(height: 12),
                      _buildPrimaryAction(
                        icon: Icons
                            .report_problem_rounded,
                        title: 'Report Scam',
                        description:
                            'Report suspicious activity',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ReportScam(
                                userId:
                                    widget.userId,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 30),

              _buildSectionTitle(
                'Explore ScamShield',
                'Tools and information',
              ),

              const SizedBox(height: 14),

              LayoutBuilder(
                builder: (context, constraints) {
                  final bool wide =
                      constraints.maxWidth >= 650;

                  final double width = wide
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: width,
                        child: _buildToolCard(
                          icon:
                              Icons.list_alt_rounded,
                          title: 'Scam Reports',
                          description:
                              'Browse scam reports and risk information.',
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
                      ),

                      // ==================================================
                      // MY REPORTS - FIXED
                      // ==================================================

                      SizedBox(
                        width: width,
                        child: _buildToolCard(
                          icon: Icons
                              .folder_shared_rounded,
                          title: 'My Reports',
                          description:
                              'View reports submitted by you.',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    MyReports(
                                  userId:
                                      widget.userId,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(
                        width: width,
                        child: _buildToolCard(
                          icon:
                              Icons.bar_chart_rounded,
                          title: 'Scam Statistics',
                          description:
                              'View scam trends and financial loss.',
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
                      ),

                      SizedBox(
                        width: width,
                        child: _buildToolCard(
                          icon: Icons
                              .location_on_rounded,
                          title: 'Scam Locations',
                          description:
                              'Explore scams by city and state.',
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
                      ),

                      SizedBox(
                        width: width,
                        child: _buildToolCard(
                          icon: Icons.map_rounded,
                          title: 'Scam Heatmap',
                          description:
                              'Visualize scam activity geographically.',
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
                      ),

                      SizedBox(
                        width: width,
                        child: _buildToolCard(
                          icon: Icons
                              .notifications_active_rounded,
                          title: 'Scam Alerts',
                          description:
                              'See verified community alerts.',
                          onTap: _openAlerts,
                        ),
                      ),

                      if (isAdmin)
                        SizedBox(
                          width: width,
                          child: _buildToolCard(
                            icon: Icons
                                .admin_panel_settings_rounded,
                            title:
                                'Admin Dashboard',
                            description:
                                'Manage and verify scam reports.',
                            isAdmin: true,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          const AdminDashboard(),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 30),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _buildSectionTitle(
                      'Recent Scam Alerts',
                      'Latest verified reports',
                    ),
                  ),
                  TextButton(
                    onPressed: _viewAllAlerts,
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              FutureBuilder<List<dynamic>>(
                future: _alertsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return _buildLoadingCard();
                  }

                  if (snapshot.hasError) {
                    return _buildErrorCard();
                  }

                  final alerts =
                      snapshot.data ?? [];

                  if (alerts.isEmpty) {
                    return _buildEmptyAlertsCard();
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

              const SizedBox(height: 10),

              _buildProtectionFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // HERO SECTION
  // ==========================================================

  Widget _buildHeroSection(bool isAdmin) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F3CC9),
            Color(0xFF2563EB),
            Color(0xFF4F8DF7),
          ],
        ),
        borderRadius:
            BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(
              alpha: 0.20,
            ),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: 0.16,
                  ),
                  borderRadius:
                      BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(
                      alpha: 0.20,
                    ),
                  ),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: 0.14,
                  ),
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isAdmin
                          ? 'ADMIN'
                          : 'PROTECTED',
                      style:
                          const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight:
                            FontWeight.bold,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            isAdmin
                ? 'Welcome, Admin'
                : 'Stay Safe. Stay Protected.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            isAdmin
                ? 'Manage reports, monitor scam activity and help protect the community.'
                : 'Detect suspicious websites, phone numbers and scam activity before it becomes a threat.',
            style: TextStyle(
              color: Colors.white.withValues(
                alpha: 0.88,
              ),
              fontSize: 14,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.12,
              ),
              borderRadius:
                  BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(
                  alpha: 0.15,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration:
                      const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color:
                        Color(0xFF2563EB),
                    size: 21,
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ScamShield Protection',
                        style: TextStyle(
                          color:
                              Colors.white,
                          fontSize: 13,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Your security tools are ready',
                        style: TextStyle(
                          color:
                              Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white70,
                  size: 14,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SECTION TITLE
  // ==========================================================

  Widget _buildSectionTitle(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment:
              CrossAxisAlignment.center,
          children: [
            Container(
              width: 4,
              height: 22,
              decoration: BoxDecoration(
                color:
                    const Color(0xFF2563EB),
                borderRadius:
                    BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color:
                      Color(0xFF172033),
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Padding(
          padding:
              const EdgeInsets.only(left: 14),
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color:
                  Color(0xFF718096),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // QUICK PROTECTION CARD
  // ==========================================================

  Widget _buildPrimaryAction({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Color(0xFFF8FAFF),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFDCE6F7),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF172033).withValues(
              alpha: 0.055,
            ),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE8F0FF),
                  Color(0xFFDCE9FF),
                ],
              ),
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: Icon(
              icon,
              color:
                  const Color(0xFF2563EB),
              size: 29,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        Color(0xFF172033),
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w500,
                    height: 1.45,
                    color:
                        Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: onTap,
            child: const Padding(
              padding:
                  EdgeInsets.all(4),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 22,
                color:
                    Color(0xFF2563EB),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // EXPLORE TOOL CARD
  // ==========================================================

  Widget _buildToolCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
    bool isAdmin = false,
  }) {
    final Color iconColor = isAdmin
        ? const Color(0xFFEA580C)
        : const Color(0xFF2563EB);

    final Color iconBackground = isAdmin
        ? const Color(0xFFFFF1E8)
        : const Color(0xFFEFF4FF);

    return Material(
      color: Colors.transparent,
      borderRadius:
          BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(22),
        splashColor:
            iconColor.withValues(alpha: 0.06),
        highlightColor:
            iconColor.withValues(alpha: 0.025),
        child: Container(
          margin:
              const EdgeInsets.only(bottom: 12),
          padding:
              const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isAdmin
                  ? const [
                      Colors.white,
                      Color(0xFFFFFBF8),
                    ]
                  : const [
                      Colors.white,
                      Color(0xFFF8FAFF),
                    ],
            ),
            borderRadius:
                BorderRadius.circular(22),
            border: Border.all(
              color: isAdmin
                  ? const Color(0xFFF3DED0)
                  : const Color(0xFFE0E8F5),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF172033)
                    .withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      iconBackground,
                      isAdmin
                          ? const Color(0xFFFFE6D2)
                          : const Color(0xFFE3EDFF),
                    ],
                  ),
                  borderRadius:
                      BorderRadius.circular(17),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 25,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style:
                                const TextStyle(
                              fontSize: 15.5,
                              fontWeight:
                                  FontWeight.w900,
                              color:
                                  Color(0xFF172033),
                              letterSpacing:
                                  -0.15,
                            ),
                          ),
                        ),
                        if (isAdmin)
                          Container(
                            margin:
                                const EdgeInsets
                                    .only(left: 7),
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  const Color(0xFFFFF1E8),
                              borderRadius:
                                  BorderRadius
                                      .circular(8),
                            ),
                            child:
                                const Text(
                              'ADMIN',
                              style:
                                  TextStyle(
                                fontSize: 8,
                                fontWeight:
                                    FontWeight.w900,
                                color:
                                    Color(0xFFEA580C),
                                letterSpacing:
                                    0.4,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style:
                          const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        fontWeight:
                            FontWeight.w500,
                        color:
                            Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 34,
                height: 34,
                decoration:
                    BoxDecoration(
                  color: isAdmin
                      ? const Color(0xFFFFF1E8)
                      : const Color(0xFFEFF4FF),
                  borderRadius:
                      BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: iconColor,
                ),
              ),
            ],
          ),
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

    final bool highRisk =
        riskScore >= 50;

    String location = '';

    if (city.isNotEmpty &&
        state.isNotEmpty) {
      location = '$city, $state';
    } else if (city.isNotEmpty) {
      location = city;
    } else if (state.isNotEmpty) {
      location = state;
    }

    final Color riskColor = highRisk
        ? const Color(0xFFDC2626)
        : const Color(0xFFD97706);

    final Color riskBackground = highRisk
        ? const Color(0xFFFFEEEE)
        : const Color(0xFFFFF5E5);

    return Container(
      margin:
          const EdgeInsets.only(bottom: 14),
      padding:
          const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Color(0xFFF8FAFF),
          ],
        ),
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color: highRisk
              ? const Color(0xFFF2D8D8)
              : const Color(0xFFE0E8F5),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF172033)
                .withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: highRisk
                    ? const [
                        Color(0xFFFFF0F0),
                        Color(0xFFFFDCDC),
                      ]
                    : const [
                        Color(0xFFFFF8EA),
                        Color(0xFFFFEED2),
                      ],
              ),
              borderRadius:
                  BorderRadius.circular(17),
              border: Border.all(
                color: highRisk
                    ? const Color(0xFFF8D2D2)
                    : const Color(0xFFF4E0BC),
              ),
            ),
            child: Icon(
              highRisk
                  ? Icons.warning_amber_rounded
                  : Icons.notifications_active_rounded,
              color: riskColor,
              size: 28,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight:
                              FontWeight.w900,
                          color:
                              Color(0xFF172033),
                          height: 1.3,
                          letterSpacing: -0.15,
                        ),
                      ),
                    ),

                    if (highRisk) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration:
                            BoxDecoration(
                          color:
                              const Color(0xFFFFEEEE),
                          borderRadius:
                              BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                const Color(0xFFF6D2D2),
                          ),
                        ),
                        child: const Text(
                          'HIGH',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                Color(0xFFDC2626),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _buildSmallChip(
                      category,
                      Icons.category_outlined,
                    ),
                    if (location.isNotEmpty)
                      _buildSmallChip(
                        location,
                        Icons.location_on_outlined,
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration:
                          BoxDecoration(
                        color: riskBackground,
                        borderRadius:
                            BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              riskColor.withValues(
                            alpha: 0.12,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize:
                            MainAxisSize.min,
                        children: [
                          Icon(
                            highRisk
                                ? Icons
                                    .priority_high_rounded
                                : Icons
                                    .shield_outlined,
                            size: 14,
                            color: riskColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Risk Score: $riskScore',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  FontWeight.w800,
                              color: riskColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    if (highRisk)
                      const Row(
                        mainAxisSize:
                            MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.dangerous_outlined,
                            size: 14,
                            color:
                                Color(0xFFDC2626),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'High Risk',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  FontWeight.w800,
                              color:
                                  Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      )
                    else
                      const Row(
                        mainAxisSize:
                            MainAxisSize.min,
                        children: [
                          Icon(
                            Icons
                                .verified_user_outlined,
                            size: 14,
                            color:
                                Color(0xFF64748B),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Review Alert',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  FontWeight.w700,
                              color:
                                  Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          if (reportId != 0)
            Padding(
              padding:
                  const EdgeInsets.only(top: 7),
              child: Material(
                color:
                    const Color(0xFFEFF4FF),
                borderRadius:
                    BorderRadius.circular(12),
                child: InkWell(
                  borderRadius:
                      BorderRadius.circular(12),
                  onTap: () {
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
                  child: const SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color:
                          Color(0xFF2563EB),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================================
  // SMALL CHIP
  // ==========================================================

  Widget _buildSmallChip(
    String text,
    IconData icon,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration:
          BoxDecoration(
        color:
            const Color(0xFFF4F6FA),
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color:
                const Color(0xFF64748B),
          ),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 150,
            ),
            child: Text(
              text,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style:
                  const TextStyle(
                fontSize: 11,
                color:
                    Color(0xFF64748B),
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // STAY PROTECTED FOOTER
  // ==========================================================

  Widget _buildProtectionFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F3CC9),
            Color(0xFF2563EB),
            Color(0xFF4F8DF7),
          ],
        ),
        borderRadius:
            BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB)
                .withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white
                  .withValues(alpha: 0.16),
              borderRadius:
                  BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white
                    .withValues(alpha: 0.20),
              ),
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: Colors.white,
              size: 27,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stay Protected',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Think before you click, share, or pay.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w500,
                    height: 1.4,
                    color: Colors.white
                        .withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          const Icon(
            Icons.shield_rounded,
            color: Colors.white,
            size: 25,
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // LOADING CARD
  // ==========================================================

  Widget _buildLoadingCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: const Padding(
        padding:
            EdgeInsets.all(28),
        child: Center(
          child:
              CircularProgressIndicator(),
        ),
      ),
    );
  }

  // ==========================================================
  // ERROR CARD
  // ==========================================================

  Widget _buildErrorCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 42,
              color: Colors.redAccent,
            ),

            const SizedBox(height: 8),

            const Text(
              'Unable to load recent alerts.',
              style:
                  TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            TextButton(
              onPressed: () {
                setState(() {
                  _loadAlerts();
                });
              },
              child:
                  const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // EMPTY ALERTS CARD
  // ==========================================================

  Widget _buildEmptyAlertsCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: const Padding(
        padding:
            EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons
                    .notifications_none_rounded,
                size: 42,
                color:
                    Color(0xFF94A3B8),
              ),

              SizedBox(height: 8),

              Text(
                'No scam alerts available.',
                style:
                    TextStyle(
                  color:
                      Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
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
}