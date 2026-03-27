// ============================================================
// FILE: lib/features/home/ui/widgets/hero_banner.dart
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/core/router/app_router.dart';
import 'package:sanj/core/theme/app_theme.dart';
import 'package:sanj/features/home/models/movie.dart';
import 'package:sanj/shared/widgets/focusable_wrapper.dart';

/// Full-width hero banner with gradient overlay and CTAs.
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    required this.movie,
    super.key,
    this.isTv = false,
  });

  final Movie movie;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final height =
        isTv ? AppConstants.tvHeroBannerHeight : AppConstants.heroBannerHeight;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _BackdropImage(backdropPath: movie.backdropPath),
          const _GradientOverlay(),
          _ContentOverlay(movie: movie, isTv: isTv),
        ],
      ),
    );
  }
}

class _BackdropImage extends StatelessWidget {
  const _BackdropImage({required this.backdropPath});

  final String backdropPath;

  @override
  Widget build(BuildContext context) {
    if (backdropPath.isEmpty) {
      return Container(color: AppTheme.surface);
    }

    return CachedNetworkImage(
      imageUrl: AppConstants.backdropUrl(backdropPath),
      fit: BoxFit.cover,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: AppTheme.shimmerBase,
        highlightColor: AppTheme.shimmerHighlight,
        child: Container(color: AppTheme.shimmerBase),
      ),
      errorWidget: (_, __, ___) => Container(color: AppTheme.surface),
    );
  }
}

class _GradientOverlay extends StatelessWidget {
  const _GradientOverlay();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Color(0xAA000000),
            AppTheme.background,
          ],
          stops: [0.2, 0.7, 1.0],
        ),
      ),
    );
  }
}

class _ContentOverlay extends StatelessWidget {
  const _ContentOverlay({required this.movie, required this.isTv});

  final Movie movie;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final padding = isTv ? 48.0 : 24.0;

    return Positioned(
      left: padding,
      right: padding,
      bottom: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            movie.title,
            style: textTheme.headlineLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          _RatingChip(rating: movie.voteAverage),
          const SizedBox(height: 12),
          Text(
            movie.overview,
            style: textTheme.bodyLarge,
            maxLines: isTv ? 3 : 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          _ActionButtons(movieId: movie.id),
        ],
      ),
    );
  }
}

class _RatingChip extends StatelessWidget {
  const _RatingChip({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.movieId});

  final int movieId;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FocusableWrapper(
          autoFocus: true,
          onTap: () => context.push(RoutePaths.playerPath(movieId)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.accent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow, color: AppTheme.textPrimary, size: 22),
                SizedBox(width: 6),
                Text(
                  'Play',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        FocusableWrapper(
          onTap: () => context.push(RoutePaths.detailPath(movieId)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.surface.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.textSecondary, width: 1),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, color: AppTheme.textPrimary, size: 20),
                SizedBox(width: 6),
                Text(
                  'More Info',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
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
