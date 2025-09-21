// lib/features/home/presentation/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Core & Theme
import 'package:vibana/core/theme/vibana_theme.dart';

// Auth related (for profile and logout)
import 'package:vibana/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibana/features/auth/domain/entities/user_profile.dart';

// Import placeholder screens we will navigate to
import 'package:vibana/features/profile/presentation/screens/profile_screen.dart'; // Placeholder
import 'package:vibana/features/stays/presentation/screens/listing_detail_screen.dart'; // Placeholder for Stays
import 'package:vibana/features/events/presentation/screens/event_detail_screen.dart'; // Placeholder for Events
import 'package:vibana/features/search/presentation/screens/search_screen.dart'; // Placeholder
import 'package:vibana/features/stays/presentation/screens/category_listings_screen.dart'; // Placeholder

// ---> IMPORT for BusinessesScreen <---
import 'package:vibana/features/businesses/presentation/screens/businesses_screen.dart';
// If BusinessesScreen will take a filter, you might need BusinessType enum
// import 'package:vibana/features/businesses/domain/entities/business.dart';


class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileState = ref.watch(userProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    // print("[HomeScreen] Building. UserProfileState: hasValue=${userProfileState.hasValue}, isLoading=${userProfileState.isLoading}, hasError=${userProfileState.hasError}");

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Vibana',
          style: textTheme.headlineSmall?.copyWith(color: VibanaColors.primary),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: VibanaColors.primary, size: 28),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: VibanaColors.primary),
            onPressed: () async {
              // print("[HomeScreen] Logout button pressed.");
              await ref.read(authNotifierProvider.notifier).signOut();
              // AuthGate will handle navigation
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // print("[HomeScreen] Refresh triggered.");
            ref.invalidate(userProfileProvider); // Invalidate to re-fetch/re-evaluate
            await ref.read(userProfileProvider.notifier).refreshProfile(); // Explicit refresh if supported
          },
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: <Widget>[
              // --- User Welcome Section ---
              userProfileState.when(
                data: (UserProfile? userProfile) {
                  // print("[HomeScreen] UserProfile data: ${userProfile?.fullName}");
                  if (userProfile != null) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${userProfile.fullName ?? 'Vibana User'}!',
                          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Let's find your next vibe...",
                          style: textTheme.titleMedium?.copyWith(color: Colors.grey.shade700),
                        ),
                      ],
                    );
                  }
                  return const Text('Welcome to Vibana! Profile loading or not found.');
                },
                loading: () => const Center(child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(color: VibanaColors.primary),
                )),
                error: (error, stack) => Center(child: Text('Could not load profile: ${error.toString()}')),
              ),
              const SizedBox(height: 24),

              // --- Search Bar ---
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const SearchScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                      color: Theme.of(context).inputDecorationTheme.fillColor?.withAlpha(128) ?? VibanaColors.surfaceLight.withAlpha(128),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300, width: 0.5)
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.grey.shade600),
                      const SizedBox(width: 12),
                      Text('Search for places, events...', style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- Categories Section (MODIFIED) ---
              _buildSectionTitle(context, 'Categories'),
              SizedBox(
                height: 120, // Adjust height as needed
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    CategoryPlaceholderCard(
                      title: 'Places to Stay',
                      icon: Icons.hotel_outlined,
                      color: Colors.blueAccent,
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => const BusinessesScreen(),
                        ));
                      },
                    ),
                    CategoryPlaceholderCard(
                        title: 'Restaurants',
                        icon: Icons.restaurant_outlined,
                        color: Colors.orangeAccent,
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const CategoryListingsScreen(categoryName: 'Restaurants')));
                        }),
                    CategoryPlaceholderCard(
                        title: 'Nightlife',
                        icon: Icons.nightlife_outlined,
                        color: Colors.purpleAccent,
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const CategoryListingsScreen(categoryName: 'Clubs')));
                        }),
                    CategoryPlaceholderCard(
                        title: 'Fun Activities',
                        icon: Icons.attractions_outlined,
                        color: Colors.tealAccent,
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const CategoryListingsScreen(categoryName: 'Activities')));
                        }),
                    CategoryPlaceholderCard(
                        title: 'Explore All',
                        icon: Icons.explore_outlined,
                        color: VibanaColors.primary.withOpacity(0.7),
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => const BusinessesScreen(),
                          ));
                        }),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // --- "Explore All Businesses" Button (NEW) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.travel_explore_outlined),
                  label: const Text('Explore All Businesses & Services'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VibanaColors.primary.withAlpha(230),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const BusinessesScreen(),
                    ));
                  },
                ),
              ),
              const SizedBox(height: 24),

              // --- Featured Stays ---
              _buildSectionTitle(context, 'Featured Stays'),
              ListingPlaceholderCard(
                  listingId: 'stay_villa123',
                  title: 'Serene Beach Villa',
                  location: 'Nungwi, Zanzibar',
                  imageUrl: 'https://images.unsplash.com/photo-1582719508461-905c673771fd?ixlib=rb-4.0.3&ixid=MnwxMjA3fDB8MHxzZWFyY2h8Mnx8dmlsbGF8ZW58MHx8MHx8&auto=format&fit=crop&w=500&q=60',
                  pricePerNight: 'TZS 250,000',
                  rating: 4.8,
                  onTap: (id) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => ListingDetailScreen(listingId: id)));
                  }
              ),
              ListingPlaceholderCard(
                  listingId: 'stay_hotel456',
                  title: 'City Center Boutique Hotel',
                  location: 'Dar es Salaam',
                  imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?ixlib=rb-4.0.3&ixid=MnwxMjA3fDB8MHxzZWFyY2h8NHx8aG90ZWx8ZW58MHx8MHx8&auto=format&fit=crop&w=500&q=60',
                  pricePerNight: 'TZS 180,000',
                  rating: 4.5,
                  onTap: (id) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => ListingDetailScreen(listingId: id)));
                  }
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => const CategoryListingsScreen(categoryName: 'All Stays')));
                  },
                  child: const Text('View All Stays ->', style: TextStyle(color: VibanaColors.primary)),
                ),
              ),
              const SizedBox(height: 24),

              // --- Upcoming Events ---
              _buildSectionTitle(context, 'Upcoming Events'),
              ListingPlaceholderCard(
                  listingId: 'event_festival789',
                  isEvent: true,
                  title: 'Vibes Festival',
                  location: 'Coco Beach - 25th Dec',
                  imageUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?ixlib=rb-4.0.3&ixid=MnwxMjA3fDB8MHxzZWFyY2h8MTV8fGZlc3RpdmFsfGVufDB8fDB8fA%3D%3D&auto=format&fit=crop&w=500&q=60',
                  pricePerNight: 'Tickets from TZS 50,000',
                  rating: 4.9,
                  onTap: (id) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => EventDetailScreen(eventId: id)));
                  }
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('View all events coming soon!')));
                  },
                  child: const Text('View All Events ->', style: TextStyle(color: VibanaColors.primary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

// --- CategoryPlaceholderCard Widget ---
class CategoryPlaceholderCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const CategoryPlaceholderCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.5), width: 0.8)
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// --- ListingPlaceholderCard Widget ---
class ListingPlaceholderCard extends StatelessWidget {
  final String listingId;
  final String title;
  final String location;
  final String imageUrl;
  final String pricePerNight;
  final double rating;
  final Function(String id) onTap;
  final bool isEvent;

  const ListingPlaceholderCard({
    super.key,
    required this.listingId,
    required this.title,
    required this.location,
    required this.imageUrl,
    required this.pricePerNight,
    required this.rating,
    required this.onTap,
    this.isEvent = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => onTap(listingId),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: Colors.grey.shade200, child: Center(child: Icon(Icons.broken_image_outlined, size: 50, color: Colors.grey.shade400))),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                          : null,
                      color: VibanaColors.primary,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: textTheme.bodySmall?.color?.withOpacity(0.7)),
                      const SizedBox(width: 4),
                      Expanded(child: Text(location, style: textTheme.bodyMedium?.copyWith(color: textTheme.bodySmall?.color?.withOpacity(0.9)),  maxLines: 1, overflow: TextOverflow.ellipsis,)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(pricePerNight, style: textTheme.bodyLarge?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold)),
                      if (!isEvent && rating > 0)
                        Row(
                          children: [
                            Icon(Icons.star, color: VibanaColors.secondary, size: 18),
                            Text(' $rating', style: textTheme.bodyMedium),
                          ],
                        )
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
