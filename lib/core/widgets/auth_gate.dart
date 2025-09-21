// lib/core/widgets/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase_flutter; // For User type
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibana/features/auth/presentation/screens/login_screen.dart';
import 'package:vibana/features/home/presentation/screens/home_screen.dart';
// import 'package:vibana/core/theme/vibana_theme.dart'; // If you use VibanaColors for loader

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(currentSupabaseUserProvider);

    // Corrected print statement:
    // 1. Access the underlying User? object via authState.asData?.value
    // 2. Then safely access its 'id' property with another ?.
    // This will print "user: null" if authState is not AsyncData or if the user object itself is null.
    final supabase_flutter.User? currentUser = authState.asData?.value;
    print(
        "[AuthGate] Building. AuthState hasValue: ${authState.hasValue}, "
            "isLoading: ${authState.isLoading}, "
            "hasError: ${authState.hasError}, "
            "user ID: ${currentUser?.id}"); // Corrected access

    return authState.when(
      data: (user) { // 'user' here is of type supabase_flutter.User?
        if (user != null) {
          print("[AuthGate] User is LOGGED IN (User ID: ${user.id}). Showing HomeScreen.");
          return const HomeScreen();
        } else {
          print("[AuthGate] User is NOT logged in (user object is null). Showing LoginScreen.");
          return const LoginScreen();
        }
      },
      loading: () {
        print("[AuthGate] Auth state is LOADING. Showing loading indicator.");
        return const Scaffold(
          body: Center(
            // child: CircularProgressIndicator(color: VibanaColors.primary), // Example with custom color
            child: CircularProgressIndicator(),
          ),
        );
      },
      error: (error, stackTrace) {
        print("[AuthGate] Auth state has ERROR: $error. Stack: $stackTrace. Showing LoginScreen.");
        return const LoginScreen(); // Fallback to LoginScreen on error
      },
    );
  }
}
