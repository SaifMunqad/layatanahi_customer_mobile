import 'package:flutter/material.dart';

/// Interactive tile inside the shipment address form allowing the customer to
/// attach, change, or clear an optional Google Maps delivery pin.
class ShipmentMapPinTile extends StatelessWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Whether dark theme is active.
  final bool isDark;

  /// Whether latitude and longitude are currently pinned.
  final bool hasCoords;

  /// Invoked when clearing existing map coordinates.
  final VoidCallback onClear;

  /// Invoked to open the map location picker screen.
  final VoidCallback onPickOnMap;

  /// Creates a [ShipmentMapPinTile].
  const ShipmentMapPinTile({
    super.key,
    required this.brandColor,
    required this.isDark,
    required this.hasCoords,
    required this.onClear,
    required this.onPickOnMap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF222B38) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasCoords
              ? brandColor.withValues(alpha: 0.45)
              : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.map_outlined, size: 20, color: brandColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Map Pin (Optional)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  hasCoords
                      ? 'Delivery spot pinned on Google Maps'
                      : 'Pin exact delivery spot on Google Maps',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          if (hasCoords)
            IconButton(
              tooltip: 'Clear map pin',
              icon: const Icon(Icons.close_rounded, size: 18),
              visualDensity: VisualDensity.compact,
              onPressed: onClear,
            ),
          TextButton(
            onPressed: onPickOnMap,
            child: Text(
              hasCoords ? 'Change' : 'Pick on Map',
              style: TextStyle(
                color: brandColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
