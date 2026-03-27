// ============================================================
// FILE: lib/features/home/ui/widgets/movie_card.dart
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/core/theme/app_theme.dart';
import 'package:sanj/features/home/models/movie.dart';
import 'package:sanj/shared/widgets/focusable_wrapper.dart';

/// Poster card with focus overlay title.
class MovieCard extends StatelessWidget {
  const MovieCard({
    required this.movie,
    required this.onTap,
    super.key,
    this.focusNode,
    this.autoFocus = false,
    this.isTv = false,
  });

  final Movie movie;
  final VoidCallback onTap;
  final FocusNode? focusNode;
  final bool autoFocus;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final width = isTv ? AppConstants.tvCardWidth : AppConstants.cardWidth;
    final height = isTv ? AppConstants.tvCardHeight : AppConstants.cardHeight;

    return FocusableWrapper(
      onTap: onTap,
      focusNode: focusNode,
      autoFocus: autoFocus,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _PosterImage(posterPath: movie.posterPath),
              _TitleOverlay(title: movie.title),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterImage extends StatelessWidget {
  const _PosterImage({required this.posterPath});

  final String posterPath;

  @override
  Widget build(BuildContext context) {
    if (posterPath.isEmpty) {
      return Container(
        color: AppTheme.cardColor,
        child: const Center(
          child: Icon(Icons.movie, color: AppTheme.textSecondary, size: 40),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: AppConstants.posterUrl(posterPath),
      fit: BoxFit.cover,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: AppTheme.shimmerBase,
        highlightColor: AppTheme.shimmerHighlight,
        child: Container(color: AppTheme.shimmerBase),
      ),
      errorWidget: (_, __, ___) => Container(
        color: AppTheme.cardColor,
        child: const Center(
          child: Icon(Icons.broken_image, color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}

class _TitleOverlay extends StatelessWidget {
  const _TitleOverlay({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black87, Colors.transparent],
          ),
        ),
        child: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
