// lib/features/stays/presentation/screens/listing_detail_screen.dart
import 'package:flutter/material.dart';

class ListingDetailScreen extends StatelessWidget {
  final String listingId;

  const ListingDetailScreen({super.key, required this.listingId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Stay ID: $listingId'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Text('Details for Stay ID: $listingId - Coming Soon!'),
      ),
    );
  }
}

