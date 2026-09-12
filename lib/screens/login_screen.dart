import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../main.dart';
import '../services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  // ============================================================
  // LOGIN
  // ============================================================

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // ==========================================================
      // LOGIN THROUGH APISERVICE
      // ==========================================================

      final Map<String, dynamic> result =
          await ApiService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) {
        return;
      }

      // ==========================================================
      // GET USER DATA
      // ==========================================================

      final dynamic data = result['data'];

      if (data is! Map) {
        throw Exception('Invalid login response');
      }

      final int userId =
          int.tryParse(
                data['id']?.toString() ?? '',
              ) ??
              0;

      final String name =
          data['name']?.toString() ?? '';

      final String email =
          data['email']?.toString() ?? '';

      final String role =
          data['role']?.toString() ?? 'user';

      if (userId <= 0) {
        throw Exception(
          'Invalid user information received.',
        );
      }

      // ==========================================================
      // CHECK AUTHENTICATION TOKEN
      // ==========================================================

      if (ApiService.authToken == null ||
          ApiService.authToken!.isEmpty) {
        throw Exception(
          'Authentication token was not saved.',
        );
      }

      // ==========================================================
      // TEMPORARY TOKEN DEBUG
      // REMOVE THIS AFTER TESTING
      // ==========================================================

      debugPrint(
        'AUTH TOKEN EXISTS: ${ApiService.authToken != null}',
      );

      debugPrint(
        'AUTH TOKEN LENGTH: ${ApiService.authToken!.length}',
      );

      debugPrint(
        'AUTH TOKEN: ${ApiService.authToken}',
      );

      // ==========================================================
      // SAVE LOGIN SESSION
      // ==========================================================

      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      await prefs.setInt(
        'user_id',
        userId,
      );

      await prefs.setString(
        'user_role',
        role,
      );

      await prefs.setString(
        'user_name',
        name,
      );

      await prefs.setString(
        'user_email',
        email,
      );

      // ==========================================================
      // DEBUG SAVED SESSION
      // ==========================================================

      debugPrint(
        'SAVED USER ID: ${prefs.getInt('user_id')}',
      );

      debugPrint(
        'SAVED USER ROLE: ${prefs.getString('user_role')}',
      );

      debugPrint(
        'SAVED USER NAME: ${prefs.getString('user_name')}',
      );

      debugPrint(
        'SAVED USER EMAIL: ${prefs.getString('user_email')}',
      );

      // ==========================================================
      // GO TO HOME PAGE
      // ==========================================================

      if (!mounted) {
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(
            userId: userId,
            userRole: role,
          ),
        ),
        (route) => false,
      );
    }

    // ============================================================
    // LOGIN ERROR
    // ============================================================

    catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }

    // ============================================================
    // STOP LOADING
    // ============================================================

    finally {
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
    passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  // ==================================================
                  // LOGO
                  // ==================================================

                  const Icon(
                    Icons.security,
                    size: 80,
                  ),

                  const SizedBox(height: 20),

                  // ==================================================
                  // TITLE
                  // ==================================================

                  const Text(
                    'ScamShield',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Protect yourself from online scams',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ==================================================
                  // EMAIL
                  // ==================================================

                  TextFormField(
                    controller: emailController,
                    keyboardType:
                        TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'Enter your email',
                      prefixIcon: Icon(
                        Icons.email,
                      ),
                      border: OutlineInputBorder(),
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

                  const SizedBox(height: 20),

                  // ==================================================
                  // PASSWORD
                  // ==================================================

                  TextFormField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(
                        Icons.lock,
                      ),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword =
                                !obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return 'Please enter your password';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 30),

                  // ==================================================
                  // LOGIN BUTTON
                  // ==================================================

                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed:
                          isLoading
                              ? null
                              : login,
                      child: isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'LOGIN',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // ==================================================
                  // FORGOT PASSWORD
                  // ==================================================

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // ==================================================
                  // REGISTER
                  // ==================================================

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const RegisterScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Register',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}