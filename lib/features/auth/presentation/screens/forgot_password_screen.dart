// lib/features/auth/presentation/screens/forgot_password_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Core imports
import 'package:vibana/core/theme/vibana_theme.dart';
import 'package:vibana/core/widgets/primary_button.dart';

// Feature-specific imports
import 'package:vibana/features/auth/presentation/widgets/auth_text_field.dart';

// Providers and States needed by this screen
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibana/features/auth/application/auth_notifier.dart'; // For AuthProcessState enum

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submitForgotPassword() async {
    if (_formKey.currentState?.validate() ?? false) {
      final email = _emailController.text.trim();

      final authNotifier = ref.read(authNotifierProvider.notifier);
      // authNotifier.resetState(); // Optional

      print("[ForgotPasswordScreen] Attempting to send reset email to $email");
      final success = await authNotifier.sendPasswordReset(email);
      print("[ForgotPasswordScreen] Send reset email result: $success");


      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Password reset email sent. Please check your inbox.'),
            backgroundColor: VibanaColors.success,
          ),
        );
        Navigator.of(context).pop(); // Go back to the previous screen (Login)
      } else {
        final errorMsg = authNotifier.errorMessage;
        print("[ForgotPasswordScreen] Send reset email failed: $errorMsg");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                errorMsg ?? 'Failed to send reset email. Please try again.'),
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
    print("[ForgotPasswordScreen] Building. AuthProcessState: $authProcessState");

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reset Password'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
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
                    height: 60,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.lock_reset, size: 60, color: VibanaColors.primary),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Forgot Your Password?',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(color: VibanaColors.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Enter your email address and we'll send you a link to reset your password.",
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 32),
                  AuthTextField(
                    controller: _emailController,
                    hintText: 'Your Email Address',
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
                  const SizedBox(height: 32),
                  PrimaryButton(
                    text: 'Send Reset Link',
                    isLoading: authProcessState == AuthProcessState.loading,
                    onPressed: _submitForgotPassword,
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () {
                      if (authProcessState != AuthProcessState.loading) {
                        Navigator.of(context).pop(); // Go back to the previous screen (Login)
                      }
                    },
                    child: Text(
                      'Back to Login',
                      style: textTheme.bodyMedium?.copyWith(
                        color: VibanaColors.primary,
                        fontWeight: FontWeight.bold,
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

