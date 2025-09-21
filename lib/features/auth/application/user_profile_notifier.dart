// lib/features/auth/application/user_profile_notifier.dart
import 'dart:async';
import 'package:flutter/foundation.dart'; // For debugPrint
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase_flutter;
import 'package:vibana/core/errors/failures.dart';
import 'package:vibana/features/auth/domain/entities/user_profile.dart';
import 'package:vibana/features/auth/domain/repositories/auth_repository.dart';
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart';

class UserProfileNotifier extends AsyncNotifier<UserProfile?> {
  AuthRepository get _authRepository => ref.read(authRepositoryProvider);

  @override
  Future<UserProfile?> build() async {
    debugPrint("[UserProfileNotifier] Build method called.");

    ref.listen<AsyncValue<supabase_flutter.AuthState>>(
      authStateChangesProvider,
          (previous, next) {
        debugPrint("[UserProfileNotifier] authStateChangesProvider listener triggered. Prev: ${previous?.hasValue}, Next: ${next.hasValue}");
        next.whenData((authState) {
          final supabaseUser = authState.session?.user;
          if (supabaseUser != null) {
            debugPrint("[UserProfileNotifier] AuthState changed: User ${supabaseUser.id} is present. Fetching/refreshing profile.");
            _fetchProfileAndUpdateState();
          } else {
            debugPrint("[UserProfileNotifier] AuthState changed: User is null. Clearing profile.");
            state = const AsyncData(null);
          }
        });
      },
    );

    final initialSupabaseUser = await ref.watch(currentSupabaseUserProvider.future);
    if (initialSupabaseUser == null) {
      debugPrint("[UserProfileNotifier] Initial build: No Supabase user. Profile is null.");
      return null;
    }

    debugPrint("[UserProfileNotifier] Initial build: User ${initialSupabaseUser.id} present. Fetching initial profile.");
    return _fetchProfile(); // Helper for fetching logic
  }

  Future<UserProfile?> _fetchProfile() async { // Helper method
    final result = await _authRepository.getCurrentUserProfile();
    return result.fold(
          (failure) {
        debugPrint("[UserProfileNotifier] _fetchProfile: FAILED to fetch profile: ${failure.message}");
        throw failure; // Propagate error to AsyncNotifier state
      },
          (profile) {
        debugPrint("[UserProfileNotifier] _fetchProfile: SUCCEEDED. Profile fetched: ${profile?.id}, Name: ${profile?.fullName}");
        return profile;
      },
    );
  }


  Future<void> _fetchProfileAndUpdateState() async {
    final currentUser = await ref.read(currentSupabaseUserProvider.future);
    if (currentUser == null) {
      debugPrint("[UserProfileNotifier] _fetchProfileAndUpdateState: No current Supabase user. Setting profile state to null.");
      state = const AsyncData(null);
      return;
    }

    debugPrint("[UserProfileNotifier] _fetchProfileAndUpdateState: User ${currentUser.id} present. Setting state to loading and fetching profile.");
    state = const AsyncLoading();
    final profile = await _fetchProfile(); // Use helper
    state = AsyncData(profile);
    debugPrint("[UserProfileNotifier] _fetchProfileAndUpdateState: Profile state updated. Profile ID: ${profile?.id}, Name: ${profile?.fullName}");
  }

  Future<void> refreshProfile() async {
    debugPrint("[UserProfileNotifier] refreshProfile called.");
    await _fetchProfileAndUpdateState();
  }

  void clearProfile() {
    debugPrint("[UserProfileNotifier] clearProfile called.");
    state = const AsyncData(null);
  }

  // ... (updateProfileData method remains the same) ...
  Future<bool> updateProfileData({
    String? fullName,
    String? avatarUrl,
    String? bio,
  }) async {
    final UserProfile? previousProfile = state.asData?.value;
    debugPrint("[UserProfileNotifier] updateProfileData called for profile ID: ${previousProfile?.id}");

    if (previousProfile == null || previousProfile.id.isEmpty) {
      final error = GeneralFailure(message: 'Cannot update: No current profile or profile ID is missing.');
      debugPrint("[UserProfileNotifier] updateProfileData error: ${error.message}");
      state = AsyncError(error, StackTrace.current);
      return false;
    }

    state = const AsyncLoading();

    final result = await _authRepository.updateUserProfile(
      userId: previousProfile.id,
      fullName: fullName,
      avatarUrl: avatarUrl,
      bio: bio,
    );

    return result.fold(
          (failure) {
        debugPrint("[UserProfileNotifier] updateProfileData FAILED: ${failure.message}");
        state = AsyncError(failure, StackTrace.current);
        return false;
      },
          (updatedProfile) {
        debugPrint("[UserProfileNotifier] updateProfileData SUCCEEDED. Updated profile: ${updatedProfile.fullName}");
        state = AsyncData(updatedProfile);
        return true;
      },
    );
  }
}

