// ============================================================
// FILE: lib/features/home/ui/home_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/core/router/app_router.dart';
import 'package:sanj/core/theme/app_theme.dart';
import 'package:sanj/features/home/providers/home_providers.dart';
import 'package:sanj/features/home/ui/widgets/hero_banner.dart';
import 'package:sanj/features/home/ui/widgets/horizontal_row.dart';

/// Main home screen — hero banner + 3 content rows.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTv = MediaQuery.sizeOf(context).width >= AppConstants.tvBreakpoint;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _HomeAppBar(isTv: isTv),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeroSection(ref: ref, isTv: isTv),
            const SizedBox(height: 8),
            _ContentRow(
              ref: ref,
              title: 'Trending This Week',
              provider: trendingMoviesProvider,
              isTv: isTv,
            ),
            _ContentRow(
              ref: ref,
              title: 'Popular',
              provider: popularMoviesProvider,
              isTv: isTv,
            ),
            _ContentRow(
              ref: ref,
              title: 'Top Rated',
              provider: topRatedMoviesProvider,
              isTv: isTv,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _HomeAppBar({required this.isTv});

  final bool isTv;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text(AppConstants.appName),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: AppTheme.textPrimary),
          onPressed: () => context.push(RoutePaths.search),
          tooltip: 'Search',
        ),
        SizedBox(width: isTv ? 32 : 8),
      ],
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.ref, required this.isTv});

  final WidgetRef ref;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final trendingAsync = ref.watch(trendingMoviesProvider);

    return trendingAsync.when(
      loading: () => SizedBox(
        height: isTv
            ? AppConstants.tvHeroBannerHeight
            : AppConstants.heroBannerHeight,
        child: const Center(
          child: CircularProgressIndicator(color: AppTheme.accent),
        ),
      ),
      error: (error, _) => SizedBox(
        height: AppConstants.heroBannerHeight,
        child: Center(
          child: Text(
            'Failed to load banner',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
      data: (movies) {
        if (movies.isEmpty) return const SizedBox.shrink();
        return HeroBanner(movie: movies.first, isTv: isTv);
      },
    );
  }
}

class _ContentRow extends StatelessWidget {
  const _ContentRow({
    required this.ref,
    required this.title,
    required this.provider,
    required this.isTv,
  });

  final WidgetRef ref;
  final String title;
  final FutureProvider provider;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(provider);

    return asyncData.when(
      loading: () => ShimmerRow(title: title),
      error: (_, __) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          '$title — failed to load',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      data: (movies) {
        final movieList = movies as List;
        if (movieList.isEmpty) return const SizedBox.shrink();
        return HorizontalRow(
          title: title,
          movies: movieList.cast(),
          isTv: isTv,
        );
      },
    );
  }
}
