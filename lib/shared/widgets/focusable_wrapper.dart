// ============================================================
// FILE: lib/shared/widgets/focusable_wrapper.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/core/theme/app_theme.dart';

/// TV-first focus wrapper.
///
/// Handles D-pad navigation, scale animation, and focus border
/// for every interactive element in the app.
class FocusableWrapper extends StatefulWidget {
  const FocusableWrapper({
    required this.child,
    required this.onTap,
    super.key,
    this.focusNode,
    this.autoFocus = false,
    this.borderRadius = 6.0,
  });

  final Widget child;
  final VoidCallback onTap;
  final FocusNode? focusNode;
  final bool autoFocus;
  final double borderRadius;

  @override
  State<FocusableWrapper> createState() => _FocusableWrapperState();
}

class _FocusableWrapperState extends State<FocusableWrapper> {
  late final FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void didUpdateWidget(covariant FocusableWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null) {
        _focusNode.dispose();
      }
      _focusNode = widget.focusNode ?? FocusNode();
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _handleFocusChange(bool hasFocus) {
    setState(() => _isFocused = hasFocus);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.gameButtonA) {
      widget.onTap();
      return KeyEventResult.handled;
    }

    final direction = _keyToDirection(key);
    if (direction != null) {
      FocusScope.of(context).focusInDirection(direction);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  TraversalDirection? _keyToDirection(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.arrowLeft) {
      return TraversalDirection.left;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      return TraversalDirection.right;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      return TraversalDirection.up;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      return TraversalDirection.down;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Focus(
          focusNode: _focusNode,
          autofocus: widget.autoFocus,
          onFocusChange: _handleFocusChange,
          onKeyEvent: _handleKeyEvent,
          child: AnimatedScale(
            scale: _isFocused ? AppConstants.focusScale : 1.0,
            duration: AppConstants.focusDuration,
            child: AnimatedContainer(
              duration: AppConstants.focusDuration,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: _isFocused
                    ? Border.all(
                        color: AppTheme.focusBorder,
                        width: 3,
                      )
                    : Border.all(
                        color: Colors.transparent,
                        width: 3,
                      ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
