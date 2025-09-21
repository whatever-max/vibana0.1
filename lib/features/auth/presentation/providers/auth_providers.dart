// lib/features/auth/presentation/providers/auth_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase_flutter;
import 'package:fpdart/fpdart.dart'; // Keep: Used by types from AuthRepository

// Ensure these imports point to your files where the classes are defined
import '../../application/auth_notifier.dart';
import '../../application/user_profile_notifier.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart'; // Should have non-nullable AuthState stream
import '../../data/repositories/auth_repository_impl.dart'; // Should implement non-nullable AuthState stream

// Provides the Supabase client instance.
final supabaseClientProvider = Provider<supabase_flutter.SupabaseClient>((ref) {
  return supabase_flutter.Supabase.instance.client;
});

// Provides the AuthRepository implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthRepositoryImpl(client); // Uses the implementation from Step 2
});

// StreamProvider that exposes Supabase authentication state changes.
final authStateChangesProvider = StreamProvider<supabase_flutter.AuthState>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  // Due to changes in AuthRepository (Steps 1 & 2),
  // authRepo.authStateChanges is now Stream<supabase_flutter.AuthState> (non-nullable)

  // The .map is optional if you're just passing the event through.
  // If you include it, 'event' will be non-nullable AuthState.
  return authRepo.authStateChanges.map((event) { // event is AuthState (non-nullable)
    // print("[authStateChangesProvider] Event: ${event.event}, Session: ${event.session?.user?.id}");
    return event; // Returning AuthState, which matches StreamProvider<AuthState>
  });
  // OR, if no mapping/logging is needed here:
  // return authRepo.authStateChanges;
});


// FutureProvider that fetches the current Supabase User object.
final currentSupabaseUserProvider = FutureProvider<supabase_flutter.User?>((ref) async {
  final authRepo = ref.watch(authRepositoryProvider);
  final result = await authRepo.getCurrentSupabaseUser();
  return result.fold(
        (failure) {
      // print("[currentSupabaseUserProvider] Failed to get user: ${failure.message}");
      return null;
    },
        (supabaseUser) {
      // print("[currentSupabaseUserProvider] Successfully got user: ${supabaseUser?.id}");
      return supabaseUser;
    },
  );
});

// NotifierProvider for handling authentication process states.
final authNotifierProvider =
NotifierProvider<AuthNotifier, AuthProcessState>(AuthNotifier.new);

// AsyncNotifierProvider for managing the UserProfile data.
final userProfileProvider =
AsyncNotifierProvider<UserProfileNotifier, UserProfile?>(
    UserProfileNotifier.new);

