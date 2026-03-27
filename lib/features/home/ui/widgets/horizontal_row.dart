// ============================================================
// FILE: lib/features/home/ui/widgets/horizontal_row.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/core/router/app_router.dart';
import 'package:sanj/core/theme/app_theme.dart';
import 'package:sanj/features/home/models/movie.dart';
import 'package:sanj/features/home/ui/widgets/movie_card.dart';

/// Category label + horizontal scrollable movie row.
///
/// Auto-scrolls to keep focused card visible on TV.
class HorizontalRow extends StatefulWidget {
  const HorizontalRow({
    required this.title,
    required this.movies,
    super.key,
    this.isTv = false,
  });

  final String title;
  final List<Movie> movies;
  final bool isTv;

  @override
  State<HorizontalRow> createState() => _HorizontalRowState();
}

class _HorizontalRowState extends State<HorizontalRow> {
  final ScrollController _scrollController = ScrollController();
  final List<FocusNode> _focusNodes = <FocusNode>[];

  @override
  void initState() {
    super.initState();
    _initFocusNodes();
  }

  @override
  void didUpdateWidget(covariant HorizontalRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.movies.length != widget.movies.length) {
      _disposeFocusNodes();
      _initFocusNodes();
    }
  }

  void _initFocusNodes() {
    for (var i = 0; i < widget.movies.length; i++) {
      final node = FocusNode(debugLabel: '${widget.title}_card_$i');
      node.addListener(() => _onFocusChange(i, node.hasFocus));
      _focusNodes.add(node);
    }
  }

  void _disposeFocusNodes() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    _focusNodes.clear();
  }

  void _onFocusChange(int index, bool hasFocus) {
    if (!hasFocus || !_scrollController.hasClients) return;

    final cardWidth =
        widget.isTv ? AppConstants.tvCardWidth : AppConstants.cardWidth;
    const gap = 12.0;
    final targetOffset = index * (cardWidth + gap);
    final viewportWidth = _scrollController.position.viewportDimension;
    final centeredOffset = targetOffset - (viewportWidth / 2) + (cardWidth / 2);
    final clampedOffset = centeredOffset.clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      clampedOffset,
      duration: AppConstants.focusDuration,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _disposeFocusNodes();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rowHeight =
        widget.isTv ? AppConstants.tvRowHeight : AppConstants.rowHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.isTv ? 48.0 : 16.0,
            vertical: 8,
          ),
          child: Text(
            widget.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        SizedBox(
          height: rowHeight,
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isTv ? 48.0 : 16.0,
            ),
            itemCount: widget.movies.length,
            itemBuilder: (context, index) {
              final movie = widget.movies[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: MovieCard(
                  movie: movie,
                  isTv: widget.isTv,
                  focusNode:
                      index < _focusNodes.length ? _focusNodes[index] : null,
                  onTap: () => context.push(RoutePaths.detailPath(movie.id)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Shimmer placeholder row while content loads.
class ShimmerRow extends StatelessWidget {
  const ShimmerRow({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        SizedBox(
          height: AppConstants.rowHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 6,
            itemBuilder: (_, __) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  width: AppConstants.cardWidth,
                  height: AppConstants.cardHeight,
                  color: AppTheme.shimmerBase,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
