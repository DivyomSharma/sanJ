// ============================================================
// FILE: lib/features/search/ui/search_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/core/router/app_router.dart';
import 'package:sanj/core/theme/app_theme.dart';
import 'package:sanj/features/home/ui/widgets/movie_card.dart';
import 'package:sanj/features/search/providers/search_provider.dart';
import 'package:sanj/shared/widgets/focusable_wrapper.dart';

/// Search screen with text field and results grid.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTv = MediaQuery.sizeOf(context).width >= AppConstants.tvBreakpoint;
    final resultsAsync = ref.watch(searchResultsProvider);
    final padding = isTv ? 48.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        leading: FocusableWrapper(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
        ),
        title: const Text('Search'),
      ),
      body: Column(
        children: [
          // ── Search field ──────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 12),
            child: TextField(
              controller: _controller,
              autofocus: !isTv,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Search movies…',
                prefixIcon:
                    Icon(Icons.search, color: AppTheme.textSecondary),
              ),
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).state = value;
              },
            ),
          ),
          // ── Results ───────────────────────────────────
          Expanded(
            child: resultsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.accent),
              ),
              error: (_, __) => const Center(
                child: Text(
                  'Search failed',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
              data: (movies) {
                if (movies.isEmpty) {
                  return _EmptyState(
                    query: ref.watch(searchQueryProvider),
                  );
                }
                return _ResultsGrid(
                  movies: movies,
                  isTv: isTv,
                  padding: padding,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    if (query.trim().isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, color: AppTheme.textSecondary, size: 64),
            SizedBox(height: 16),
            Text(
              'Search for movies',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Text(
        'No results for "$query"',
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 16),
      ),
    );
  }
}

class _ResultsGrid extends ConsumerWidget {
  const _ResultsGrid({
    required this.movies,
    required this.isTv,
    required this.padding,
  });

  final List movies;
  final bool isTv;
  final double padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossAxisCount = isTv ? 6 : 3;
    const cardRatio = AppConstants.cardWidth / AppConstants.cardHeight;

    return GridView.builder(
      padding: EdgeInsets.all(padding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: cardRatio,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MovieCard(
          movie: movie,
          isTv: isTv,
          autoFocus: index == 0,
          onTap: () => context.push(RoutePaths.detailPath(movie.id)),
        );
      },
    );
  }
}
