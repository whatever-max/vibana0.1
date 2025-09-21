// lib/core/navigation/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // For accessing providers in redirect

// Import your screen classes
import 'package:vibana/features/auth/presentation/screens/login_screen.dart';
import 'package:vibana/features/auth/presentation/screens/signup_screen.dart';
import 'package:vibana/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:vibana/features/home/presentation/screens/home_screen.dart';
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart'; // For authStateChangesProvider
// Import ProfileScreen once created
// import 'package:vibana/features/profile/presentation/screens/profile_screen.dart';
// Import ListingDetailScreen once created
// import 'package:vibana/features/stays/presentation/screens/listing_detail_screen.dart';

// For AuthGate-like logic within GoRouter redirect
// final supabaseClientProvider is already defined in auth_providers.dart

// Provider for your GoRouter instance
final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/', // Often a splash screen or home if already logged in
    debugLogDiagnostics: true, // Useful for debugging navigation
    routes: [
      GoRoute(
        path: '/',
        name: 'home', // Or 'splash' if you have one
        builder: (context, state) => const HomeScreen(),
        // Add redirects here if you want to handle auth state directly
        // without a separate AuthGate widget as the MaterialApp home.
        // See redirect logic example below.
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      // --- Example for Profile Screen (Uncomment and create the screen) ---
      // GoRoute(
      //   path: '/profile',
      //   name: 'profile',
      //   builder: (context, state) => const ProfileScreen(),
      // ),
      // --- Example for Listing Detail Screen (Uncomment and create the screen) ---
      // This shows how to pass parameters
      // GoRoute(
      //   path: '/listing/:listingId', // :listingId is a path parameter
      //   name: 'listingDetail',
      //   builder: (context, state) {
      //     final listingId = state.pathParameters['listingId'];
      //     if (listingId == null) {
      //       // Handle error, maybe redirect to home or show an error page
      //       return const Scaffold(body: Center(child: Text("Listing not found")));
      //     }
      //     return ListingDetailScreen(listingId: listingId);
      //   },
      // ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      // This is where you can implement logic similar to AuthGate.
      // We need to access the auth state.
      // Note: Accessing providers directly in `redirect` can be tricky
      // because `ref` isn't directly available. A common pattern is to
      // use a Listenable that GoRouter can listen to, or to check auth state
      // in a more global way.
      //
      // For simplicity with Riverpod, often the MaterialApp's `home` is an AuthGate widget
      // which then renders the appropriate screen, and GoRouter handles routes *after*
      // the initial auth check.
      //
      // If you want GoRouter to handle *all* routing including initial auth:
      final loggedIn = ref.read(currentSupabaseUserProvider).asData?.value != null; // Example check
      final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/signup' || state.matchedLocation == '/forgot-password';

      if (!loggedIn && !loggingIn) {
        return '/login'; // If not logged in and not on a login/signup page, redirect to login
      }
      if (loggedIn && loggingIn) {
        return '/'; // If logged in and trying to access login/signup, redirect to home
      }

      return null; // No redirect needed
    },
    // You can also add errorBuilder for handling unknown routes
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Text('Oops! The page ${state.uri} could not be found.'),
      ),
    ),
  );
});

