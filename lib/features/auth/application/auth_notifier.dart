// lib/features/auth/application/auth_notifier.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Corrected relative import for AuthRepository
import '../domain/repositories/auth_repository.dart';
// The specific authRepositoryProvider will be defined in presentation/providers
// and this Notifier will access it via ref.read(authRepositoryProvider).
// We need to import the provider definition itself if we want to type the ref.read,
// or just trust it will be available. For better type safety, we'll import it.
import '../presentation/providers/auth_providers.dart'; // To access authRepositoryProvider type

// This enum is used for the state of this Notifier.
enum AuthProcessState { initial, loading, success, error }

class AuthNotifier extends Notifier<AuthProcessState> {
  String? errorMessage;

  // The build method is called when the provider is first read.
  // It should return the initial state.
  @override
  AuthProcessState build() {
    // Dependencies like AuthRepository are typically accessed within methods using ref.read
    // or ref.watch if the Notifier needs to react to changes in other providers.
    // For actions, ref.read is common.
    return AuthProcessState.initial;
  }

  // Helper method to get the repository instance.
  // authRepositoryProvider needs to be defined in presentation/providers/auth_providers.dart
  AuthRepository get _authRepository => ref.read(authRepositoryProvider);

  Future<bool> signUp(String email, String password, {String? fullName}) async {
    state = AuthProcessState.loading;
    errorMessage = null;

    final result = await _authRepository.signUpWithEmailPassword(
      email: email,
      password: password,
      fullName: fullName,
    );

    return result.fold((failure) {
      errorMessage = failure.message;
      state = AuthProcessState.error;
      return false;
    }, (user) {
      state = AuthProcessState.success;
      // Potentially trigger user profile loading here if needed immediately after signup
      // ref.read(userProfileProvider.notifier).refreshProfile();
      return true;
    });
  }

  Future<bool> signIn(String email, String password) async {
    state = AuthProcessState.loading;
    errorMessage = null;

    final result =
    await _authRepository.signInWithEmailPassword(email: email, password: password);

    return result.fold((failure) {
      errorMessage = failure.message;
      state = AuthProcessState.error;
      return false;
    }, (user) {
      state = AuthProcessState.success;
      // Trigger user profile loading
      // ref.read(userProfileProvider.notifier).refreshProfile();
      return true;
    });
  }

  Future<void> signOut() async {
    state = AuthProcessState.loading;
    await _authRepository.signOut();
    // ref.read(userProfileProvider.notifier).clearProfile(); // Clear profile on sign out
    state = AuthProcessState.initial;
  }

  Future<bool> sendPasswordReset(String email) async {
    state = AuthProcessState.loading;
    errorMessage = null;

    final result = await _authRepository.sendPasswordResetEmail(email: email);

    return result.fold((failure) {
      errorMessage = failure.message;
      state = AuthProcessState.error;
      return false;
    }, (_) {
      state = AuthProcessState.success;
      return true;
    });
  }

  void resetState() { // Useful if you want to manually reset from UI without a full rebuild
    state = AuthProcessState.initial;
    errorMessage = null;
  }
}
