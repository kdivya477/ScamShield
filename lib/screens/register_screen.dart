import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'package:http/http.dart' as http;

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  // ============================================================
  // REGISTER API
  // ============================================================

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      const String registerUrl = '${ApiService.baseUrl}/auth/register.php';

      final response = await http.post(
        Uri.parse(registerUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text,
        },
      );

      if (!mounted) return;

      final Map<String, dynamic> result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ?? 'Registration successful',
            ),
            backgroundColor: const Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        Navigator.pop(context);
      } else {
        final String message =
            result['message']?.toString() ?? 'Registration failed';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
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
      if (!mounted) return;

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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFF64748B), size: 21),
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
  // PASSWORD FIELD
  // ============================================================

  Widget _buildPasswordField({
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
    required String hint,
    required String emptyMessage,
    bool validateLength = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      textInputAction: TextInputAction.next,
      decoration: _inputDecoration(hint: hint, icon: Icons.lock_outline_rounded)
          .copyWith(
            suffixIcon: IconButton(
              tooltip: obscureText ? 'Show password' : 'Hide password',
              icon: Icon(
                obscureText
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: const Color(0xFF64748B),
              ),
              onPressed: onToggle,
            ),
          ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return emptyMessage;
        }

        if (validateLength && value.length < 8) {
          return 'Password must be at least 8 characters';
        }

        if (!validateLength && value != passwordController.text) {
          return 'Passwords do not match';
        }

        return null;
      },
    );
  }

  // ============================================================
  // DECORATIVE BACKGROUND
  // ============================================================

  Widget _buildBackground() {
    return Stack(
      children: [
        // Main gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEFF6FF), Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
            ),
          ),
        ),

        // Top-right soft circle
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

        // Bottom-left soft circle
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

        // Middle decorative circle
        Positioned(
          top: 260,
          left: -80,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2563EB).withValues(alpha: 0.035),
            ),
          ),
        ),

        // Faint shield on right
        Positioned(
          top: 100,
          right: 35,
          child: Transform.rotate(
            angle: 0.12,
            child: Icon(
              Icons.shield_outlined,
              size: 115,
              color: const Color(0xFF2563EB).withValues(alpha: 0.045),
            ),
          ),
        ),

        // Faint lock on left
        Positioned(
          bottom: 120,
          left: 35,
          child: Transform.rotate(
            angle: -0.12,
            child: Icon(
              Icons.lock_outline_rounded,
              size: 90,
              color: const Color(0xFF2563EB).withValues(alpha: 0.045),
            ),
          ),
        ),

        // Decorative curved border top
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

        // Decorative curved border bottom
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

        // Small dots
        Positioned(top: 150, left: 28, child: _dotPattern()),

        Positioned(bottom: 180, right: 25, child: _dotPattern()),
      ],
    );
  }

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
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ================================================
          // FULL BACKGROUND UI
          // ================================================
          Positioned.fill(child: _buildBackground()),

          // ================================================
          // CONTENT
          // ================================================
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
                        // ==========================================
                        // MAIN CARD
                        // ==========================================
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
                              // ========================================
                              // BLUE HEADER
                              // ========================================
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
                                    // Shield/person icon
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
                                        Icons.person_add_alt_1_rounded,
                                        color: Colors.white,
                                        size: 39,
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    const Text(
                                      'Create Account',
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
                                      'Join ScamShield and stay protected',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.90,
                                        ),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // ========================================
                              // FORM CONTENT
                              // ========================================
                              Padding(
                                padding: const EdgeInsets.all(27),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Create your account',
                                      style: TextStyle(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF172033),
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    const Text(
                                      'Enter your details to get started.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF718096),
                                      ),
                                    ),

                                    const SizedBox(height: 25),

                                    // ====================================
                                    // NAME
                                    // ====================================
                                    _buildLabel('Full name'),

                                    const SizedBox(height: 8),

                                    TextFormField(
                                      controller: nameController,
                                      textInputAction: TextInputAction.next,
                                      decoration: _inputDecoration(
                                        hint: 'Enter your full name',
                                        icon: Icons.person_outline_rounded,
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter your name';
                                        }

                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 18),

                                    // ====================================
                                    // EMAIL
                                    // ====================================
                                    _buildLabel('Email address'),

                                    const SizedBox(height: 8),

                                    TextFormField(
                                      controller: emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      decoration: _inputDecoration(
                                        hint: 'Enter your email',
                                        icon: Icons.email_outlined,
                                      ),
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

                                    const SizedBox(height: 18),

                                    // ====================================
                                    // PASSWORD
                                    // ====================================
                                    _buildLabel('Password'),

                                    const SizedBox(height: 8),

                                    _buildPasswordField(
                                      controller: passwordController,
                                      obscureText: obscurePassword,
                                      onToggle: () {
                                        setState(() {
                                          obscurePassword = !obscurePassword;
                                        });
                                      },
                                      hint: 'Create a password',
                                      emptyMessage: 'Please enter a password',
                                      validateLength: true,
                                    ),

                                    const SizedBox(height: 18),

                                    // ====================================
                                    // CONFIRM PASSWORD
                                    // ====================================
                                    _buildLabel('Confirm password'),

                                    const SizedBox(height: 8),

                                    _buildPasswordField(
                                      controller: confirmPasswordController,
                                      obscureText: obscureConfirmPassword,
                                      onToggle: () {
                                        setState(() {
                                          obscureConfirmPassword =
                                              !obscureConfirmPassword;
                                        });
                                      },
                                      hint: 'Re-enter your password',
                                      emptyMessage:
                                          'Please confirm your password',
                                    ),

                                    const SizedBox(height: 25),

                                    // ====================================
                                    // CREATE ACCOUNT BUTTON
                                    // ====================================
                                    SizedBox(
                                      width: double.infinity,
                                      height: 55,
                                      child: FilledButton(
                                        onPressed: isLoading ? null : register,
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
                                                    Icons
                                                        .person_add_alt_1_rounded,
                                                    size: 20,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Create Account',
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

                                    // ====================================
                                    // LOGIN
                                    // ====================================
                                    Center(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'Already have an account?',
                                            style: TextStyle(
                                              color: Color(0xFF64748B),
                                              fontSize: 14,
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Text(
                                              'Sign in',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF2563EB),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ==========================================
                        // SECURITY MESSAGE
                        // ==========================================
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
                                'Your information is protected by ScamShield',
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
