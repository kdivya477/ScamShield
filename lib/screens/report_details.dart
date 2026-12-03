import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../services/api_service.dart';

class ReportDetailsScreen extends StatefulWidget {
  final int reportId;

  const ReportDetailsScreen({
    super.key,
    required this.reportId,
  });

  @override
  State<ReportDetailsScreen> createState() =>
      _ReportDetailsScreenState();
}

class _ReportDetailsScreenState
    extends State<ReportDetailsScreen> {
  late Future<Map<String, dynamic>> reportFuture;

  @override
  void initState() {
    super.initState();

    reportFuture =
        ApiService.getReportDetails(widget.reportId);
  }

  // ============================================================
  // RISK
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

  Color _getRiskColor(String level) {
    switch (level) {
      case 'Critical':
        return const Color(0xFFB91C1C);

      case 'High':
        return const Color(0xFFDC2626);

      case 'Moderate':
        return const Color(0xFFD97706);

      default:
        return const Color(0xFF16A34A);
    }
  }

  Color _getRiskBackground(String level) {
    switch (level) {
      case 'Critical':
        return const Color(0xFFFFE4E4);

      case 'High':
        return const Color(0xFFFFEEEE);

      case 'Moderate':
        return const Color(0xFFFFF5E5);

      default:
        return const Color(0xFFEAF8EF);
    }
  }

  IconData _getRiskIcon(String level) {
    switch (level) {
      case 'Critical':
        return Icons.dangerous_rounded;

      case 'High':
        return Icons.warning_amber_rounded;

      case 'Moderate':
        return Icons.error_outline_rounded;

      default:
        return Icons.verified_user_rounded;
    }
  }

  // ============================================================
  // SHARE REPORT
  // ============================================================

  Future<void> _shareReport(
    Map<String, dynamic> report,
  ) async {
    final String title =
        report['title']?.toString() ??
            'Unknown Scam';

    final String description =
        report['description']?.toString() ??
            '';

    final String category =
        report['category']?.toString() ??
            report['category_name']?.toString() ??
            'Unknown Category';

    final String phone =
        report['phone_number']?.toString() ??
            '';

    final String website =
        report['website']?.toString() ??
            '';

    final String email =
        report['email']?.toString() ??
            '';

    final String upi =
        report['upi_id']?.toString() ??
            '';

    final String city =
        report['city']?.toString() ??
            '';

    final String state =
        report['state']?.toString() ??
            '';

    final String loss =
        report['loss_amount']?.toString() ??
            '0';

    final int riskScore =
        int.tryParse(
              report['risk_score']?.toString() ??
                  '0',
            ) ??
            0;

    final String status =
        report['status']?.toString() ??
            'unknown';

    final String riskLevel =
        _getRiskLevel(riskScore);

    String location = '';

    if (city.isNotEmpty &&
        state.isNotEmpty) {
      location = '$city, $state';
    } else if (city.isNotEmpty) {
      location = city;
    } else if (state.isNotEmpty) {
      location = state;
    }

    final StringBuffer message =
        StringBuffer();

    message.writeln(
      '🚨 ScamShield Scam Alert',
    );

    message.writeln();

    message.writeln(
      'Title: $title',
    );

    message.writeln(
      'Category: $category',
    );

    message.writeln(
      'Risk: $riskLevel ($riskScore/100)',
    );

    message.writeln(
      'Status: ${status.toUpperCase()}',
    );

    if (description.isNotEmpty) {
      message.writeln();
      message.writeln(
        'Description:',
      );
      message.writeln(description);
    }

    if (phone.isNotEmpty) {
      message.writeln();
      message.writeln(
        'Phone: $phone',
      );
    }

    if (website.isNotEmpty) {
      message.writeln(
        'Website: $website',
      );
    }

    if (email.isNotEmpty) {
      message.writeln(
        'Email: $email',
      );
    }

    if (upi.isNotEmpty) {
      message.writeln(
        'UPI ID: $upi',
      );
    }

    if (location.isNotEmpty) {
      message.writeln(
        'Location: $location',
      );
    }

    if (loss != '0' &&
        loss.isNotEmpty) {
      message.writeln(
        'Financial Loss: ₹$loss',
      );
    }

    message.writeln();

    message.writeln(
      'Shared from ScamShield',
    );

    await SharePlus.instance.share(
      ShareParams(
        text: message.toString(),
        subject:
            'ScamShield Alert: $title',
      ),
    );
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> refreshReport() async {
    setState(() {
      reportFuture =
          ApiService.getReportDetails(
        widget.reportId,
      );
    });

    await reportFuture;
  }

  // ============================================================
  // DETAIL ITEM
  // ============================================================

  Widget _buildDetailItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    if (value.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin:
          const EdgeInsets.only(bottom: 12),
      padding:
          const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FD),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5EBF5),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius:
                  BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF2563EB),
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        Color(0xFF718096),
                    letterSpacing: 0.2,
                  ),
                ),

                const SizedBox(height: 5),

                SelectableText(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        Color(0xFF172033),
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
  // SECTION CARD
  // ============================================================

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE0E8F5),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF172033)
                .withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color:
                      const Color(0xFF2563EB),
                  size: 20,
                ),
              ),

              const SizedBox(width: 11),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(0xFF172033),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          child,
        ],
      ),
    );
  }

  // ============================================================
  // STATUS BADGE
  // ============================================================


  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF1F5FB),

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor:
            const Color(0xFFF6F8FC),
        surfaceTintColor:
            Colors.transparent,
        elevation: 0,

        toolbarHeight: 72,

        titleSpacing: 18,

        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient:
                    const LinearGradient(
                  begin:
                      Alignment.topLeft,
                  end:
                      Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F3CC9),
                    Color(0xFF4F8DF7),
                  ],
                ),
                borderRadius:
                    BorderRadius.circular(13),
                boxShadow: [
                  BoxShadow(
                    color:
                        const Color(0xFF2563EB)
                            .withValues(
                      alpha: 0.18,
                    ),
                    blurRadius: 10,
                    offset:
                        const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.description_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),

            const SizedBox(width: 11),

            const Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Report Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        Color(0xFF172033),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'ScamShield Report',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight:
                        FontWeight.w500,
                    color:
                        Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ],
        ),

        actions: [
          Container(
            width: 42,
            height: 42,
            margin:
                const EdgeInsets.only(
              right: 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(13),
              border: Border.all(
                color:
                    const Color(0xFFE1E8F5),
              ),
            ),
            child: IconButton(
              tooltip: 'Refresh',
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.refresh_rounded,
                color:
                    Color(0xFF475569),
                size: 21,
              ),
              onPressed: refreshReport,
            ),
          ),
        ],
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: FutureBuilder<
          Map<String, dynamic>>(
        future: reportFuture,
        builder:
            (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(
                color:
                    Color(0xFF2563EB),
              ),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorState(
              snapshot.error.toString(),
            );
          }

          final report =
              snapshot.data ?? {};

          if (report.isEmpty) {
            return _buildEmptyState();
          }

          final String title =
              report['title']?.toString() ??
                  'Unknown Title';

          final String description =
              report['description']
                      ?.toString() ??
                  '';

          final String category =
              report['category']
                      ?.toString() ??
                  report['category_name']
                      ?.toString() ??
                  'Unknown Category';

          final String phone =
              report['phone_number']
                      ?.toString() ??
                  '';

          final String website =
              report['website']
                      ?.toString() ??
                  '';

          final String email =
              report['email']?.toString() ??
                  '';

          final String upi =
              report['upi_id']?.toString() ??
                  '';

          final String city =
              report['city']?.toString() ??
                  '';

          final String state =
              report['state']?.toString() ??
                  '';

          final String loss =
              report['loss_amount']
                      ?.toString() ??
                  '0';

          final int riskScore =
              int.tryParse(
                    report['risk_score']
                            ?.toString() ??
                        '0',
                  ) ??
                  0;

          final String status =
              report['status']?.toString() ??
                  'unknown';

          final String createdAt =
              report['created_at']
                      ?.toString() ??
                  '';

          final String riskLevel =
              _getRiskLevel(riskScore);

          final Color riskColor =
              _getRiskColor(riskLevel);

          final Color riskBackground =
              _getRiskBackground(
            riskLevel,
          );

          final IconData riskIcon =
              _getRiskIcon(riskLevel);

          String location = '';

          if (city.isNotEmpty &&
              state.isNotEmpty) {
            location = '$city, $state';
          } else if (city.isNotEmpty) {
            location = city;
          } else if (state.isNotEmpty) {
            location = state;
          }

          return RefreshIndicator(
            color:
                const Color(0xFF2563EB),
            onRefresh: refreshReport,
            child: ListView(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.fromLTRB(
                18,
                18,
                18,
                30,
              ),
              children: [
                // ==================================================
                // REPORT HEADER
                // ==================================================

                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(22),
                  decoration:
                      BoxDecoration(
                    gradient:
                        const LinearGradient(
                      begin:
                          Alignment.topLeft,
                      end:
                          Alignment.bottomRight,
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
                        color:
                            const Color(0xFF2563EB)
                                .withValues(
                          alpha: 0.20,
                        ),
                        blurRadius: 24,
                        offset:
                            const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration:
                                BoxDecoration(
                              color: Colors.white
                                  .withValues(
                                alpha: 0.15,
                              ),
                              borderRadius:
                                  BorderRadius.circular(
                                17,
                              ),
                              border:
                                  Border.all(
                                color: Colors.white
                                    .withValues(
                                  alpha: 0.18,
                                ),
                              ),
                            ),
                            child:
                                const Icon(
                              Icons
                                  .report_problem_rounded,
                              color:
                                  Colors.white,
                              size: 28,
                            ),
                          ),

                          const Spacer(),

                          _buildStatusBadgeOnBlue(
                            status,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      Text(
                        title,
                        style:
                            const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight:
                              FontWeight.w900,
                          height: 1.2,
                          letterSpacing:
                              -0.4,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildBlueChip(
                            category,
                            Icons
                                .category_outlined,
                          ),
                          if (location
                              .isNotEmpty)
                            _buildBlueChip(
                              location,
                              Icons
                                  .location_on_outlined,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // ==================================================
                // DESCRIPTION
                // ==================================================

                _buildSectionCard(
                  title: 'Description',
                  icon:
                      Icons.subject_rounded,
                  child: Text(
                    description.isEmpty
                        ? 'No description provided.'
                        : description,
                    style:
                        const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      fontWeight:
                          FontWeight.w500,
                      color:
                          Color(0xFF475569),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ==================================================
                // RISK ASSESSMENT
                // ==================================================

                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(20),
                  decoration:
                      BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(22),
                    border:
                        Border.all(
                      color: riskColor
                          .withValues(
                        alpha: 0.15,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(
                          0xFF172033,
                        ).withValues(
                          alpha: 0.045,
                        ),
                        blurRadius: 18,
                        offset:
                            const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration:
                                BoxDecoration(
                              color:
                                  riskBackground,
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                13,
                              ),
                            ),
                            child: Icon(
                              riskIcon,
                              color:
                                  riskColor,
                              size: 22,
                            ),
                          ),

                          const SizedBox(
                            width: 11,
                          ),

                          const Expanded(
                            child: Text(
                              'Risk Assessment',
                              style:
                                  TextStyle(
                                fontSize: 17,
                                fontWeight:
                                    FontWeight.w900,
                                color:
                                    Color(0xFF172033),
                              ),
                            ),
                          ),

                          Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  riskBackground,
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                10,
                              ),
                            ),
                            child: Text(
                              riskLevel
                                  .toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight:
                                    FontWeight.w900,
                                color:
                                    riskColor,
                                letterSpacing:
                                    0.5,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$riskScore',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight:
                                  FontWeight.w900,
                              color:
                                  riskColor,
                              height: 1,
                            ),
                          ),

                          const SizedBox(
                            width: 6,
                          ),

                          const Padding(
                            padding:
                                EdgeInsets.only(
                              bottom: 3,
                            ),
                            child: Text(
                              '/ 100',
                              style:
                                  TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    FontWeight.w700,
                                color:
                                    Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),
                        child:
                            LinearProgressIndicator(
                          value:
                              (riskScore / 100)
                                  .clamp(
                            0.0,
                            1.0,
                          ),
                          minHeight: 10,
                          backgroundColor:
                              const Color(
                            0xFFE9EEF6,
                          ),
                          valueColor:
                              AlwaysStoppedAnimation<
                                  Color>(
                            riskColor,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        _riskMessage(
                          riskLevel,
                        ),
                        style:
                            const TextStyle(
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

                const SizedBox(height: 18),

                // ==================================================
                // REPORT INFORMATION
                // ==================================================

                _buildSectionCard(
                  title: 'Report Information',
                  icon:
                      Icons.info_outline_rounded,
                  child: Column(
                    children: [
                      _buildDetailItem(
                        label:
                            'PHONE NUMBER',
                        value: phone,
                        icon:
                            Icons.phone_rounded,
                      ),

                      _buildDetailItem(
                        label: 'WEBSITE',
                        value: website,
                        icon:
                            Icons.language_rounded,
                      ),

                      _buildDetailItem(
                        label: 'EMAIL',
                        value: email,
                        icon:
                            Icons.email_rounded,
                      ),

                      _buildDetailItem(
                        label: 'UPI ID',
                        value: upi,
                        icon: Icons
                            .account_balance_rounded,
                      ),

                      _buildDetailItem(
                        label: 'LOCATION',
                        value: location,
                        icon: Icons
                            .location_on_rounded,
                      ),

                      _buildDetailItem(
                        label:
                            'FINANCIAL LOSS',
                        value: '₹$loss',
                        icon: Icons
                            .currency_rupee_rounded,
                      ),

                      _buildDetailItem(
                        label: 'CREATED AT',
                        value: createdAt,
                        icon: Icons
                            .calendar_today_rounded,
                      ),

                      _buildDetailItem(
                        label:
                            'VERIFICATION STATUS',
                        value:
                            status.toUpperCase(),
                        icon: Icons
                            .verified_rounded,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // ==================================================
                // SHARE
                // ==================================================

                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(18),
                  decoration:
                      BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(22),
                    border:
                        Border.all(
                      color:
                          const Color(0xFFE0E8F5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            const Color(0xFF172033)
                                .withValues(
                          alpha: 0.04,
                        ),
                        blurRadius: 16,
                        offset:
                            const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration:
                            BoxDecoration(
                          color:
                              const Color(
                            0xFFEAF1FF,
                          ),
                          borderRadius:
                              BorderRadius.circular(
                            14,
                          ),
                        ),
                        child: const Icon(
                          Icons.share_rounded,
                          color:
                              Color(0xFF2563EB),
                          size: 23,
                        ),
                      ),

                      const SizedBox(width: 12),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Share this report',
                              style:
                                  TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    FontWeight.w900,
                                color:
                                    Color(0xFF172033),
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Help others stay aware of this scam.',
                              style:
                                  TextStyle(
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.w500,
                                color:
                                    Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      Material(
                        color:
                            const Color(
                          0xFF2563EB,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          13,
                        ),
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(
                            13,
                          ),
                          onTap: () {
                            _shareReport(
                              report,
                            );
                          },
                          child: const Padding(
                            padding:
                                EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 11,
                            ),
                            child: Row(
                              mainAxisSize:
                                  MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons
                                      .share_rounded,
                                  color:
                                      Colors.white,
                                  size: 17,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Share',
                                  style:
                                      TextStyle(
                                    color:
                                        Colors.white,
                                    fontSize: 11,
                                    fontWeight:
                                        FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ==================================================
                // FOOTER
                // ==================================================

                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(18),
                  decoration:
                      BoxDecoration(
                    gradient:
                        const LinearGradient(
                      begin:
                          Alignment.topLeft,
                      end:
                          Alignment.bottomRight,
                      colors: [
                        Color(0xFF0F3CC9),
                        Color(0xFF2563EB),
                        Color(0xFF4F8DF7),
                      ],
                    ),
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons
                            .verified_user_rounded,
                        color: Colors.white,
                        size: 24,
                      ),

                      const SizedBox(width: 11),

                      Expanded(
                        child: Text(
                          'Stay alert. Verify before you click, share, or pay.',
                          style: TextStyle(
                            color: Colors.white
                                .withValues(
                              alpha: 0.9,
                            ),
                            fontSize: 11.5,
                            fontWeight:
                                FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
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
  // BLUE STATUS BADGE
  // ============================================================

  Widget _buildStatusBadgeOnBlue(
    String status,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color:
            Colors.white.withValues(
          alpha: 0.14,
        ),
        borderRadius:
            BorderRadius.circular(10),
        border: Border.all(
          color:
              Colors.white.withValues(
            alpha: 0.18,
          ),
        ),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // ============================================================
  // BLUE CHIP
  // ============================================================

  Widget _buildBlueChip(
    String text,
    IconData icon,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color:
            Colors.white.withValues(
          alpha: 0.13,
        ),
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color:
              Colors.white.withValues(
            alpha: 0.14,
          ),
        ),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: Colors.white,
          ),

          const SizedBox(width: 5),

          ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 180,
            ),
            child: Text(
              text,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style:
                  const TextStyle(
                fontSize: 10.5,
                color: Colors.white,
                fontWeight:
                    FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RISK MESSAGE
  // ============================================================

  String _riskMessage(
    String level,
  ) {
    switch (level) {
      case 'Critical':
        return 'Critical risk detected. Exercise extreme caution.';

      case 'High':
        return 'High risk detected. Avoid interacting unless verified.';

      case 'Moderate':
        return 'Moderate risk detected. Verify the information carefully.';

      default:
        return 'Low risk detected based on the current assessment.';
    }
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState(
    String error,
  ) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding:
              const EdgeInsets.all(24),
          decoration:
              BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(24),
            border: Border.all(
              color:
                  const Color(0xFFE0E8F5),
            ),
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(0xFFFFEEEE),
                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                ),
                child: const Icon(
                  Icons
                      .error_outline_rounded,
                  color:
                      Color(0xFFDC2626),
                  size: 36,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Unable to load report',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(0xFF172033),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                error,
                textAlign:
                    TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color:
                      Color(0xFF718096),
                ),
              ),

              const SizedBox(height: 20),

              FilledButton.icon(
                onPressed: refreshReport,
                icon: const Icon(
                  Icons.refresh_rounded,
                ),
                label:
                    const Text('Try Again'),
                style:
                    FilledButton.styleFrom(
                  backgroundColor:
                      const Color(
                    0xFF2563EB,
                  ),
                  padding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 20,
                    vertical: 13,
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
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding:
              const EdgeInsets.all(24),
          decoration:
              BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(24),
            border: Border.all(
              color:
                  const Color(0xFFE0E8F5),
            ),
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(0xFFEAF1FF),
                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color:
                      Color(0xFF2563EB),
                  size: 36,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Report not found',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(0xFF172033),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'The requested report details are not available.',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color:
                      Color(0xFF718096),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}