import 'dart:async';

import 'package:flutter/material.dart';

/// Provides an independent [ScrollController] and infinite-scroll pagination
/// trigger that stops cleanly when the server reports the last page.
mixin HomePaginatedTabScrollMixin<W extends StatefulWidget> on State<W> {
  static const double _loadMoreThresholdPx = 320.0;

  /// Independent scroll controller managed for this tab view.
  late final ScrollController scrollController;

  /// Callback invoked after [scrollController] is created.
  void Function(ScrollController) get onRegisterController;

  /// Callback invoked before [scrollController] is disposed.
  void Function(ScrollController) get onUnregisterController;

  /// Whether another page of items is available from the backend.
  bool get canLoadMore;

  /// Whether a load-more request is already in flight.
  bool get isCurrentlyLoadingMore;

  /// Triggers loading the next page of items.
  Future<bool> performLoadMore();

  /// Initializes and registers [scrollController].
  void initTabScrollController() {
    scrollController = ScrollController();
    scrollController.addListener(_onScrollPositionChanged);
    onRegisterController(scrollController);
  }

  /// Unregisters and disposes [scrollController].
  void disposeTabScrollController() {
    scrollController.removeListener(_onScrollPositionChanged);
    onUnregisterController(scrollController);
    scrollController.dispose();
  }

  void _onScrollPositionChanged() {
    if (!scrollController.hasClients) return;
    if (!canLoadMore || isCurrentlyLoadingMore) return;

    final pos = scrollController.position;
    if (pos.maxScrollExtent <= 0) return;
    if (pos.pixels >= pos.maxScrollExtent - _loadMoreThresholdPx) {
      unawaited(performLoadMore());
    }
  }
}

/// Subtle bottom loading spinner displayed only while fetching the next page.
class HomePaginationLoadingOverlay extends StatelessWidget {
  /// Whether the spinner should be shown.
  final bool isLoadingMore;

  /// Accent color applied to the progress indicator.
  final Color brandColor;

  /// Creates a [HomePaginationLoadingOverlay].
  const HomePaginationLoadingOverlay({
    super.key,
    required this.isLoadingMore,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLoadingMore) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 78,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (isDark ? const Color(0xFF1B232D) : Colors.white)
                  .withValues(alpha: 0.92),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(brandColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fast-settling clamping scroll physics for horizontal [TabBarView] swipes.
///
/// Reduces the spring settle tail after tab swipes so Flutter's [PageView]
/// exits its ballistic [IgnorePointer] lock quickly (~140ms) and users can
/// immediately scroll vertically or horizontally without delay.
class HomeFastTabPageScrollPhysics extends ClampingScrollPhysics {
  /// Creates [HomeFastTabPageScrollPhysics].
  const HomeFastTabPageScrollPhysics({super.parent});

  static final SpringDescription _fastSpring =
      SpringDescription.withDampingRatio(
        mass: 0.5,
        stiffness: 900.0,
        ratio: 1.0,
      );

  @override
  HomeFastTabPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return HomeFastTabPageScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => _fastSpring;

  @override
  Tolerance toleranceFor(ScrollMetrics metrics) {
    final dpr = metrics.devicePixelRatio;
    return Tolerance(velocity: 1.0 / (0.025 * dpr), distance: 2.0 / dpr);
  }
}

/// Smoothly reveals the active tab icon directly from [TabController.animation]
/// without rebuilding the enclosing [TabBar].
class HomeTabIconReveal extends StatelessWidget {
  /// Tab controller whose animation value drives icon visibility.
  final TabController tabController;

  /// Index of the tab represented by this widget.
  final int index;

  /// Icon revealed when the tab becomes active.
  final IconData icon;

  /// Tint color applied to [icon].
  final Color color;

  /// Creates a [HomeTabIconReveal].
  const HomeTabIconReveal({
    super.key,
    required this.tabController,
    required this.index,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final animation = tabController.animation;
    final listenable = animation != null
        ? Listenable.merge([tabController, animation])
        : tabController;

    return AnimatedBuilder(
      animation: listenable,
      builder: (context, child) {
        final animVal = animation?.value ?? tabController.index.toDouble();
        double t;
        if (tabController.indexIsChanging) {
          final target = tabController.index;
          final prev = tabController.previousIndex;
          if (target == prev) {
            t = index == target ? 1.0 : 0.0;
          } else {
            final progress =
                ((animVal - prev) / (target - prev)).clamp(0.0, 1.0);
            if (index == target) {
              t = progress;
            } else if (index == prev) {
              t = 1.0 - progress;
            } else {
              t = 0.0;
            }
          }
        } else {
          t = (1.0 - (animVal - index).abs()).clamp(0.0, 1.0);
        }

        if (t <= 0.001) return const SizedBox.shrink();

        return ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: t,
            child: Opacity(opacity: t, child: child),
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
