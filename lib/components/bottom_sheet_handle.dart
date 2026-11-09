import 'package:flutter/material.dart';

/// A subtle, centered pill grab handle displayed at the top of bottom sheets and modal dialogs.
///
/// Follows modern mobile design standards with rounded edges and adaptable contrast
/// in both light and dark themes.
class BottomSheetHandle extends StatelessWidget {
  /// Width of the grab handle pill. Defaults to 40.0.
  final double width;

  /// Height / thickness of the grab handle pill. Defaults to 4.0.
  final double height;

  /// Corner radius for the pill. Defaults to 2.0.
  final double borderRadius;

  /// Custom color override. When omitted, uses theme-appropriate grey.
  final Color? color;

  const BottomSheetHandle({
    super.key,
    this.width = 40.0,
    this.height = 4.0,
    this.borderRadius = 2.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final handleColor = color ??
        (isDark ? Colors.grey.shade600 : Colors.grey.shade400);

    return Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: handleColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
