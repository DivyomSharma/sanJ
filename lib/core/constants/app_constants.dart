// ============================================================
// FILE: lib/core/constants/app_constants.dart
// ============================================================

/// Centralised constants — zero magic strings elsewhere.
abstract final class AppConstants {
  // ── TMDB API ──────────────────────────────────────────────
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbImageBase = 'https://image.tmdb.org/t/p';
  static const String posterSize = '/w500';
  static const String backdropSize = '/w1280';

  static String posterUrl(String path) => '$tmdbImageBase$posterSize$path';
  static String backdropUrl(String path) => '$tmdbImageBase$backdropSize$path';

  // ── Player ────────────────────────────────────────────────
  static String playerUrl(int movieId) =>
      'https://www.vidking.net/embed/movie/$movieId';

  // ── Layout breakpoints ────────────────────────────────────
  static const double tvBreakpoint = 960.0;
  static const double tabletBreakpoint = 600.0;

  // ── UI sizing ─────────────────────────────────────────────
  static const double cardWidth = 140.0;
  static const double cardHeight = 210.0;
  static const double tvCardWidth = 180.0;
  static const double tvCardHeight = 270.0;
  static const double rowHeight = 260.0;
  static const double tvRowHeight = 320.0;
  static const double heroBannerHeight = 450.0;
  static const double tvHeroBannerHeight = 550.0;
  static const double focusScale = 1.08;
  static const Duration focusDuration = Duration(milliseconds: 150);
  static const Duration pageTransitionDuration = Duration(milliseconds: 200);

  // ── Misc ──────────────────────────────────────────────────
  static const String appName = 'sanJ';
  static const int searchDebounceMs = 500;
}
