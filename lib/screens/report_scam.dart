
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ReportScam extends StatefulWidget {
  // Logged-in user's ID
  final int userId;

  const ReportScam({
    super.key,
    required this.userId,
  });

  @override
  State<ReportScam> createState() => _ReportScamState();
}

class _ReportScamState extends State<ReportScam> {
  final TextEditingController _titleController =
      TextEditingController();

  final TextEditingController _descriptionController =
      TextEditingController();

  final TextEditingController _phoneController =
      TextEditingController();

  final TextEditingController _websiteController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _upiController =
      TextEditingController();

  final TextEditingController _cityController =
      TextEditingController();

  final TextEditingController _stateController =
      TextEditingController();

  final TextEditingController _lossAmountController =
      TextEditingController();

  int? _selectedCategoryId;

  bool _submitted = false;

  // Risk information returned by PHP
  int _riskScore = 0;
  String _riskLevel = '';
  List<dynamic> _riskReasons = [];

  final List<Map<String, dynamic>> _categories = [
    {'id': 1, 'name': 'UPI Scam'},
    {'id': 2, 'name': 'Fake Job'},
    {'id': 3, 'name': 'Phishing'},
    {'id': 4, 'name': 'Fake Shopping'},
    {'id': 5, 'name': 'Investment Scam'},
    {'id': 6, 'name': 'Banking Scam'},
    {'id': 7, 'name': 'OTP Scam'},
    {'id': 8, 'name': 'QR Code Scam'},
    {'id': 9, 'name': 'Social Media Scam'},
    {'id': 10, 'name': 'Other'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _emailController.dispose();
    _upiController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _lossAmountController.dispose();

    super.dispose();
  }

  Future<void> _submitReport() async {
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a scam category.'),
        ),
      );
      return;
    }

    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title.'),
        ),
      );
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe the scam.'),
        ),
      );
      return;
    }

    double? lossAmount;

    if (_lossAmountController.text.trim().isNotEmpty) {
      lossAmount =
          double.tryParse(_lossAmountController.text.trim());

      if (lossAmount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid loss amount.'),
          ),
        );
        return;
      }
    }

    try {
      // Send the actual logged-in user's ID
      final result = await ApiService.createReport(
        userId: widget.userId,
        categoryId: _selectedCategoryId!,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        phoneNumber:
            _phoneController.text.trim().isEmpty
                ? null
                : _phoneController.text.trim(),
        website:
            _websiteController.text.trim().isEmpty
                ? null
                : _websiteController.text.trim(),
        email:
            _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
        upiId:
            _upiController.text.trim().isEmpty
                ? null
                : _upiController.text.trim(),
        city:
            _cityController.text.trim().isEmpty
                ? null
                : _cityController.text.trim(),
        state:
            _stateController.text.trim().isEmpty
                ? null
                : _stateController.text.trim(),
        lossAmount: lossAmount,
      );

      // Read risk information from PHP response
      final data = Map<String, dynamic>.from(
        result['data'] ?? {},
      );

      final score = data['risk_score'];

      if (!mounted) return;

      setState(() {
        _riskScore = score is int
            ? score
            : int.tryParse(score.toString()) ?? 0;

        _riskLevel =
            data['risk_level']?.toString() ?? 'Unknown';

        _riskReasons =
            List<dynamic>.from(data['reasons'] ?? []);

        _submitted = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ??
                'Report submitted successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to submit report: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report a Scam',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _submitted
          ? _buildSuccessScreen()
          : _buildReportForm(),
    );
  }

  Widget _buildReportForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Report a Scam',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Help protect others by reporting '
            'suspicious activity.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Scam Category',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<int>(
            initialValue: _selectedCategoryId,
            decoration: InputDecoration(
              hintText: 'Select scam category',
              prefixIcon: const Icon(Icons.category),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _categories.map((category) {
              return DropdownMenuItem<int>(
                value: category['id'] as int,
                child: Text(
                  category['name'] as String,
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCategoryId = value;
              });
            },
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _titleController,
            label: 'Title',
            hint: 'Example: Fake bank call',
            icon: Icons.title,
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _descriptionController,
            label: 'Description',
            hint: 'Describe what happened...',
            icon: Icons.description,
            maxLines: 5,
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _phoneController,
            label: 'Phone Number',
            hint: '+91 9876543210',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _websiteController,
            label: 'Website',
            hint: 'https://example.com',
            icon: Icons.language,
            keyboardType: TextInputType.url,
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'scammer@example.com',
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _upiController,
            label: 'UPI ID',
            hint: 'example@upi',
            icon: Icons.account_balance,
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _cityController,
            label: 'City',
            hint: 'Hyderabad',
            icon: Icons.location_city,
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _stateController,
            label: 'State',
            hint: 'Telangana',
            icon: Icons.map,
          ),

          const SizedBox(height: 20),

          _buildTextField(
            controller: _lossAmountController,
            label: 'Loss Amount',
            hint: '5000',
            icon: Icons.currency_rupee,
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submitReport,
              icon: const Icon(Icons.send),
              label: const Text('Submit Report'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Your report will initially be marked '
            'as pending and can be reviewed later.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildSuccessScreen() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle,
              size: 90,
            ),

            const SizedBox(height: 20),

            const Text(
              'Report Submitted',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'Thank you for helping protect '
              'the community from scams.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 30),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Risk Assessment',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      '$_riskScore / 100',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      _riskLevel,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    if (_riskReasons.isNotEmpty) ...[
                      const SizedBox(height: 20),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Why?',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      ..._riskReasons.map(
                        (reason) => Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: 6,
                            ),
                            child: Text(
                              '• ${reason.toString()}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  _submitted = false;
                  _selectedCategoryId = null;

                  _riskScore = 0;
                  _riskLevel = '';
                  _riskReasons = [];

                  _titleController.clear();
                  _descriptionController.clear();
                  _phoneController.clear();
                  _websiteController.clear();
                  _emailController.clear();
                  _upiController.clear();
                  _cityController.clear();
                  _stateController.clear();
                  _lossAmountController.clear();
                });
              },
              child: const Text(
                'Submit Another Report',
              ),
            ),
          ],
        ),
      ),
    );
  }
}