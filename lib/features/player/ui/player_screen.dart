// ============================================================
// FILE: lib/features/player/ui/player_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/core/theme/app_theme.dart';
import 'package:sanj/shared/widgets/focusable_wrapper.dart';

/// Full-screen WebView player loading the vidking embed.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({required this.movieId, super.key});

  final int movieId;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Landscape for immersive playback
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppTheme.background)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(AppConstants.playerUrl(widget.movieId)));
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // ── WebView ───────────────────────────────────
          Positioned.fill(
            child: WebViewWidget(controller: _controller),
          ),
          // ── Loading overlay ───────────────────────────
          if (_isLoading)
            const Positioned.fill(
              child: ColoredBox(
                color: AppTheme.background,
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.accent),
                ),
              ),
            ),
          // ── Close button ──────────────────────────────
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            right: 16,
            child: FocusableWrapper(
              autoFocus: true,
              onTap: _goBack,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.overlay,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.close,
                  color: AppTheme.textPrimary,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
