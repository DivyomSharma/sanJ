// ============================================================
// FILE: lib/features/detail/ui/detail_screen.dart
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/core/router/app_router.dart';
import 'package:sanj/core/theme/app_theme.dart';
import 'package:sanj/features/home/providers/home_providers.dart';
import 'package:sanj/features/home/ui/widgets/horizontal_row.dart';
import 'package:sanj/shared/widgets/focusable_wrapper.dart';

/// Movie detail screen with backdrop, metadata, and related content.
class DetailScreen extends ConsumerWidget {
  const DetailScreen({required this.movieId, super.key});

  final int movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(movieDetailProvider(movieId));
    final isTv = MediaQuery.sizeOf(context).width >= AppConstants.tvBreakpoint;

    return Scaffold(
      body: detailAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.accent),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppTheme.accent, size: 48),
              const SizedBox(height: 16),
              Text('Failed to load', style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
        data: (movie) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Backdrop ──────────────────────────────────
              _DetailBackdrop(
                backdropPath: movie.backdropPath,
                isTv: isTv,
              ),
              // ── Content ───────────────────────────────────
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTv ? 48.0 : 20.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      movie.title,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    _MetadataRow(
                      rating: movie.voteAverage,
                      releaseDate: movie.releaseDate,
                    ),
                    const SizedBox(height: 16),
                    _ActionRow(movieId: movie.id),
                    const SizedBox(height: 20),
                    Text(
                      movie.overview,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              // ── Similar Movies ────────────────────────────
              _SimilarSection(movieId: movieId, ref: ref, isTv: isTv),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailBackdrop extends StatelessWidget {
  const _DetailBackdrop({required this.backdropPath, required this.isTv});

  final String backdropPath;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final height = isTv ? 500.0 : 300.0;

    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: height,
          child: backdropPath.isEmpty
              ? Container(color: AppTheme.surface)
              : CachedNetworkImage(
                  imageUrl: AppConstants.backdropUrl(backdropPath),
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Shimmer.fromColors(
                    baseColor: AppTheme.shimmerBase,
                    highlightColor: AppTheme.shimmerHighlight,
                    child: Container(color: AppTheme.shimmerBase),
                  ),
                  errorWidget: (_, __, ___) =>
                      Container(color: AppTheme.surface),
                ),
        ),
        // Gradient fade to background
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 120,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, AppTheme.background],
              ),
            ),
          ),
        ),
        // Back button
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8,
          left: 8,
          child: FocusableWrapper(
            autoFocus: true,
            onTap: () => context.pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.overlay,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.rating, required this.releaseDate});

  final double rating;
  final String releaseDate;

  @override
  Widget build(BuildContext context) {
    final year = releaseDate.length >= 4 ? releaseDate.substring(0, 4) : '';

    return Row(
      children: [
        const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (year.isNotEmpty) ...[
          const SizedBox(width: 16),
          Text(year, style: const TextStyle(color: AppTheme.textSecondary)),
        ],
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.movieId});

  final int movieId;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FocusableWrapper(
          onTap: () => context.push(RoutePaths.playerPath(movieId)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.accent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow, color: AppTheme.textPrimary),
                SizedBox(width: 8),
                Text(
                  'Play',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SimilarSection extends StatelessWidget {
  const _SimilarSection({
    required this.movieId,
    required this.ref,
    required this.isTv,
  });

  final int movieId;
  final WidgetRef ref;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final similarAsync = ref.watch(similarMoviesProvider(movieId));

    return similarAsync.when(
      loading: () => const ShimmerRow(title: 'More Like This'),
      error: (_, __) => const SizedBox.shrink(),
      data: (movies) {
        if (movies.isEmpty) return const SizedBox.shrink();
        return HorizontalRow(
          title: 'More Like This',
          movies: movies,
          isTv: isTv,
        );
      },
    );
  }
}
