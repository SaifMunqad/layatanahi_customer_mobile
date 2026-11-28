import 'package:flutter/material.dart';

/// Top floating pill banner shown while resolving the device's GPS position.
class MapLocationResolvingBanner extends StatelessWidget {
  /// Card surface background color.
  final Color cardBg;

  /// Accent color for the progress indicator.
  final Color brandColor;

  /// Creates a [MapLocationResolvingBanner].
  const MapLocationResolvingBanner({
    super.key,
    required this.cardBg,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 12,
      left: 16,
      right: 16,
      child: Center(
        child: Material(
          color: cardBg,
          elevation: 4,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: brandColor,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Finding your location...',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom action card allowing the user to snap to current GPS or confirm pin.
class MapLocationBottomCard extends StatelessWidget {
  /// Card surface background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Accent color for action buttons and icons.
  final Color brandColor;

  /// Whether runtime location permission has been granted.
  final bool hasLocationPermission;

  /// Whether a GPS location lookup is currently running.
  final bool isResolvingLocation;

  /// Callback invoked when tapping Pick My Current Location.
  final VoidCallback onPickCurrentLocation;

  /// Callback invoked when tapping Confirm Location.
  final VoidCallback onConfirm;

  /// Creates a [MapLocationBottomCard].
  const MapLocationBottomCard({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.brandColor,
    required this.hasLocationPermission,
    required this.isResolvingLocation,
    required this.onPickCurrentLocation,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 20,
      child: SafeArea(
        top: false,
        child: Material(
          color: cardBg,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: brandColor.withValues(alpha: 0.14),
                      child: Icon(
                        Icons.pin_drop_rounded,
                        size: 18,
                        color: brandColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Tap map or drag pin to set location',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (hasLocationPermission) ...[
                  OutlinedButton.icon(
                    onPressed: isResolvingLocation
                        ? null
                        : onPickCurrentLocation,
                    icon: isResolvingLocation
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: brandColor,
                            ),
                          )
                        : Icon(Icons.my_location_rounded, color: brandColor),
                    label: const Text(
                      'Pick My Current Location',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: brandColor,
                      side: BorderSide(
                        color: brandColor.withValues(alpha: 0.55),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                FilledButton.icon(
                  onPressed: onConfirm,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text(
                    'Confirm Location',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: brandColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
