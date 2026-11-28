import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:layatanahi_mobile/layouts/shipment/map_location_bottom_card.dart';
import 'package:layatanahi_mobile/layouts/shipment/map_location_helpers.dart';

/// Full-screen Google Maps location picker returning the selected [LatLng].
class MapLocationPickerPage extends StatefulWidget {
  /// Optional initial latitude to center the pin on.
  final double? initialLatitude;

  /// Optional initial longitude to center the pin on.
  final double? initialLongitude;

  /// Optional city display name shown in the AppBar and used for fallback center.
  final String? cityName;

  /// Optional city code used for fallback center lookup.
  final String? cityCode;

  /// Accent color applied to actions and overlays.
  final Color brandColor;

  /// Whether location permission has already been granted.
  final bool hasLocationPermission;

  /// Creates a [MapLocationPickerPage].
  const MapLocationPickerPage({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.cityName,
    this.cityCode,
    this.brandColor = Colors.cyan,
    this.hasLocationPermission = false,
  });

  /// Ensures Android uses Hybrid Composition (`AndroidViewSurface`) so the
  /// Google Map renders reliably across all GPUs/devices.
  static void ensureAndroidHybridComposition() {
    final mapsImplementation = GoogleMapsFlutterPlatform.instance;
    if (mapsImplementation is GoogleMapsFlutterAndroid) {
      mapsImplementation.useAndroidViewSurface = true;
    }
  }

  /// Asks the user for location permission (with explanation) before opening
  /// and loading [MapLocationPickerPage], then returns the confirmed [LatLng].
  static Future<LatLng?> open(
    BuildContext context, {
    double? initialLatitude,
    double? initialLongitude,
    String? cityName,
    String? cityCode,
    Color brandColor = Colors.cyan,
  }) async {
    ensureAndroidHybridComposition();
    final permissionGranted = await requestMapLocationPermission(
      context,
      brandColor: brandColor,
    );
    if (!context.mounted) return null;

    return Navigator.of(context).push<LatLng>(
      MaterialPageRoute<LatLng>(
        builder: (_) => MapLocationPickerPage(
          initialLatitude: initialLatitude,
          initialLongitude: initialLongitude,
          cityName: cityName,
          cityCode: cityCode,
          brandColor: brandColor,
          hasLocationPermission: permissionGranted,
        ),
      ),
    );
  }

  @override
  State<MapLocationPickerPage> createState() => _MapLocationPickerPageState();
}

class _MapLocationPickerPageState extends State<MapLocationPickerPage> {
  late LatLng _selectedLocation;
  late double _initialZoom;
  late bool _hasInitialCoords;
  bool _didAttemptInitialLocation = false;
  bool _isResolvingLocation = false;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    MapLocationPickerPage.ensureAndroidHybridComposition();
    _hasInitialCoords =
        widget.initialLatitude != null &&
        widget.initialLongitude != null &&
        (widget.initialLatitude != 0 || widget.initialLongitude != 0);
    if (_hasInitialCoords) {
      _selectedLocation = LatLng(
        widget.initialLatitude!.clamp(-90.0, 90.0),
        widget.initialLongitude!.clamp(-180.0, 180.0),
      );
      _initialZoom = 15.5;
    } else {
      _selectedLocation = resolveMapCityHintCenter(
        widget.cityName,
        widget.cityCode,
      );
      _initialZoom = 12.5;
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _updateLocation(LatLng pos) {
    setState(() {
      _selectedLocation = LatLng(
        pos.latitude.clamp(-90.0, 90.0),
        pos.longitude.clamp(-180.0, 180.0),
      );
    });
  }

  Future<void> _moveToCurrentLocation({required bool showFeedback}) async {
    if (!widget.hasLocationPermission || _isResolvingLocation) return;
    setState(() => _isResolvingLocation = true);
    try {
      final currentLatLng = await resolveCurrentDeviceLatLng(
        showFeedback: showFeedback,
      );
      if (currentLatLng == null || !mounted) return;
      _updateLocation(currentLatLng);
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(currentLatLng, 16.0),
      );
    } finally {
      if (mounted) setState(() => _isResolvingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.cityName != null && widget.cityName!.trim().isNotEmpty
              ? 'Pin Location • ${widget.cityName}'
              : 'Pin Delivery Location',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final center = resolveMapCityHintCenter(
                widget.cityName,
                widget.cityCode,
              );
              _updateLocation(center);
              _mapController?.animateCamera(
                CameraUpdate.newLatLngZoom(center, 13.0),
              );
            },
            child: Text(
              'Reset',
              style: TextStyle(
                color: widget.brandColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _selectedLocation,
                zoom: _initialZoom,
              ),
              padding: EdgeInsets.only(
                bottom: widget.hasLocationPermission ? 185 : 130,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                if (!_didAttemptInitialLocation &&
                    widget.hasLocationPermission &&
                    !_hasInitialCoords) {
                  _didAttemptInitialLocation = true;
                  _moveToCurrentLocation(showFeedback: false);
                }
              },
              onTap: _updateLocation,
              markers: {
                Marker(
                  markerId: const MarkerId('delivery_pin'),
                  position: _selectedLocation,
                  draggable: true,
                  onDragEnd: _updateLocation,
                ),
              },
              compassEnabled: true,
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
              myLocationEnabled: widget.hasLocationPermission,
              myLocationButtonEnabled: false,
            ),
          ),
          if (_isResolvingLocation)
            MapLocationResolvingBanner(
              cardBg: cardBg,
              brandColor: widget.brandColor,
            ),
          MapLocationBottomCard(
            cardBg: cardBg,
            borderColor: borderColor,
            brandColor: widget.brandColor,
            hasLocationPermission: widget.hasLocationPermission,
            isResolvingLocation: _isResolvingLocation,
            onPickCurrentLocation: () =>
                _moveToCurrentLocation(showFeedback: true),
            onConfirm: () => Navigator.of(context).pop(_selectedLocation),
          ),
        ],
      ),
    );
  }
}
