// ============================================================
// FILE: lib/features/search/providers/search_provider.dart
// ============================================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/features/home/data/tmdb_service.dart';
import 'package:sanj/features/home/models/movie.dart';

/// Current search query state.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Debounced search results derived from query.
final searchResultsProvider = FutureProvider<List<Movie>>((ref) async {
  final query = ref.watch(searchQueryProvider);

  if (query.trim().isEmpty) return const <Movie>[];

  // Debounce: wait before firing request
  final completer = Completer<List<Movie>>();
  final timer = Timer(
    const Duration(milliseconds: AppConstants.searchDebounceMs),
    () async {
      try {
        final results =
            await ref.read(tmdbServiceProvider).searchMovies(query);
        completer.complete(results);
      } on Exception catch (e) {
        completer.completeError(e);
      }
    },
  );

  ref.onDispose(timer.cancel);

  return completer.future;
});
