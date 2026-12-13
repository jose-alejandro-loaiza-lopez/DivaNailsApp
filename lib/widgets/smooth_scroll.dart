import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A [ScrollController] whose mouse-wheel scrolling is animated.
///
/// Flutter moves a scroll position instantly for [PointerScrollEvent]. This
/// controller replaces that position with one that animates to the target
/// offset, giving desktop wheel and trackpad scrolling a smoother feel.
class SmoothScrollController extends ScrollController {
  SmoothScrollController({
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
  });

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _SmoothScrollPosition(
      physics: physics,
      context: context,
      initialPixels: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }
}

/// A [SingleChildScrollView] that owns a [SmoothScrollController].
///
/// Useful for dialogs and other self-contained scroll areas where creating a
/// controller manually would only add boilerplate.
class SmoothSingleChildScrollView extends StatefulWidget {
  const SmoothSingleChildScrollView({
    super.key,
    required this.child,
    this.padding,
    this.scrollDirection = Axis.vertical,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Axis scrollDirection;

  @override
  State<SmoothSingleChildScrollView> createState() =>
      _SmoothSingleChildScrollViewState();
}

class _SmoothSingleChildScrollViewState
    extends State<SmoothSingleChildScrollView> {
  final _controller = SmoothScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _controller,
      padding: widget.padding,
      scrollDirection: widget.scrollDirection,
      child: widget.child,
    );
  }
}

class _SmoothScrollPosition extends ScrollPositionWithSingleContext {
  _SmoothScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  double? _animationTarget;

  @override
  void pointerScroll(double delta) {
    if (delta == 0.0) {
      super.pointerScroll(delta);
      return;
    }

    final base = _animationTarget ?? pixels;
    final target = math.min(
      math.max(base + delta, minScrollExtent),
      maxScrollExtent,
    );
    if ((target - pixels).abs() < 0.5 && _animationTarget == null) return;

    _animationTarget = target;
    animateTo(
      target,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
    ).whenComplete(() {
      if (_animationTarget == target) _animationTarget = null;
    });
  }
}
