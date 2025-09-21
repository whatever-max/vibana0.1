// lib/features/businesses/presentation/providers/business_providers.dart
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibana/core/errors/failures.dart'; // For Failure type
import 'package:vibana/features/businesses/domain/entities/business.dart';
import 'package:vibana/features/businesses/domain/repositories/business_repository.dart';
import 'package:vibana/features/businesses/data/repositories/business_repository_impl.dart';
// We will need Listing entity and repository soon for BusinessDetails
// import 'package:vibana/features/listings/domain/entities/listing.dart';
// import 'package:vibana/features/listings/data/repositories/listing_repository_impl.dart';

// --- Provider for fetching all active businesses (with pagination) ---

// Define a class to hold the paginated state
class PaginatedBusinessesState {
  final List<Business> businesses;
  final bool hasMoreData;

  PaginatedBusinessesState({this.businesses = const [], this.hasMoreData = true});

  PaginatedBusinessesState copyWith({
    List<Business>? businesses,
    bool? hasMoreData,
  }) {
    return PaginatedBusinessesState(
      businesses: businesses ?? this.businesses,
      hasMoreData: hasMoreData ?? this.hasMoreData,
    );
  }
}

class AllBusinessesNotifier extends AsyncNotifier<PaginatedBusinessesState> {
  int _currentPage = 0;
  final int _limit = 20; // Number of items per page

  @override
  Future<PaginatedBusinessesState> build() async {
    // print("[AllBusinessesNotifier] Build called. Fetching initial businesses.");
    _currentPage = 0; // Ensure page is reset for initial build or full refresh
    return await _fetchPage(_currentPage);
  }

  Future<PaginatedBusinessesState> _fetchPage(int page) async {
    final businessRepository = ref.watch(businessRepositoryProvider);
    final offset = page * _limit;

    // print("[AllBusinessesNotifier] Fetching page $page (offset $offset, limit $_limit)");
    final result = await businessRepository.getAllActiveBusinesses(
      limit: _limit,
      offset: offset,
    );

    return result.fold(
          (failure) {
        // print("[AllBusinessesNotifier] Error fetching page $page: ${failure.message}");
        throw failure; // Propagate the failure, AsyncNotifier handles it by setting state to AsyncError
      },
          (newBusinesses) {
        // print("[AllBusinessesNotifier] Fetched ${newBusinesses.length} businesses for page $page.");
        final hasMore = newBusinesses.length == _limit;
        return PaginatedBusinessesState(
          businesses: newBusinesses,
          hasMoreData: hasMore,
        );
      },
    );
  }

  Future<void> loadInitialBusinesses() async {
    _currentPage = 0;
    state = const AsyncValue.loading();
    try {
      final initialData = await _fetchPage(0);
      state = AsyncValue.data(initialData);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> fetchMoreBusinesses() async {
    final currentAsyncData = state.asData;
    final currentData = currentAsyncData?.value;

    if (state.isLoading || currentData == null || !currentData.hasMoreData) {
      // print("[AllBusinessesNotifier] Skipping fetchMoreBusinesses: isLoading=${state.isLoading}, currentDataNull=${currentData == null}, hasMoreData=${currentData?.hasMoreData}");
      return;
    }

    _currentPage++;

    try {
      final nextPageData = await _fetchPage(_currentPage);

      final updatedBusinesses = [
        ...(currentData.businesses),
        ...nextPageData.businesses,
      ];

      state = AsyncValue.data(
        PaginatedBusinessesState(
          businesses: updatedBusinesses,
          hasMoreData: nextPageData.hasMoreData,
        ),
      );
    } catch (e, st) {
      _currentPage--;
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    _currentPage = 0;
    state = const AsyncValue.loading();
    try {
      final refreshedData = await _fetchPage(0);
      state = AsyncValue.data(refreshedData);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final allBusinessesNotifierProvider =
AsyncNotifierProvider<AllBusinessesNotifier, PaginatedBusinessesState>(() {
  return AllBusinessesNotifier();
});

// --- Provider for fetching a single business by its ID ---
final businessByIdProvider = FutureProvider.family<Business?, String>((ref, businessId) async {
  if (businessId.isEmpty) {
    return null;
  }
  final businessRepository = ref.watch(businessRepositoryProvider);
  final result = await businessRepository.getBusinessById(businessId);
  return result.fold(
        (failure) {
      throw failure;
    },
        (business) => business,
  );
});

/*
// --- Placeholder for Listings by Business ID ---
import 'package:vibana/features/listings/domain/entities/listing.dart';
import 'package:vibana/features/listings/data/repositories/listing_repository_impl.dart';

final listingsByBusinessProvider =
    FutureProvider.family<List<Listing>?, String>((ref, businessId) async {
  if (businessId.isEmpty) return null;

  final listingRepository = ref.watch(listingRepositoryProvider);
  final result = await listingRepository.getListingsByBusinessId(businessId: businessId);
  return result.fold(
    (failure) {
      print("[listingsByBusinessProvider] Error fetching listings for business $businessId: ${failure.message}");
      throw failure;
    },
    (listings) => listings,
  );
});
*/
