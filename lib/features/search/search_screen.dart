import 'package:flutter/material.dart';
import '../../core/constants/app_spacing.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [
            SearchBar(
              hintText: 'Search stocks, mutual funds...',
              leading: const Icon(Icons.search),
              padding: WidgetStateProperty.all(
                const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
            AppSpacing.vL,
            const Expanded(
              child: Center(
                child: Text('Search for your favorite stocks'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
