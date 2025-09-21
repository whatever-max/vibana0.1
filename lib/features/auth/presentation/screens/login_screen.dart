// lib/features/auth/presentation/screens/login_screen.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Core imports
import 'package:vibana/core/theme/vibana_theme.dart';
import 'package:vibana/core/widgets/primary_button.dart';

// Feature-specific imports
import 'package:vibana/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:vibana/features/auth/presentation/screens/signup_screen.dart'; // For navigation
import 'package:vibana/features/auth/presentation/screens/forgot_password_screen.dart'; // For navigation

// Providers and States needed by this screen
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart'; // For authNotifierProvider
import 'package:vibana/features/auth/application/auth_notifier.dart'; // For AuthProcessState enum

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    // Hide keyboard
    FocusScope.of(context).unfocus();

    if (_formKey.currentState?.validate() ?? false) {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      final authNotifier = ref.read(authNotifierProvider.notifier);
      // authNotifier.resetState(); // Optional: Call this if your AuthNotifier might hold old error messages

      print("[LoginScreen] Attempting login for $email");
      final success = await authNotifier.signIn(email, password);
      print("[LoginScreen] Login attempt result: $success");

      if (!mounted) return; // Check if the widget is still in the widget tree

      if (!success) {
        final errorMsg = authNotifier.errorMessage;
        print("[LoginScreen] Login failed: $errorMsg");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg ?? 'Login failed. Please check your credentials.'),
            backgroundColor: VibanaColors.error,
          ),
        );
      }
      // On successful login, the AuthGate widget (listening to currentSupabaseUserProvider)
      // will automatically rebuild and navigate to the HomeScreen.
      // No explicit navigation (like Navigator.pushReplacement) is needed here from LoginScreen
      // because the change in auth state will trigger AuthGate.
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Watch the auth process state for UI changes (e.g., loading indicator on button)
    final authProcessState = ref.watch(authNotifierProvider);

    print("[LoginScreen] Building. AuthProcessState: $authProcessState");

    // Optional: Listen for one-time error messages if not handled by _submitLogin
    // ref.listen<AuthProcessState>(authNotifierProvider, (previous, next) {
    //   if (next == AuthProcessState.error && (previous != AuthProcessState.error || authNotifier.errorMessage != null /* to show new errors */)) {
    //     final errorMsg = ref.read(authNotifierProvider.notifier).errorMessage;
    //     if (errorMsg != null && mounted) { // Ensure errorMsg is not null and widget is mounted
    //       ScaffoldMessenger.of(context).showSnackBar(
    //         SnackBar(content: Text(errorMsg), backgroundColor: VibanaColors.error),
    //       );
    //       // ref.read(authNotifierProvider.notifier).resetState(); // Clear error after showing
    //     }
    //   }
    // });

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
                    'Welcome Back to Vibana!',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(color: VibanaColors.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Login to continue your journey.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 32),
                  AuthTextField(
                    controller: _emailController,
                    hintText: 'Email Address',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$").hasMatch(value.trim())) {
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
                        return 'Please enter your password';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        // Navigate to Forgot Password screen
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                        );
                      },
                      child: Text(
                        'Forgot Password?',
                        style: textTheme.bodySmall?.copyWith(color: VibanaColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: 'Login',
                    isLoading: authProcessState == AuthProcessState.loading,
                    onPressed: _submitLogin, // Calls the method that handles logic and state
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: "Don't have an account? ",
                        style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                        children: <TextSpan>[
                          TextSpan(
                            text: 'Sign Up',
                            style: textTheme.bodyMedium?.copyWith(
                              color: VibanaColors.primary,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                // Only navigate if not currently processing (e.g., login attempt in progress)
                                if (authProcessState != AuthProcessState.loading) {
                                  // Navigate to Signup screen, replacing the current route
                                  // so user can't go "back" to login from signup easily
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(builder: (context) => const SignupScreen()),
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

