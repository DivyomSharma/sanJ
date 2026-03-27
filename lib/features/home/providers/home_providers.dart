// ============================================================
// FILE: lib/features/home/providers/home_providers.dart
// ============================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sanj/features/home/data/tmdb_service.dart';
import 'package:sanj/features/home/models/movie.dart';

/// Trending movies for the current week.
final trendingMoviesProvider = FutureProvider<List<Movie>>((ref) {
  return ref.watch(tmdbServiceProvider).getTrending();
});

/// Popular movies.
final popularMoviesProvider = FutureProvider<List<Movie>>((ref) {
  return ref.watch(tmdbServiceProvider).getPopular();
});

/// Top-rated movies.
final topRatedMoviesProvider = FutureProvider<List<Movie>>((ref) {
  return ref.watch(tmdbServiceProvider).getTopRated();
});

/// Single movie detail by id.
final movieDetailProvider =
    FutureProvider.family<Movie, int>((ref, id) {
  return ref.watch(tmdbServiceProvider).getMovieDetail(id);
});

/// Similar movies for a given movie id.
final similarMoviesProvider =
    FutureProvider.family<List<Movie>, int>((ref, movieId) {
  return ref.watch(tmdbServiceProvider).getSimilar(movieId);
});
