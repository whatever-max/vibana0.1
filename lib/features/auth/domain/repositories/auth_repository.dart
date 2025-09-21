// lib/features/auth/domain/repositories/auth_repository.dart
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase_flutter;
import 'package:vibana/core/errors/failures.dart';
import 'package:vibana/features/auth/domain/entities/user_profile.dart';

abstract class AuthRepository {
  // vv इंश्योर THIS LINE IS NON-NULLABLE vv
  Stream<supabase_flutter.AuthState> get authStateChanges;

  Future<Either<Failure, supabase_flutter.User>> signUpWithEmailPassword({
    required String email,
    required String password,
    String? fullName,
  });

  Future<Either<Failure, supabase_flutter.User>> signInWithEmailPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> signOut();

  Future<Either<Failure, supabase_flutter.User?>> getCurrentSupabaseUser();

  Future<Either<Failure, UserProfile?>> getCurrentUserProfile();

  Future<Either<Failure, Unit>> sendPasswordResetEmail({
    required String email,
  });

  Future<Either<Failure, UserProfile>> updateUserProfile({
    required String userId,
    String? fullName,
    String? avatarUrl,
    String? bio,
  });
}
