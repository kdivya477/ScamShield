import 'package:flutter/material.dart';

import '../services/api_service.dart';

class PhoneChecker extends StatefulWidget {
  const PhoneChecker({super.key});

  @override
  State<PhoneChecker> createState() => _PhoneCheckerState();
}

class _PhoneCheckerState extends State<PhoneChecker> {
  final TextEditingController _phoneController =
      TextEditingController();

  String? _result;
  int? _riskScore;
  List<String> _riskReasons = [];

  bool _isChecking = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // CHECK PHONE NUMBER
  // --------------------------------------------------

  Future<void> _checkPhoneNumber() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      setState(() {
        _result = 'Please enter a phone number.';
        _riskScore = null;
        _riskReasons = [];
      });

      return;
    }

    setState(() {
      _isChecking = true;
      _result = null;
      _riskScore = null;
      _riskReasons = [];
    });

    try {
      final result =
          await ApiService.checkPhoneNumber(phone);

      final int score =
          int.tryParse(
                result['score']?.toString() ?? '0',
              ) ??
              0;

      final String level =
          result['level']?.toString() ??
              'UNKNOWN';

      final dynamic reasonsData =
          result['reasons'];

      List<String> reasons = [];

      if (reasonsData is List) {
        reasons = reasonsData
            .map(
              (reason) => reason.toString(),
            )
            .toList();
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _riskScore = score;
        _result = level;
        _riskReasons = reasons;
        _isChecking = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _result = 'Unable to check phone number';
        _riskScore = null;
        _riskReasons = [];
        _isChecking = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  // --------------------------------------------------
  // RISK COLOR
  // --------------------------------------------------

  Color _getRiskColor(int score) {
    if (score >= 60) {
      return Colors.red;
    } else if (score >= 30) {
      return Colors.orange;
    }

    return Colors.green;
  }

  // --------------------------------------------------
  // RISK ICON
  // --------------------------------------------------

  IconData _getRiskIcon(int score) {
    if (score >= 60) {
      return Icons.dangerous;
    } else if (score >= 30) {
      return Icons.warning;
    }

    return Icons.check_circle;
  }

  // --------------------------------------------------
  // BUILD UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final int currentScore = _riskScore ?? 0;

    final Color riskColor =
        _getRiskColor(currentScore);

    final IconData riskIcon =
        _getRiskIcon(currentScore);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Check Phone Number',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            const Text(
              'Phone Number Safety Checker',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Enter a suspicious phone number to '
              'perform a risk analysis using the '
              'ScamShield backend.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 30),

            // ------------------------------
            // PHONE INPUT
            // ------------------------------

            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              enabled: !_isChecking,

              decoration: InputDecoration(
                labelText: 'Phone Number',
                hintText: '+91 9876543210',

                prefixIcon: const Icon(
                  Icons.phone,
                ),

                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ------------------------------
            // CHECK BUTTON
            // ------------------------------

            SizedBox(
              width: double.infinity,

              child: ElevatedButton.icon(
                onPressed:
                    _isChecking
                        ? null
                        : _checkPhoneNumber,

                icon: _isChecking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.search,
                      ),

                label: Text(
                  _isChecking
                      ? 'Checking...'
                      : 'Check Number',
                ),

                style:
                    ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ------------------------------
            // RESULT CARD
            // ------------------------------

            if (_result != null)
              Card(
                elevation: 3,

                child: Padding(
                  padding:
                      const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      Icon(
                        riskIcon,
                        size: 60,
                        color: riskColor,
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Risk Assessment',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        '$_riskScore / 100',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight:
                              FontWeight.bold,
                          color: riskColor,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        _result!,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                          color: riskColor,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ------------------------------
                      // REASONS
                      // ------------------------------

                      if (_riskReasons.isNotEmpty) ...[
                        const Align(
                          alignment:
                              Alignment.centerLeft,

                          child: Text(
                            'Why was this score given?',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        ..._riskReasons.map(
                          (reason) => ListTile(
                            contentPadding:
                                EdgeInsets.zero,

                            leading: Icon(
                              Icons.warning_amber,
                              color: riskColor,
                            ),

                            title: Text(reason),
                          ),
                        ),
                      ],

                      const SizedBox(height: 10),

                      Text(
                        'Phone number checked:\n'
                        '${_phoneController.text.trim()}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'This is a basic prototype analysis. '
                        'A production ScamShield system will use '
                        'verified reports, threat intelligence, '
                        'and additional backend analysis.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}