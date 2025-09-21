// lib/features/businesses/data/repositories/business_repository_impl.dart
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase_flutter;
import 'package:vibana/core/errors/failures.dart'; // Ensure this import is correct
// To get current user for createBusiness, we'll use _supabaseClient.auth.currentUser directly
// import 'package:vibana/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibana/features/businesses/domain/entities/business.dart';
import 'package:vibana/features/businesses/domain/repositories/business_repository.dart';
import 'package:riverpod/riverpod.dart';

// If you don't have a global supabaseClientProvider, you can define it simply here or in a central place.
final supabaseClientProvider = Provider((ref) => supabase_flutter.Supabase.instance.client);


class BusinessRepositoryImpl implements BusinessRepository {
  final supabase_flutter.SupabaseClient _supabaseClient;

  BusinessRepositoryImpl(this._supabaseClient);

  @override
  Future<Either<Failure, List<Business>>> getAllActiveBusinesses({
    int limit = 20,
    int offset = 0,
  }) async {
    debugPrint('[BusinessRepositoryImpl] getAllActiveBusinesses called with limit: $limit, offset: $offset');
    try {
      final response = await _supabaseClient
          .from('businesses')          .select()
          .eq('status', 'active')
          .order('created_at', ascending: false)
          .limit(limit)
          .range(offset, offset + limit - 1);

      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(response);
      final businesses = data.map((map) => Business.fromMap(map)).toList();
      debugPrint('[BusinessRepositoryImpl] Fetched ${businesses.length} active businesses.');
      return Right(businesses);
    } on supabase_flutter.PostgrestException catch (e) {
      debugPrint('[BusinessRepositoryImpl] PostgrestException in getAllActiveBusinesses: ${e.message}');
      return Left(ServerFailure(message: 'Failed to fetch businesses: ${e.message}', statusCode: int.tryParse(e.code ?? '')));
    } catch (e) {
      debugPrint('[BusinessRepositoryImpl] Exception in getAllActiveBusinesses: ${e.toString()}');
      return Left(ServerFailure(message: 'An unexpected error occurred while fetching businesses: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Business>> getBusinessById(String businessId) async {
    debugPrint('[BusinessRepositoryImpl] getBusinessById called for ID: $businessId');
    try {
      final response = await _supabaseClient
          .from('businesses')
          .select()
          .eq('id', businessId)
          .single();

      final business = Business.fromMap(response);
      debugPrint('[BusinessRepositoryImpl] Fetched business: ${business.name}');
      return Right(business);
    } on supabase_flutter.PostgrestException catch (e) {
      if (e.code == 'PGRST116') { // Specific code for "0 rows" from .single()
        debugPrint('[BusinessRepositoryImpl] PostgrestException in getBusinessById (PGRST116): No business found for ID $businessId');
        // Use the new NotFoundFailure or ServerFailure with statusCode
        return const Left(NotFoundFailure(message: 'Business not found.')); // Using specific failure
        // OR: return Left(ServerFailure(message: 'Business not found.', statusCode: 404));
      }
      debugPrint('[BusinessRepositoryImpl] PostgrestException in getBusinessById: ${e.message}');
      return Left(ServerFailure(message: 'Failed to fetch business details: ${e.message}', statusCode: int.tryParse(e.code ?? '')));
    } catch (e) {
      debugPrint('[BusinessRepositoryImpl] Exception in getBusinessById: ${e.toString()}');
      return Left(ServerFailure(message: 'An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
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
  }) async {
    debugPrint('[BusinessRepositoryImpl] createBusiness called for: $name');
    try {
      final currentUser = _supabaseClient.auth.currentUser;
      if (currentUser == null) {
        debugPrint('[BusinessRepositoryImpl] User not authenticated to create business.');
        // Remove 'const' if AuthenticationFailure constructor isn't const or has non-final fields
        // Or ensure AuthenticationFailure can be const (all fields final, const constructor)
        return const Left(AuthenticationFailure(message: 'User not authenticated. Please log in.'));
      }

      final Map<String, dynamic> businessData = {
        'owner_id': currentUser.id,
        'name': name,
        'type': type.toJson(),
        'lat': lat,
        'lng': lng,
        if (slug != null && slug.isNotEmpty) 'slug': slug,
        if (description != null) 'description': description,
        if (address != null) 'address': address,
        if (city != null) 'city': city,
        if (region != null) 'region': region,
        if (country != null) 'country': country,
        'status': 'pending',
      };

      final response = await _supabaseClient
          .from('businesses')
          .insert(businessData)
          .select()
          .single();

      final newBusiness = Business.fromMap(response);
      debugPrint('[BusinessRepositoryImpl] Business created successfully: ${newBusiness.id} - ${newBusiness.name}');
      return Right(newBusiness);

    } on supabase_flutter.PostgrestException catch (e) {
      debugPrint('[BusinessRepositoryImpl] PostgrestException in createBusiness: ${e.message} (Code: ${e.code}, Details: ${e.details})');
      if (e.message.contains('duplicate key value violates unique constraint') && e.details.toString().contains('slug')) {
        return Left(ServerFailure(message: 'This business slug (URL friendly name) is already taken. Please choose another.', statusCode: 409)); // 409 Conflict
      }
      return Left(ServerFailure(message: 'Failed to create business: ${e.message}', statusCode: int.tryParse(e.code ?? '')));
    } catch (e) {
      debugPrint('[BusinessRepositoryImpl] Exception in createBusiness: ${e.toString()}');
      return Left(ServerFailure(message: 'An unexpected error occurred while creating the business: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Business>>> getBusinessesByOwner(String ownerId) async {
    debugPrint('[BusinessRepositoryImpl] getBusinessesByOwner called for owner ID: $ownerId');
    try {
      final response = await _supabaseClient
          .from('businesses')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false);

      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(response);
      final businesses = data.map((map) => Business.fromMap(map)).toList();
      debugPrint('[BusinessRepositoryImpl] Fetched ${businesses.length} businesses for owner $ownerId.');
      return Right(businesses);
    } on supabase_flutter.PostgrestException catch (e) {
      debugPrint('[BusinessRepositoryImpl] PostgrestException in getBusinessesByOwner: ${e.message}');
      return Left(ServerFailure(message: 'Failed to fetch your businesses: ${e.message}', statusCode: int.tryParse(e.code ?? '')));
    } catch (e) {
      debugPrint('[BusinessRepositoryImpl] Exception in getBusinessesByOwner: ${e.toString()}');
      return Left(ServerFailure(message: 'An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Business>> updateBusiness(Business businessToUpdate) async {
    debugPrint('[BusinessRepositoryImpl] updateBusiness called for ID: ${businessToUpdate.id}');
    try {
      final updatePayload = <String, dynamic>{
        'name': businessToUpdate.name,
        'type': businessToUpdate.type.toJson(),
        'lat': businessToUpdate.lat,
        'lng': businessToUpdate.lng,
        if (businessToUpdate.slug != null) 'slug': businessToUpdate.slug,
        if (businessToUpdate.description != null) 'description': businessToUpdate.description,
        if (businessToUpdate.address != null) 'address': businessToUpdate.address,
        if (businessToUpdate.city != null) 'city': businessToUpdate.city,
        if (businessToUpdate.region != null) 'region': businessToUpdate.region,
        if (businessToUpdate.country != null) 'country': businessToUpdate.country,
        if (businessToUpdate.status != null) 'status': businessToUpdate.status,
      };

      final response = await _supabaseClient
          .from('businesses')
          .update(updatePayload)
          .eq('id', businessToUpdate.id)
          .select()
          .single();

      final updatedBusiness = Business.fromMap(response);
      debugPrint('[BusinessRepositoryImpl] Business updated successfully: ${updatedBusiness.name}');
      return Right(updatedBusiness);
    } on supabase_flutter.PostgrestException catch (e) {
      debugPrint('[BusinessRepositoryImpl] PostgrestException in updateBusiness: ${e.message}');
      return Left(ServerFailure(message: 'Failed to update business: ${e.message}', statusCode: int.tryParse(e.code ?? '')));
    } catch (e) {
      debugPrint('[BusinessRepositoryImpl] Exception in updateBusiness: ${e.toString()}');
      return Left(ServerFailure(message: 'An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteBusiness(String businessId) async {
    debugPrint('[BusinessRepositoryImpl] deleteBusiness called for ID: $businessId');
    try {
      await _supabaseClient
          .from('businesses')
          .delete()
          .eq('id', businessId);

      debugPrint('[BusinessRepositoryImpl] Business deleted successfully: $businessId');
      return const Right(unit); // unit is from fpdart, make sure it's imported
    } on supabase_flutter.PostgrestException catch (e) {
      debugPrint('[BusinessRepositoryImpl] PostgrestException in deleteBusiness: ${e.message}');
      return Left(ServerFailure(message: 'Failed to delete business: ${e.message}', statusCode: int.tryParse(e.code ?? '')));
    } catch (e) {
      debugPrint('[BusinessRepositoryImpl] Exception in deleteBusiness: ${e.toString()}');
      return Left(ServerFailure(message: 'An unexpected error occurred: ${e.toString()}'));
    }
  }
}

// Provider for the BusinessRepository implementation
final businessRepositoryProvider = Provider<BusinessRepository>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return BusinessRepositoryImpl(supabaseClient);
});
