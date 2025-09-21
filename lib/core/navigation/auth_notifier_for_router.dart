// lib/core/navigation/auth_notifier_for_router.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase_flutter;import 'package:vibana/features/auth/presentation/providers/auth_providers.dart';

class AuthNotifierForRouter extends ChangeNotifier {
  final Ref _ref;
  bool _isLoggedIn = false;
  bool _initialized = false;

  AuthNotifierForRouter(this._ref) {
    print("[AuthNotifierForRouter] Initializing..."); // DEBUG

    final initialUserAsync = _ref.read(currentSupabaseUserProvider);
    // Handle initial state more robustly.
    // The when() method is better for covering all cases of AsyncValue.
    initialUserAsync.when(
      data: (user) {
        _isLoggedIn = user != null;
        _initialized = true;
        print("[AuthNotifierForRouter] Initial state from currentSupabaseUserProvider: isLoggedIn: $_isLoggedIn, initialized: $_initialized"); // DEBUG
        notifyListeners(); // Notify after processing initial state
      },
      loading: () {
        // currentSupabaseUserProvider is loading. We can't determine login state yet.
        // _initialized might remain false until first authStateChanges event or this future completes.
        print("[AuthNotifierForRouter] Initial currentSupabaseUserProvider is loading."); // DEBUG
        // Don't set initialized = true yet if we depend on this for the first loggedIn state.
        // Or, if you want to proceed with a default (e.g., not logged in until confirmed):
        // _isLoggedIn = false;
        // _initialized = true;
        // notifyListeners();
      },
      error: (error, stackTrace) {
        _isLoggedIn = false; // Assume not logged in on error
        _initialized = true;
        print("[AuthNotifierForRouter] Initial currentSupabaseUserProvider ERROR: $error. isLoggedIn: $_isLoggedIn, initialized: $_initialized"); // DEBUG
        notifyListeners();
      },
    );

    // If initialUserAsync is already resolved and not loading (e.g., from cache),
    // the .when() above would have handled it. This extra check might be redundant
    // or could lead to double notifications if not careful.
    // Let's rely on the .when() for initialUserAsync.

    _ref.listen<AsyncValue<supabase_flutter.AuthState>>(
      authStateChangesProvider,
          (previous, next) {
        print("[AuthNotifierForRouter] authStateChangesProvider emitted: hasValue=${next.hasValue}, isLoading=${next.isLoading}, hasError=${next.hasError}"); // DEBUG

        // Use the comprehensive `when` method to handle data, loading, and error states of the AsyncValue
        next.when(
          data: (authState) {
            final sessionUser = authState.session?.user;
            final newIsLoggedIn = sessionUser != null;
            print("[AuthNotifierForRouter] AuthState changed (data). User: ${sessionUser?.id}, newIsLoggedIn: $newIsLoggedIn. Current _isLoggedIn: $_isLoggedIn, _initialized: $_initialized"); // DEBUG

            if (!_initialized) { // If this is the very first meaningful event (e.g. currentSupabaseUserProvider was loading)
              _isLoggedIn = newIsLoggedIn;
              _initialized = true;
              print("[AuthNotifierForRouter] Initialized by authStateChangesProvider. isLoggedIn: $_isLoggedIn. Notifying."); // DEBUG
              notifyListeners();
            } else if (_isLoggedIn != newIsLoggedIn) {
              print("[AuthNotifierForRouter] Login state CHANGED from $_isLoggedIn to $newIsLoggedIn. Notifying listeners."); // DEBUG
              _isLoggedIn = newIsLoggedIn;
              notifyListeners();
            } else {
              print("[AuthNotifierForRouter] Login state SAME ($newIsLoggedIn). No notification needed from this specific change."); // DEBUG
            }
          },
          loading: () {
            // authStateChangesProvider is currently in a loading state.
            // You might not need to do anything here, or could set a specific app state if relevant.
            print("[AuthNotifierForRouter] authStateChangesProvider is loading."); // DEBUG
          },
          error: (error, stackTrace) {
            print("[AuthNotifierForRouter] authStateChangesProvider stream ERROR: $error"); // DEBUG
            // An error in the auth stream likely means user should be treated as logged out.
            if (_isLoggedIn || !_initialized) { // If was logged in, or not even initialized yet
              _isLoggedIn = false;
              _initialized = true; // Mark as initialized even on error to allow redirects
              print("[AuthNotifierForRouter] Error in stream, setting isLoggedIn to false. Notifying."); // DEBUG
              notifyListeners();
            }
          },
        );
      },
    );
  }

  bool get isLoggedIn => _isLoggedIn;
  bool get initialized => _initialized;
}

final authNotifierForRouterProvider = Provider<AuthNotifierForRouter>((ref) {
  return AuthNotifierForRouter(ref);
});

