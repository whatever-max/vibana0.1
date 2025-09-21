// lib/features/auth/presentation/screens/signup_screen.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Core imports
import 'package:vibana/core/theme/vibana_theme.dart';
import 'package:vibana/core/widgets/primary_button.dart';

// Feature-specific imports
import 'package:vibana/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:vibana/features/auth/presentation/screens/login_screen.dart';

// Providers and States needed by this screen
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibana/features/auth/application/auth_notifier.dart'; // For AuthProcessState enum

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitSignup() async {
    if (_formKey.currentState?.validate() ?? false) {
      final fullName = _fullNameController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      final authNotifier = ref.read(authNotifierProvider.notifier);
      // authNotifier.resetState(); // Optional

      print("[SignupScreen] Attempting signup for $email");
      final success = await authNotifier.signUp(email, password, fullName: fullName);
      print("[SignupScreen] Signup attempt result: $success");

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Signup successful! Please check your email to verify if required.'),
            backgroundColor: VibanaColors.success,
          ),
        );
        // AuthGate will handle navigation if user becomes authenticated.
        // If email verification is required, user might still be shown LoginScreen by AuthGate
        // until their email is verified and Supabase session becomes active.
        // You might want to navigate them to the login screen explicitly here.
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
              (Route<dynamic> route) => false, // Remove all previous routes
        );

      } else {
        final errorMsg = authNotifier.errorMessage;
        print("[SignupScreen] Signup failed: $errorMsg");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg ?? 'Signup failed. Please try again.'),
            backgroundColor: VibanaColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final authProcessState = ref.watch(authNotifierProvider);
    print("[SignupScreen] Building. AuthProcessState: $authProcessState");


    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Image.asset(
                    'assets/images/vibana_logo_placeholder.png', // Ensure this asset exists
                    height: 80,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.music_note, size: 80, color: VibanaColors.primary),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Create Your Vibana Account',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(color: VibanaColors.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Join the vibe, explore and book amazing places!',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 32),
                  AuthTextField(
                    controller: _fullNameController,
                    hintText: 'Full Name',
                    prefixIcon: Icons.person_outline,
                    keyboardType: TextInputType.name,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your full name';
                      }
                      if (value.trim().length < 3) {
                        return 'Full name must be at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _emailController,
                    hintText: 'Email Address',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(value.trim())) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _passwordController,
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    keyboardType: TextInputType.visiblePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm Password',
                    prefixIcon: Icons.lock_outline,
                    obscureText: _obscureConfirmPassword,
                    keyboardType: TextInputType.visiblePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  PrimaryButton(
                    text: 'Create Account',
                    isLoading: authProcessState == AuthProcessState.loading,
                    onPressed: _submitSignup,
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: "Already have an account? ",
                        style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                        children: <TextSpan>[
                          TextSpan(
                            text: 'Login',
                            style: textTheme.bodyMedium?.copyWith(
                              color: VibanaColors.primary,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                if (authProcessState != AuthProcessState.loading) {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                                  );
                                }
                              },
                          ),
                        ],
                      ),
                    ),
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

