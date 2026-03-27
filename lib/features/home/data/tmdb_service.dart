// ============================================================
// FILE: lib/features/home/data/tmdb_service.dart
// ============================================================

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/features/home/models/movie.dart';

// ── Dio singleton provider ──────────────────────────────────
final dioProvider = Provider<Dio>((ref) {
  final token = dotenv.env['TMDB_READ_ACCESS_TOKEN'] ?? '';
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.tmdbBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: <String, dynamic>{
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
    ),
  );

  return dio;
});

// ── Service provider ────────────────────────────────────────
final tmdbServiceProvider = Provider<TmdbService>((ref) {
  return TmdbService(ref.watch(dioProvider));
});

/// TMDB API service — all endpoints return typed results.
class TmdbService {
  const TmdbService(this._dio);

  final Dio _dio;

  Future<List<Movie>> getTrending() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/trending/movie/week',
    );
    return _parseResults(response.data);
  }

  Future<List<Movie>> getPopular() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/movie/popular',
    );
    return _parseResults(response.data);
  }

  Future<List<Movie>> getTopRated() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/movie/top_rated',
    );
    return _parseResults(response.data);
  }

  Future<Movie> getMovieDetail(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/movie/$id',
    );
    final data = response.data;
    if (data == null) {
      throw Exception('Movie detail response was null');
    }
    return Movie.fromJson(data);
  }

  Future<List<Movie>> searchMovies(String query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/search/movie',
      queryParameters: <String, dynamic>{'query': query},
    );
    return _parseResults(response.data);
  }

  Future<List<Movie>> getSimilar(int movieId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/movie/$movieId/similar',
    );
    return _parseResults(response.data);
  }

  List<Movie> _parseResults(Map<String, dynamic>? data) {
    if (data == null) return const <Movie>[];
    final results = data['results'] as List<dynamic>?;
    if (results == null) return const <Movie>[];
    return results
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
