import 'package:flutter/material.dart';

/// Displays a product price with `"AFN"` pinned to the right in both LTR and RTL.
class PriceTag extends StatelessWidget {
  /// Formatted current price string.
  final String price;

  /// Optional formatted original price shown with a strikethrough.
  final String? oldPrice;

  /// Base font size used for the primary price value.
  final double fontSize;

  /// Optional override color for the primary price text.
  final Color? priceColor;

  /// Optional brand accent color.
  final Color? brandColor;

  /// Whether the surrounding surface uses a dark theme.
  final bool isDark;

  /// Creates a [PriceTag] widget.
  const PriceTag({
    super.key,
    required this.price,
    this.oldPrice,
    this.fontSize = 14,
    this.priceColor,
    this.brandColor,
    required this.isDark,
  });

  /// Strips currency markers (`AFN` and `$`) from [val].
  static String cleanPrice(String val) =>
      val.replaceAll('AFN', '').replaceAll('\$', '').trim();

  @override
  Widget build(BuildContext context) {
    final clean = cleanPrice(price);
    final cleanOld = oldPrice != null ? cleanPrice(oldPrice!) : null;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final afnColor = priceColor != null
        ? priceColor!.withValues(alpha: 0.75)
        : (isDark ? Colors.grey.shade400 : Colors.grey.shade600);

    return Align(
      alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // Keep the numeric price on the left regardless of locale direction.
              Text(
                clean,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  color: priceColor ??
                      (isDark ? Colors.white : const Color(0xFF1B232D)),
                ),
              ),
              const SizedBox(width: 3),
              Text(
                'AFN',
                style: TextStyle(
                  fontSize: (fontSize * 0.75).clamp(9.0, 14.0),
                  fontWeight: FontWeight.w600,
                  color: afnColor,
                ),
              ),
              if (cleanOld != null && cleanOld.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  '$cleanOld AFN',
                  style: TextStyle(
                    fontSize: (fontSize * 0.75).clamp(9.0, 14.0),
                    color: Colors.grey.shade500,
                    decoration: TextDecoration.lineThrough,
                    decorationColor:
                        isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
