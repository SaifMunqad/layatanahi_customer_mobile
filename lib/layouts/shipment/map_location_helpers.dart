import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Default map center coordinates (Kabul, Afghanistan).
const LatLng defaultShipmentMapCenter = LatLng(34.5553, 69.2075);

/// Resolves a default map center from [cityName] and [cityCode] hints.
LatLng resolveMapCityHintCenter(String? cityName, String? cityCode) {
  final hint = '${cityName ?? ''} ${cityCode ?? ''}'.toLowerCase();
  if (hint.contains('herat') || hint.contains('hrt')) {
    return const LatLng(34.3529, 62.2040);
  }
  if (hint.contains('mazar') ||
      hint.contains('balkh') ||
      hint.contains('mzr')) {
    return const LatLng(36.7090, 67.1109);
  }
  if (hint.contains('kandahar') ||
      hint.contains('qandahar') ||
      hint.contains('kdh')) {
    return const LatLng(31.6289, 65.7372);
  }
  if (hint.contains('jalalabad') ||
      hint.contains('nangarhar') ||
      hint.contains('jlb')) {
    return const LatLng(34.4265, 70.4515);
  }
  if (hint.contains('kunduz') || hint.contains('kdz')) {
    return const LatLng(36.7286, 68.8681);
  }
  return defaultShipmentMapCenter;
}

/// Requests location permission with an explanatory pre-prompt dialog before
/// opening the Google Maps picker.
Future<bool> requestMapLocationPermission(
  BuildContext context, {
  required Color brandColor,
}) async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      return true;
    }

    if (!context.mounted) return false;

    if (permission == LocationPermission.deniedForever) {
      final openSettings = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: Icon(Icons.location_off_rounded, color: brandColor, size: 32),
          title: const Text('Location Permission Disabled'),
          content: const Text(
            'Layatanahi can drop the map pin on your current spot if you enable location access in Settings. You can also continue and pin any spot manually on the map.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Continue'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(backgroundColor: brandColor),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
      if (openSettings == true) {
        await Geolocator.openAppSettings();
        permission = await Geolocator.checkPermission();
        return permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always;
      }
      return false;
    }

    final shouldAskSystem = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: Icon(Icons.location_on_rounded, color: brandColor, size: 34),
        title: const Text('Use Your Location?'),
        content: const Text(
          'Layatanahi uses your device location to drop the delivery pin at your current spot and help you select your exact delivery address on Google Maps.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not Now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: brandColor),
            child: const Text('Allow'),
          ),
        ],
      ),
    );

    if (shouldAskSystem != true) return false;

    final requested = await Geolocator.requestPermission();
    return requested == LocationPermission.whileInUse ||
        requested == LocationPermission.always;
  } catch (_) {
    return false;
  }
}

/// Fetches the device's current [LatLng], displaying toast feedback when
/// [showFeedback] is `true`.
Future<LatLng?> resolveCurrentDeviceLatLng({required bool showFeedback}) async {
  try {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (showFeedback) {
        AppToast.info(
          'Please turn on device GPS / location services to jump to your current location.',
        );
      }
      return null;
    }

    final permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      return null;
    }

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      position = await Geolocator.getLastKnownPosition();
    }

    if (position == null) {
      if (showFeedback) {
        AppToast.error('Could not determine your current location.');
      }
      return null;
    }

    return LatLng(
      position.latitude.clamp(-90.0, 90.0),
      position.longitude.clamp(-180.0, 180.0),
    );
  } catch (_) {
    if (showFeedback) {
      AppToast.error('Could not access your current location.');
    }
    return null;
  }
}
