import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ReportScam extends StatefulWidget {
  final int userId;

  const ReportScam({
    super.key,
    required this.userId,
  });

  @override
  State<ReportScam> createState() => _ReportScamState();
}

class _ReportScamState extends State<ReportScam> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController websiteController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController upiController =
      TextEditingController();

  final TextEditingController cityController =
      TextEditingController();

  final TextEditingController stateController =
      TextEditingController();

  final TextEditingController lossController =
      TextEditingController();

  int? selectedCategory;

  bool isLoading = false;

  final List<Map<String, dynamic>> categories = [
    {
      'id': 1,
      'name': 'UPI Scam',
      'icon': Icons.account_balance_wallet_rounded,
    },
    {
      'id': 2,
      'name': 'Fake Job',
      'icon': Icons.work_outline_rounded,
    },
    {
      'id': 3,
      'name': 'Phishing',
      'icon': Icons.phishing_rounded,
    },
    {
      'id': 4,
      'name': 'Fake Shopping',
      'icon': Icons.shopping_bag_outlined,
    },
    {
      'id': 5,
      'name': 'Investment Scam',
      'icon': Icons.trending_down_rounded,
    },
    {
      'id': 6,
      'name': 'Banking Scam',
      'icon': Icons.account_balance_rounded,
    },
    {
      'id': 7,
      'name': 'OTP Scam',
      'icon': Icons.password_rounded,
    },
    {
      'id': 8,
      'name': 'QR Code Scam',
      'icon': Icons.qr_code_rounded,
    },
    {
      'id': 9,
      'name': 'Social Media Scam',
      'icon': Icons.people_outline_rounded,
    },
    {
      'id': 10,
      'name': 'Other',
      'icon': Icons.more_horiz_rounded,
    },
  ];

  // ============================================================
  // SUBMIT REPORT
  // ============================================================

  Future<void> submitReport() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedCategory == null) {
      _showMessage(
        'Please select a scam category.',
        const Color(0xFFDC2626),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final double? lossAmount =
          lossController.text.trim().isEmpty
              ? null
              : double.tryParse(
                  lossController.text.trim(),
                );

      final response = await ApiService.createReport(
        userId: widget.userId,
        categoryId: selectedCategory!,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        phoneNumber:
            phoneController.text.trim().isEmpty
                ? null
                : phoneController.text.trim(),
        website:
            websiteController.text.trim().isEmpty
                ? null
                : websiteController.text.trim(),
        email:
            emailController.text.trim().isEmpty
                ? null
                : emailController.text.trim(),
        upiId:
            upiController.text.trim().isEmpty
                ? null
                : upiController.text.trim(),
        city:
            cityController.text.trim().isEmpty
                ? null
                : cityController.text.trim(),
        state:
            stateController.text.trim().isEmpty
                ? null
                : stateController.text.trim(),
        lossAmount: lossAmount,
      );

      if (!mounted) return;

      final dynamic data = response['data'];

      String reportId = '';

      if (data is Map) {
        reportId = data['report_id']?.toString() ?? '';
      }

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            contentPadding: const EdgeInsets.all(26),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDCFCE7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFF16A34A),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Report Submitted',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172033),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Thank you for helping protect the ScamShield community.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF64748B),
                  ),
                ),
                if (reportId.isNotEmpty) ...[
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Report ID: $reportId',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        const Color(0xFFDC2626),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              color == const Color(0xFFDC2626)
                  ? Icons.error_outline_rounded
                  : Icons.info_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        24,
        26,
        24,
        28,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1D4ED8),
            Color(0xFF2563EB),
            Color(0xFF3B82F6),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            child: const Icon(
              Icons.report_problem_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Report a Scam',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Help protect others by reporting suspicious activity',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.90),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  color: Colors.white,
                  size: 17,
                ),
                SizedBox(width: 7),
                Text(
                  'ScamShield Community Protection',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF64748B),
        size: 21,
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFDCE3EC),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFDCE3EC),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFF2563EB),
          width: 1.5,
        ),
      ),
    );
  }

  // ============================================================
  // SECTION CARD
  // ============================================================

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFDCE6F7),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB)
                .withValues(alpha: 0.055),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172033),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF718096),
            ),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  // ============================================================
  // CATEGORY DROPDOWN
  // ============================================================

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<int>(
      initialValue: selectedCategory,
      isExpanded: true,
      decoration: _inputDecoration(
        'Select scam category',
        Icons.category_outlined,
      ),
      items: categories.map((category) {
        return DropdownMenuItem<int>(
          value: category['id'] as int,
          child: Row(
            children: [
              Icon(
                category['icon'] as IconData,
                size: 19,
                color: const Color(0xFF2563EB),
              ),
              const SizedBox(width: 10),
              Text(
                category['name'] as String,
                style: const TextStyle(
                  color: Color(0xFF334155),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedCategory = value;
        });
      },
    );
  }

  // ============================================================
  // SUBMIT BUTTON
  // ============================================================

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: isLoading ? null : submitReport,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF2563EB),
          disabledBackgroundColor: const Color(0xFF93B4F7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.send_rounded,
                    size: 20,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'Submit Scam Report',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    phoneController.dispose();
    websiteController.dispose();
    emailController.dispose();
    upiController.dispose();
    cityController.dispose();
    stateController.dispose();
    lossController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 18,
        title: const Row(
          children: [
            Icon(
              Icons.shield_rounded,
              color: Color(0xFF2563EB),
              size: 25,
            ),
            SizedBox(width: 9),
            Text(
              'Scam Report',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF172033),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                20,
                18,
                30,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // ==================================================
                    // WHAT HAPPENED
                    // ==================================================

                    _buildSectionCard(
                      title: 'What happened?',
                      subtitle:
                          'Give us the main details of the scam.',
                      child: Column(
                        children: [
                          _buildCategoryDropdown(),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: titleController,
                            maxLength: 255,
                            decoration: _inputDecoration(
                              'Report title',
                              Icons.title_rounded,
                            ).copyWith(
                              counterText: '',
                            ),
                            validator: (value) {
                              final title =
                                  value?.trim() ?? '';

                              if (title.isEmpty) {
                                return 'Please enter a title';
                              }

                              if (title.length < 3) {
                                return 'Title must be at least 3 characters';
                              }

                              if (title.length > 255) {
                                return 'Title is too long';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller:
                                descriptionController,
                            maxLines: 5,
                            maxLength: 5000,
                            decoration:
                                _inputDecoration(
                              'Describe what happened',
                              Icons.description_outlined,
                            ).copyWith(
                              alignLabelWithHint: true,
                              counterText: '',
                            ),
                            validator: (value) {
                              final description =
                                  value?.trim() ?? '';

                              if (description.isEmpty) {
                                return 'Please describe the scam';
                              }

                              if (description.length < 10) {
                                return 'Description must be at least 10 characters';
                              }

                              if (description.length > 5000) {
                                return 'Description is too long';
                              }

                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    // ==================================================
                    // SCAM DETAILS
                    // ==================================================

                    _buildSectionCard(
                      title: 'Scam details',
                      subtitle:
                          'Add any information you have. These fields are optional.',
                      child: Column(
                        children: [
                          TextFormField(
                            controller: phoneController,
                            keyboardType:
                                TextInputType.phone,
                            decoration:
                                _inputDecoration(
                              'Phone number',
                              Icons.phone_outlined,
                            ),
                          ),
                          const SizedBox(height: 13),
                          TextFormField(
                            controller: websiteController,
                            keyboardType:
                                TextInputType.url,
                            decoration:
                                _inputDecoration(
                              'Website URL',
                              Icons.language_rounded,
                            ),
                          ),
                          const SizedBox(height: 13),
                          TextFormField(
                            controller: emailController,
                            keyboardType:
                                TextInputType.emailAddress,
                            decoration:
                                _inputDecoration(
                              'Email address',
                              Icons.email_outlined,
                            ),
                          ),
                          const SizedBox(height: 13),
                          TextFormField(
                            controller: upiController,
                            decoration:
                                _inputDecoration(
                              'UPI ID',
                              Icons
                                  .account_balance_wallet_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ==================================================
                    // LOCATION & LOSS
                    // ==================================================

                    _buildSectionCard(
                      title: 'Location & loss',
                      subtitle:
                          'This information helps identify scam patterns.',
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller:
                                      cityController,
                                  decoration:
                                      _inputDecoration(
                                    'City',
                                    Icons
                                        .location_city_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller:
                                      stateController,
                                  decoration:
                                      _inputDecoration(
                                    'State',
                                    Icons.map_outlined,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 13),
                          TextFormField(
                            controller: lossController,
                            keyboardType:
                                const TextInputType
                                    .numberWithOptions(
                              decimal: true,
                            ),
                            decoration:
                                _inputDecoration(
                              'Financial loss (optional)',
                              Icons.currency_rupee_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ==================================================
                    // REVIEW INFORMATION
                    // ==================================================

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      margin:
                          const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius:
                            BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFBFDBFE),
                        ),
                      ),
                      child: const Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFF2563EB),
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Your report will be reviewed before it becomes a verified community report.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ==================================================
                    // SUBMIT
                    // ==================================================

                    _buildSubmitButton(),
                    const SizedBox(height: 18),
                    const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                          color: Color(0xFF64748B),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Help keep the ScamShield community safe',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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