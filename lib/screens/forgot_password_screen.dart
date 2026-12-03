import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'package:http/http.dart' as http;

import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();

  bool isLoading = false;

  // ============================================================
  // SEND RESET CODE
  // ============================================================

  Future<void> sendResetCode() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final String url = '${ApiService.baseUrl}/auth/forgot_password.php';

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'email': emailController.text.trim()},
      );

      if (!mounted) {
        return;
      }

      final Map<String, dynamic> result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  'Reset code generated successfully.',
            ),
            backgroundColor: const Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ResetPasswordScreen(email: emailController.text.trim()),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ?? 'Unable to send reset code.',
            ),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to connect to server: $e'),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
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
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration() {
    return InputDecoration(
      hintText: 'Enter your registered email',
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      prefixIcon: const Icon(
        Icons.email_outlined,
        color: Color(0xFF64748B),
        size: 21,
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 2),
      ),
    );
  }

  // ============================================================
  // LABEL
  // ============================================================

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Color(0xFF334155),
      ),
    );
  }

  // ============================================================
  // DECORATIVE DOT PATTERN
  // ============================================================

  Widget _dotPattern() {
    return SizedBox(
      width: 70,
      height: 70,
      child: Wrap(
        spacing: 9,
        runSpacing: 9,
        children: List.generate(
          25,
          (index) => Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FULL BACKGROUND
  // ============================================================

  Widget _buildBackground() {
    return Stack(
      children: [
        // Main background
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEFF6FF), Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
            ),
          ),
        ),

        // Top-right circle
        Positioned(
          top: -120,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF3B82F6).withValues(alpha: 0.08),
            ),
          ),
        ),

        // Bottom-left circle
        Positioned(
          bottom: -140,
          left: -120,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF60A5FA).withValues(alpha: 0.08),
            ),
          ),
        ),

        // Middle soft circle
        Positioned(
          top: 250,
          left: -90,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2563EB).withValues(alpha: 0.035),
            ),
          ),
        ),

        // Faint shield
        Positioned(
          top: 95,
          right: 30,
          child: Transform.rotate(
            angle: 0.12,
            child: Icon(
              Icons.shield_outlined,
              size: 120,
              color: const Color(0xFF2563EB).withValues(alpha: 0.045),
            ),
          ),
        ),

        // Faint lock
        Positioned(
          bottom: 120,
          left: 30,
          child: Transform.rotate(
            angle: -0.12,
            child: Icon(
              Icons.lock_outline_rounded,
              size: 90,
              color: const Color(0xFF2563EB).withValues(alpha: 0.045),
            ),
          ),
        ),

        // Top curved decoration
        Positioned(
          top: 65,
          left: -40,
          right: -40,
          child: Container(
            height: 90,
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFF2563EB).withValues(alpha: 0.035),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),

        // Bottom curved decoration
        Positioned(
          bottom: 40,
          left: -60,
          right: -60,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFF2563EB).withValues(alpha: 0.03),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),

        // Dots
        Positioned(top: 145, left: 28, child: _dotPattern()),

        Positioned(bottom: 175, right: 25, child: _dotPattern()),
      ],
    );
  }

  // ============================================================
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ========================================================
          // FULL PAGE BACKGROUND
          // ========================================================
          Positioned.fill(child: _buildBackground()),

          // ========================================================
          // CONTENT
          // ========================================================
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 30,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // ==================================================
                        // MAIN CARD
                        // ==================================================
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.97),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF1E3A8A,
                                ).withValues(alpha: 0.10),
                                blurRadius: 35,
                                offset: const Offset(0, 18),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // ==========================================
                              // BLUE HEADER
                              // ==========================================
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.fromLTRB(
                                  25,
                                  30,
                                  25,
                                  27,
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
                                    topLeft: Radius.circular(28),
                                    topRight: Radius.circular(28),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    // Icon
                                    Container(
                                      width: 76,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.15,
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.25,
                                          ),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.lock_reset_rounded,
                                        color: Colors.white,
                                        size: 42,
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    const Text(
                                      'Reset Password',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                      ),
                                    ),

                                    const SizedBox(height: 7),

                                    Text(
                                      'Recover your ScamShield account securely',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.90,
                                        ),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // ==========================================
                              // FORM
                              // ==========================================
                              Padding(
                                padding: const EdgeInsets.all(27),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Forgot your password?',
                                      style: TextStyle(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF172033),
                                      ),
                                    ),

                                    const SizedBox(height: 7),

                                    const Text(
                                      'Enter your registered email and we’ll send you a reset code.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        height: 1.4,
                                        color: Color(0xFF718096),
                                      ),
                                    ),

                                    const SizedBox(height: 25),

                                    // ======================================
                                    // EMAIL LABEL
                                    // ======================================
                                    _buildLabel('Email address'),

                                    const SizedBox(height: 8),

                                    // ======================================
                                    // EMAIL FIELD
                                    // ======================================
                                    TextFormField(
                                      controller: emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) {
                                        if (!isLoading) {
                                          sendResetCode();
                                        }
                                      },
                                      decoration: _inputDecoration(),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter your email';
                                        }

                                        if (!value.contains('@')) {
                                          return 'Please enter a valid email';
                                        }

                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 24),

                                    // ======================================
                                    // SEND RESET CODE
                                    // ======================================
                                    SizedBox(
                                      width: double.infinity,
                                      height: 55,
                                      child: FilledButton(
                                        onPressed: isLoading
                                            ? null
                                            : sendResetCode,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF2563EB,
                                          ),
                                          disabledBackgroundColor: const Color(
                                            0xFF93B4F7,
                                          ),
                                          elevation: 2,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                        ),
                                        child: isLoading
                                            ? const SizedBox(
                                                height: 24,
                                                width: 24,
                                                child:
                                                    CircularProgressIndicator(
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
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Send Reset Code',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),

                                    const SizedBox(height: 20),

                                    // ======================================
                                    // BACK TO LOGIN
                                    // ======================================
                                    Center(
                                      child: TextButton.icon(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        icon: const Icon(
                                          Icons.arrow_back_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Back to Login',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ==================================================
                        // SECURITY FOOTER
                        // ==================================================
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                size: 16,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                'Secure password recovery by ScamShield',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
