import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'location_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;

  bool _obscurePassword = true;

  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  // ============================================
  // CREATE ACCOUNT
  // ============================================

  Future<void> _signup() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // --------------------------------------------
    // VALIDATION
    // --------------------------------------------

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showMessage('Please fill all fields.', isError: true);
      return;
    }

    if (!email.contains('@')) {
      _showMessage('Please enter a valid email address.', isError: true);
      return;
    }

    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Passwords do not match.', isError: true);
      return;
    }

    // --------------------------------------------
    // START LOADING
    // --------------------------------------------

    setState(() {
      _isLoading = true;
    });

    try {
      // ==========================================
      // CREATE FIREBASE AUTH ACCOUNT
      // ==========================================

      final UserCredential credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final User? user = credential.user;

      if (user == null) {
        throw Exception('User account was not created.');
      }

      // ==========================================
      // CREATE USER DOCUMENT IN FIRESTORE
      // ==========================================

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': email.toLowerCase(),

        // Location information
        'lastLatitude': null,
        'lastLongitude': null,

        // Default risk
        'riskLevel': 'LOW',

        // Time
        'createdAt': FieldValue.serverTimestamp(),
        'locationUpdatedAt': FieldValue.serverTimestamp(),
      });

      // ==========================================
      // UPDATE LOCATION
      //
      // IMPORTANT:
      // Location should NOT keep signup loading
      // forever if permission/GPS has a problem.
      // ==========================================

      try {
        await LocationService.updateCurrentUserLocation().timeout(
          const Duration(seconds: 10),
        );
      } catch (e) {
        debugPrint('Location update skipped during signup: $e');
      }

      if (!mounted) return;

      // ==========================================
      // SUCCESS MESSAGE
      // ==========================================

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // ==========================================
      // RETURN TO LOGIN SCREEN
      // ==========================================

      Navigator.pop(context);
    }
    // ============================================
    // FIREBASE AUTH ERRORS
    // ============================================
    on FirebaseAuthException catch (e) {
      String message = 'Account creation failed.';

      if (e.code == 'email-already-in-use') {
        message = 'An account already exists with this email.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'weak-password') {
        message = 'Please choose a stronger password.';
      } else if (e.code == 'operation-not-allowed') {
        message = 'Email/password login is not enabled in Firebase.';
      } else {
        debugPrint(
          'Firebase Auth signup error: '
          '${e.code} - ${e.message}',
        );
      }

      if (mounted) {
        _showMessage(message, isError: true);
      }
    }
    // ============================================
    // OTHER ERRORS
    // ============================================
    catch (e) {
      debugPrint('Signup error: $e');

      if (mounted) {
        _showMessage('Something went wrong. Please try again.', isError: true);
      }
    }
    // ============================================
    // STOP LOADING
    // ============================================
    finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================
  // SHOW MESSAGE
  // ============================================

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // ============================================
  // UI
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),

      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),

            child: Card(
              elevation: 4,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              child: Padding(
                padding: const EdgeInsets.all(28),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    // ======================================
                    // ICON
                    // ======================================
                    Container(
                      width: 75,
                      height: 75,

                      decoration: const BoxDecoration(
                        color: Color(0xFFE0ECFF),
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.person_add_alt_1,
                        color: Color(0xFF2563EB),
                        size: 38,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ======================================
                    // TITLE
                    // ======================================
                    const Text(
                      'Create Account',

                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Create your account to use the '
                      'Landslide Risk Monitoring System.',

                      textAlign: TextAlign.center,

                      style: TextStyle(color: Color(0xFF64748B)),
                    ),

                    const SizedBox(height: 30),

                    // ======================================
                    // EMAIL
                    // ======================================
                    TextField(
                      controller: _emailController,

                      enabled: !_isLoading,

                      keyboardType: TextInputType.emailAddress,

                      decoration: InputDecoration(
                        labelText: 'Email Address',

                        prefixIcon: const Icon(Icons.email_outlined),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ======================================
                    // PASSWORD
                    // ======================================
                    TextField(
                      controller: _passwordController,

                      enabled: !_isLoading,

                      obscureText: _obscurePassword,

                      decoration: InputDecoration(
                        labelText: 'Password',

                        prefixIcon: const Icon(Icons.lock_outline),

                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),

                          onPressed: _isLoading
                              ? null
                              : () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                        ),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ======================================
                    // CONFIRM PASSWORD
                    // ======================================
                    TextField(
                      controller: _confirmPasswordController,

                      enabled: !_isLoading,

                      obscureText: _obscureConfirmPassword,

                      decoration: InputDecoration(
                        labelText: 'Confirm Password',

                        prefixIcon: const Icon(Icons.lock_outline),

                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),

                          onPressed: _isLoading
                              ? null
                              : () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                        ),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ======================================
                    // CREATE ACCOUNT BUTTON
                    // ======================================
                    SizedBox(
                      width: double.infinity,

                      height: 52,

                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _signup,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),

                          foregroundColor: Colors.white,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,

                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Create Account',

                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ======================================
                    // LOGIN
                    // ======================================
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              Navigator.pop(context);
                            },

                      child: const Text('Already have an account? Login'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
