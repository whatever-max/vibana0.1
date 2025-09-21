// lib/features/stays/presentation/screens/category_listings_screen.dart
import 'package:flutter/material.dart';

class CategoryListingsScreen extends StatelessWidget {
  final String categoryName;

  const CategoryListingsScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$categoryName Listings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Text('Listings for Category: $categoryName - Coming Soon!'),
      ),
    );
  }
}