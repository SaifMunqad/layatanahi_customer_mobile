import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Coordinates per-tab collapsible top-bar offsets and smooth snap animations
/// for phone-portrait mode on the Home screen.
class HomeHeaderCollapseController {
  final AnimationController _snapController;
  Animation<double>? _snapAnimation;

  /// Value notifier emitting the active collapse height in `[0, kToolbarHeight]`.
  final ValueNotifier<double> collapseOffset = ValueNotifier<double>(0.0);

  final Map<int, double> _tabCollapse = {0: 0.0, 1: 0.0, 2: 0.0, 3: 0.0};
  final Map<int, ScrollController> _scrollControllers = {};

  /// Creates a [HomeHeaderCollapseController] backed by [vsync].
  HomeHeaderCollapseController(TickerProvider vsync)
    : _snapController = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 130),
      );

  /// Disposes animation and notifier resources.
  void dispose() {
    _snapController.dispose();
    collapseOffset.dispose();
  }

  /// Registers a tab's vertical [ScrollController] for tap-to-scroll-top.
  void registerScrollController(int tabIndex, ScrollController controller) {
    _scrollControllers[tabIndex] = controller;
  }

  /// Unregisters a tab's [ScrollController] upon disposal.
  void unregisterScrollController(int tabIndex, ScrollController controller) {
    if (_scrollControllers[tabIndex] == controller) {
      _scrollControllers.remove(tabIndex);
    }
  }

  /// Smoothly animates the header collapse height to [target].
  void animateTo(double target) {
    final clampedTarget = target.clamp(0.0, kToolbarHeight);
    if ((collapseOffset.value - clampedTarget).abs() < 0.5) {
      collapseOffset.value = clampedTarget;
      return;
    }
    _snapController.stop();
    _snapAnimation = Tween<double>(
      begin: collapseOffset.value,
      end: clampedTarget,
    ).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic),
    )..addListener(_applySnapValue);
    _snapController.forward(from: 0.0);
  }

  void _applySnapValue() {
    final anim = _snapAnimation;
    if (anim != null) {
      collapseOffset.value = anim.value;
    }
  }

  /// Synchronizes the header collapse height when switching to [tabIndex].
  void syncForTab(int tabIndex, {required bool isCollapsible}) {
    animateTo(isCollapsible ? (_tabCollapse[tabIndex] ?? 0.0) : 0.0);
  }

  /// Resets collapse and scrolls [tabIndex] back to the top.
  void scrollTabToTop(int tabIndex) {
    _tabCollapse[tabIndex] = 0.0;
    animateTo(0.0);
    final controller = _scrollControllers[tabIndex];
    if (controller != null && controller.hasClients && controller.offset > 0) {
      controller.animateTo(
        0.0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Updates collapse state from vertical [ScrollNotification] events.
  bool handleScrollNotification({
    required int tabIndex,
    required int activeTabIndex,
    required ScrollNotification notification,
    required bool isCollapsible,
  }) {
    if (notification.metrics.axis != Axis.vertical || notification.depth != 0) {
      return false;
    }
    if (!isCollapsible) {
      if (collapseOffset.value != 0.0) collapseOffset.value = 0.0;
      return false;
    }

    final metrics = notification.metrics;
    if (notification is ScrollUpdateNotification) {
      if (metrics.pixels > metrics.maxScrollExtent &&
          metrics.maxScrollExtent > 0) {
        return false;
      }

      double next;
      if (metrics.pixels <= 0.0 || metrics.maxScrollExtent <= 0.0) {
        next = 0.0;
      } else {
        final delta = notification.scrollDelta ?? 0.0;
        if (delta == 0.0) return false;
        _snapController.stop();
        final current = _tabCollapse[tabIndex] ?? 0.0;
        final maxCollapse = math.min(kToolbarHeight, metrics.pixels);
        next = (current + delta).clamp(0.0, maxCollapse);
      }

      _tabCollapse[tabIndex] = next;
      if (activeTabIndex == tabIndex) {
        collapseOffset.value = next;
      }
    } else if (notification is ScrollEndNotification) {
      final current = _tabCollapse[tabIndex] ?? 0.0;
      if (current > 0.0 && current < kToolbarHeight) {
        final snapTarget =
            (metrics.pixels < kToolbarHeight || current < kToolbarHeight * 0.5)
                ? 0.0
                : kToolbarHeight;
        _tabCollapse[tabIndex] = snapTarget;
        if (activeTabIndex == tabIndex) {
          animateTo(snapTarget);
        }
      }
    }
    return false;
  }
}
