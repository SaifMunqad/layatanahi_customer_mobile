import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:layatanahi_mobile/layouts/map_location_picker_page.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

class _FakeGoogleMapsPlatform extends GoogleMapsFlutterPlatform {
  final List<CameraUpdate> cameraUpdates = [];
  MarkerUpdates? lastMarkerUpdates;
  MapConfiguration? lastConfig;

  @override
  Future<void> init(int mapId) async {}

  @override
  void dispose({required int mapId}) {}

  @override
  Future<void> updateMapConfiguration(
    MapConfiguration configuration, {
    required int mapId,
  }) async {
    lastConfig = configuration;
  }

  @override
  Future<void> updateMapOptions(
    Map<String, dynamic> optionsUpdate, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateMarkers(
    MarkerUpdates markerUpdates, {
    required int mapId,
  }) async {
    lastMarkerUpdates = markerUpdates;
  }

  @override
  Future<void> updatePolygons(
    PolygonUpdates polygonUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updatePolylines(
    PolylineUpdates polylineUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateCircles(
    CircleUpdates circleUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateHeatmaps(
    HeatmapUpdates heatmapUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateTileOverlays({
    required Set<TileOverlay> newTileOverlays,
    required int mapId,
  }) async {}

  @override
  Future<void> updateClusterManagers(
    ClusterManagerUpdates clusterManagerUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateGroundOverlays(
    GroundOverlayUpdates groundOverlayUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> animateCamera(
    CameraUpdate cameraUpdate, {
    required int mapId,
  }) async {
    cameraUpdates.add(cameraUpdate);
  }

  @override
  Future<void> animateCameraWithConfiguration(
    CameraUpdate cameraUpdate,
    CameraUpdateAnimationConfiguration configuration, {
    required int mapId,
  }) async {
    cameraUpdates.add(cameraUpdate);
  }

  @override
  Future<void> moveCamera(
    CameraUpdate cameraUpdate, {
    required int mapId,
  }) async {
    cameraUpdates.add(cameraUpdate);
  }

  @override
  Stream<CameraMoveStartedEvent> onCameraMoveStarted({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<CameraMoveEvent> onCameraMove({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<MarkerTapEvent> onMarkerTap({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<InfoWindowTapEvent> onInfoWindowTap({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<MarkerDragStartEvent> onMarkerDragStart({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<MarkerDragEvent> onMarkerDrag({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<MarkerDragEndEvent> onMarkerDragEnd({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<PolylineTapEvent> onPolylineTap({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<PolygonTapEvent> onPolygonTap({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<CircleTapEvent> onCircleTap({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<MapTapEvent> onTap({required int mapId}) => const Stream.empty();

  @override
  Stream<MapLongPressEvent> onLongPress({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<ClusterTapEvent> onClusterTap({required int mapId}) =>
      const Stream.empty();

  @override
  Stream<GroundOverlayTapEvent> onGroundOverlayTap({required int mapId}) =>
      const Stream.empty();

  final Set<int> _createdMapIds = {};

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    if (_createdMapIds.add(creationId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onPlatformViewCreated(creationId);
      });
    }
    lastConfig = mapConfiguration;
    return const SizedBox.expand(key: ValueKey('fake_google_map'));
  }
}

class _FakeGeolocatorPlatform extends GeolocatorPlatform {
  LocationPermission permission;
  LocationPermission requestResult;
  bool serviceEnabled = true;
  Position currentPosition;
  bool requestCalled = false;

  _FakeGeolocatorPlatform({
    required this.permission,
    required this.requestResult,
    required this.currentPosition,
  });

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    requestCalled = true;
    permission = requestResult;
    return requestResult;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => currentPosition;

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async => currentPosition;
}

Position _makePosition(double lat, double lng) {
  return Position(
    latitude: lat,
    longitude: lng,
    timestamp: DateTime(2026, 11, 27),
    accuracy: 5.0,
    altitude: 0.0,
    altitudeAccuracy: 0.0,
    heading: 0.0,
    headingAccuracy: 0.0,
    speed: 0.0,
    speedAccuracy: 0.0,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('GoogleMapsFlutterAndroid enables Hybrid Composition (useAndroidViewSurface)', () {
    final original = GoogleMapsFlutterPlatform.instance;
    addTearDown(() => GoogleMapsFlutterPlatform.instance = original);

    final androidMaps = GoogleMapsFlutterAndroid();
    expect(androidMaps.useAndroidViewSurface, isFalse);

    GoogleMapsFlutterPlatform.instance = androidMaps;
    MapLocationPickerPage.ensureAndroidHybridComposition();
    expect(androidMaps.useAndroidViewSurface, isTrue);
  });

  group('MapLocationPickerPage permission & UI flow', () {
    late GoogleMapsFlutterPlatform origMaps;
    late GeolocatorPlatform origGeolocator;
    late _FakeGoogleMapsPlatform fakeMaps;

    setUp(() {
      origMaps = GoogleMapsFlutterPlatform.instance;
      origGeolocator = GeolocatorPlatform.instance;
      fakeMaps = _FakeGoogleMapsPlatform();
      GoogleMapsFlutterPlatform.instance = fakeMaps;
    });

    tearDown(() {
      GoogleMapsFlutterPlatform.instance = origMaps;
      GeolocatorPlatform.instance = origGeolocator;
    });

    testWidgets(
      'Asks permission before opening map; when denied shows only Confirm Location and no lat/lng numbers',
      (tester) async {
        final fakeGeo = _FakeGeolocatorPlatform(
          permission: LocationPermission.denied,
          requestResult: LocationPermission.denied,
          currentPosition: _makePosition(34.5123, 69.1876),
        );
        GeolocatorPlatform.instance = fakeGeo;

        LatLng? result;
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => AppToastHost(child: child!),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await MapLocationPickerPage.open(
                        context,
                        cityName: 'Kabul',
                      );
                    },
                    child: const Text('Open Map'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Map'));
        await tester.pumpAndSettle();

        // Permission explanation dialog is shown BEFORE loading MapLocationPickerPage
        expect(find.text('Use Your Location?'), findsOneWidget);
        expect(find.byType(MapLocationPickerPage), findsNothing);

        // User chooses Not Now
        await tester.tap(find.text('Not Now'));
        await tester.pumpAndSettle();

        expect(fakeGeo.requestCalled, isFalse);
        expect(find.byType(MapLocationPickerPage), findsOneWidget);
        expect(find.byKey(const ValueKey('fake_google_map')), findsOneWidget);

        // Only Confirm Location is shown; Pick My Current Location & Lat/Lng text are absent
        expect(find.text('Confirm Location'), findsOneWidget);
        expect(find.text('Pick My Current Location'), findsNothing);
        expect(find.textContaining('Lat:'), findsNothing);
        expect(find.textContaining('Lng:'), findsNothing);

        await tester.tap(find.text('Confirm Location'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.latitude, closeTo(34.5553, 0.001));
        expect(result!.longitude, closeTo(69.2075, 0.001));
      },
    );

    testWidgets(
      'When permission granted before opening, drops pin at current location after map loads and allows Pick My Current Location',
      (tester) async {
        final fakeGeo = _FakeGeolocatorPlatform(
          permission: LocationPermission.denied,
          requestResult: LocationPermission.whileInUse,
          currentPosition: _makePosition(34.5123, 69.1876),
        );
        GeolocatorPlatform.instance = fakeGeo;

        LatLng? result;
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => AppToastHost(child: child!),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await MapLocationPickerPage.open(
                        context,
                        cityName: 'Kabul',
                      );
                    },
                    child: const Text('Open Map'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Map'));
        await tester.pumpAndSettle();

        expect(find.text('Use Your Location?'), findsOneWidget);
        await tester.tap(find.text('Allow'));
        await tester.pumpAndSettle();

        expect(fakeGeo.requestCalled, isTrue);
        expect(find.byType(MapLocationPickerPage), findsOneWidget);
        expect(find.text('Pick My Current Location'), findsOneWidget);
        expect(find.text('Confirm Location'), findsOneWidget);
        expect(find.textContaining('Lat:'), findsNothing);
        expect(find.textContaining('Lng:'), findsNothing);

        // Pin was automatically moved to user's current position after map loaded
        expect(fakeMaps.cameraUpdates, isNotEmpty);

        // Move user position and tap Pick My Current Location
        fakeGeo.currentPosition = _makePosition(34.5400, 69.2200);
        await tester.tap(find.text('Pick My Current Location'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Confirm Location'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.latitude, closeTo(34.5400, 0.0001));
        expect(result!.longitude, closeTo(69.2200, 0.0001));
      },
    );
  });
}
