// lib/features/businesses/presentation/screens/businesses_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibana/core/errors/failures.dart';
import 'package:vibana/features/businesses/domain/entities/business.dart';
import 'package:vibana/features/businesses/presentation/providers/business_providers.dart';

class BusinessesScreen extends ConsumerStatefulWidget {
  const BusinessesScreen({super.key});

  @override
  ConsumerState<BusinessesScreen> createState() => _BusinessesScreenState();
}

class _BusinessesScreenState extends ConsumerState<BusinessesScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels < _scrollController.position.maxScrollExtent - 200) {
      return;
    }

    final businessesAsync = ref.read(allBusinessesNotifierProvider);
    // Use .asData to safely access the value if the state is AsyncData
    final paginatedState = businessesAsync.asData?.value;
    if (paginatedState != null && paginatedState.hasMoreData && !businessesAsync.isLoading) {
      ref.read(allBusinessesNotifierProvider.notifier).fetchMoreBusinesses();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshBusinesses() async {
    await ref.read(allBusinessesNotifierProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final businessesAsyncValue = ref.watch(allBusinessesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Businesses'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshBusinesses,
        child: businessesAsyncValue.when(
          data: (paginatedState) {
            final businesses = paginatedState.businesses;

            if (businesses.isEmpty && !paginatedState.hasMoreData && !businessesAsyncValue.isLoading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('No businesses found at the moment.'),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _refreshBusinesses,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              controller: _scrollController,
              itemCount: businesses.length + (paginatedState.hasMoreData ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == businesses.length && paginatedState.hasMoreData) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (index >= businesses.length) {
                  return const SizedBox.shrink();
                }
                final business = businesses[index];
                return BusinessListItem(business: business);
              },
            );
          },
          loading: () {
            return const Center(child: CircularProgressIndicator());
          },
          error: (error, stackTrace) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error loading businesses: ${error is Failure ? error.message : error.toString()}'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _refreshBusinesses,
                    child: const Text('Retry'),
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class BusinessListItem extends StatelessWidget {
  final Business business;
  const BusinessListItem({super.key, required this.business});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: ListTile(
        title: Text(business.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Type: ${business.type.name}', style: Theme.of(context).textTheme.bodySmall),
            if (business.city != null && business.city!.isNotEmpty)
              Text('City: ${business.city}', style: Theme.of(context).textTheme.bodySmall),
            if (business.description != null && business.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  business.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
        isThreeLine: (business.description != null && business.description!.isNotEmpty) && (business.city != null && business.city!.isNotEmpty),
        onTap: () {
          print('Tapped on business: ${business.name} (ID: ${business.id})');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Tapped on ${business.name}. Details page not yet implemented.')),
          );
        },
      ),
    );
  }
}
