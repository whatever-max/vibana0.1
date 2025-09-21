// lib/features/businesses/domain/repositories/business_repository.dart
import 'package:fpdart/fpdart.dart';
import 'package:vibana/core/errors/failures.dart';
import 'package:vibana/features/businesses/domain/entities/business.dart';

abstract class BusinessRepository {
  // Method to get a list of all active businesses (e.g., for discovery)
  // We can add pagination parameters later if needed.
  Future<Either<Failure, List<Business>>> getAllActiveBusinesses({
    int limit = 20, // Default limit
    int offset = 0,   // Default offset for pagination
  });

  // Method to get a specific business by its ID
  Future<Either<Failure, Business>> getBusinessById(String businessId);

  // --- Methods below are more for Business Owner App or Admin,
  // --- but good to define if the interface is shared or for future use.
  // --- We might not implement all of them immediately for the customer app MVP.

  // Method for a user to create a new business
  // The 'business' object passed here would not have 'id' or 'createdAt'
  // The 'ownerId' would be set by the repository implementation using the current auth user.
  Future<Either<Failure, Business>> createBusiness({
    required String name,
    required BusinessType type,
    required double lat,
    required double lng,
    String? slug,
    String? description,
    String? address,
    String? city,
    String? region,
    String? country,
    // ownerId will be derived from the authenticated user
  });

  // Method to get all businesses owned by a specific user
  Future<Either<Failure, List<Business>>> getBusinessesByOwner(String ownerId);

  // Method to update an existing business
  // The 'businessToUpdate' would contain the business 'id' and the fields to change.
  Future<Either<Failure, Business>> updateBusiness(Business businessToUpdate);

  // Method to delete a business (typically by owner or admin)
  Future<Either<Failure, Unit>> deleteBusiness(String businessId);
}
