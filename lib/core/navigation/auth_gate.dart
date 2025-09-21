// lib/core/navigation/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart'; // For currentSupabaseUserProvider
import 'package:vibana/features/auth/presentation/screens/login_screen.dart';
import 'package:vibana/features/home/presentation/screens/home_screen.dart';
import 'package:vibana/core/theme/vibana_theme.dart'; // For loading indicator color

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(currentSupabaseUserProvider);

    print("[AuthGate] Building. AuthState hasValue: ${authState.hasValue}, isLoading: ${authState.isLoading}, hasError: ${authState.hasError}");

    return authState.when(
      data: (user) {
        if (user != null) {
          print("[AuthGate] User is LOGGED IN (ID: ${user.id}). Showing HomeScreen.");
          return const HomeScreen();
        } else {
          print("[AuthGate] User is NOT logged in. Showing LoginScreen.");
          return const LoginScreen();
        }
      },
      loading: () {
        print("[AuthGate] Auth state is LOADING. Showing loading indicator.");
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: VibanaColors.primary),
          ),
        );
      },
      error: (error, stackTrace) {
        print("[AuthGate] Auth state ERROR: $error. Showing LoginScreen as fallback.");
        return const LoginScreen(); // Fallback to LoginScreen on error
      },
    );
  }
}