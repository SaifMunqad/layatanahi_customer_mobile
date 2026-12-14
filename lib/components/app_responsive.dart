import 'package:flutter/material.dart';

/// Centralized responsive layout utilities for Layatanahi.
///
/// Ensures consistent content padding across screen orientations (portrait vs landscape)
/// and form factors (mobile phones vs tablets vs desktops). Keeps centered content within
/// standard maximum constraints (default: 1200px) while allowing scrollable surfaces to fill 100% width.
class AppResponsive {
  AppResponsive._();

  /// Standard max content width for large screens.
  static const double defaultMaxContentWidth = 1200.0;

  /// Standard max header width, longer than page data max content width (1320px).
  static const double defaultMaxHeaderWidth = 1320.0;

  /// Checks if the device is currently in landscape orientation.
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Checks if the device is a tablet based on shortest side >= 600px.
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.shortestSide >= 600.0;
  }

  /// Checks if the device is a mobile phone in portrait orientation
  /// (shortest side < 600px and portrait orientation).
  static bool isMobilePortrait(BuildContext context) {
    return !isTablet(context) && !isLandscape(context);
  }

  /// Calculates horizontal padding so content remains centered and constrained
  /// up to [maxContentWidth] on wide landscape viewports.
  static double horizontalPadding(
    BuildContext context, {
    double defaultPadding = 16.0,
    double maxContentWidth = defaultMaxContentWidth,
  }) {
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final inLandscape = media.orientation == Orientation.landscape;

    if (inLandscape && screenWidth > maxContentWidth) {
      return (screenWidth - maxContentWidth) / 2;
    }
    return defaultPadding;
  }

  /// Returns [EdgeInsets] with responsive horizontal centering and specified vertical padding.
  static EdgeInsets padding(
    BuildContext context, {
    double vertical = 16.0,
    double defaultHorizontal = 16.0,
    double maxContentWidth = defaultMaxContentWidth,
  }) {
    return EdgeInsets.symmetric(
      horizontal: horizontalPadding(
        context,
        defaultPadding: defaultHorizontal,
        maxContentWidth: maxContentWidth,
      ),
      vertical: vertical,
    );
  }
}
