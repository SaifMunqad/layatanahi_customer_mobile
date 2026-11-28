import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';

/// Base customer shipment-info REST endpoint.
const String shipmentInfoEndpoint = '/v1/customer/shipment-info';

/// Public localized cities endpoint.
const String shipmentCitiesEndpoint = '/v1/customer/cities';

/// Resolves a localized display name from a city JSON map.
String shipmentCityDisplayName(Map<String, dynamic> city) {
  final id = int.tryParse(city['id']?.toString() ?? '');
  final name = [
    city['name'],
    city['city_name'],
    city['title'],
    city['name_en'],
    city['name_prs'],
    city['code'],
  ].map((e) => (e ?? '').toString().trim()).firstWhere(
        (e) => e.isNotEmpty,
        orElse: () => '',
      );
  if (name.isNotEmpty) return name;
  return id != null ? 'City #$id' : '';
}

/// Loads localized cities from `/v1/customer/cities`.
Future<({List<Map<String, dynamic>> cities, String? error})>
fetchShipmentCities() async {
  final response = await ApiService.instance.get(
    shipmentCitiesEndpoint,
    includeAuth: false,
  );
  final responseData = response.data;
  List? rawList;
  if (responseData is List) {
    rawList = responseData;
  } else if (responseData is Map) {
    final d = responseData['data'];
    if (d is List) {
      rawList = d;
    } else if (d is Map && d['data'] is List) {
      rawList = d['data'] as List;
    } else if (responseData['cities'] is List) {
      rawList = responseData['cities'] as List;
    }
  }
  if (response.isSuccess && rawList is List) {
    final cities = rawList
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .where((city) => int.tryParse(city['id']?.toString() ?? '') != null)
        .toList();
    return (cities: cities, error: null);
  }
  return (
    cities: <Map<String, dynamic>>[],
    error: response.message ?? 'Could not load available cities.',
  );
}

/// Fetches saved shipment addresses from the backend and updates [AppController].
Future<String?> fetchCustomerShipmentAddresses(
  List<Map<String, dynamic>> cities,
) async {
  if (!AppController.instance.isLoggedIn) {
    AppController.instance.replaceShipmentAddresses([]);
    return 'Sign in to view your shipment addresses.';
  }

  final response = await ApiService.instance.get(shipmentInfoEndpoint);
  if (!response.isSuccess) {
    AppLogService.instance.logError(
      'Could not load shipment addresses: ${response.message}',
      tag: 'ShipmentInfo',
      extra: {'endpoint': shipmentInfoEndpoint, 'status': response.statusCode},
    );
    AppController.instance.replaceShipmentAddresses([]);
    return response.message ?? 'Could not load shipment addresses.';
  }

  List? rawList;
  if (response.data is List) {
    rawList = response.data as List;
  } else if (response.data is Map) {
    final mapData = response.data as Map;
    if (mapData['data'] is List) {
      rawList = mapData['data'] as List;
    } else if (mapData['data'] is Map && mapData['data']['data'] is List) {
      rawList = mapData['data']['data'] as List;
    } else if (mapData['shipment_info'] is List) {
      rawList = mapData['shipment_info'] as List;
    } else if (mapData['addresses'] is List) {
      rawList = mapData['addresses'] as List;
    }
  }

  final addresses = rawList != null
      ? rawList
          .whereType<Map>()
          .map(
            (item) => ShipmentAddress.fromApi(Map<String, dynamic>.from(item)),
          )
          .map((addr) {
            if (addr.city.isEmpty || addr.city.contains('-')) {
              final matchedCity = cities.firstWhere(
                (c) =>
                    int.tryParse(c['id']?.toString() ?? '') ==
                    addr.customerCityId,
                orElse: () => {},
              );
              if (matchedCity.isNotEmpty) {
                final resolvedName = shipmentCityDisplayName(matchedCity);
                if (resolvedName.isNotEmpty) {
                  return addr.copyWith(city: resolvedName);
                }
              }
            }
            return addr;
          })
          .toList()
      : <ShipmentAddress>[];

  AppController.instance.replaceShipmentAddresses(addresses);
  return null;
}

/// Builds the minimal create or partial-update JSON payload for a shipment address.
Map<String, dynamic> buildShipmentAddressPayload({
  ShipmentAddress? existing,
  required int? selectedCityId,
  required String addressOne,
  required String instructions,
  required double? latitude,
  required double? longitude,
  required bool isDefault,
}) {
  if (existing == null) {
    return <String, dynamic>{
      'customer_city_id': ?selectedCityId,
      'address_one': addressOne,
      if (instructions.isNotEmpty) 'delivery_instructions': instructions,
      if (latitude != null && longitude != null) ...{
        'latitude': double.parse(latitude.toStringAsFixed(6)),
        'longitude': double.parse(longitude.toStringAsFixed(6)),
      },
      'is_default': isDefault,
    };
  }

  final payload = <String, dynamic>{};
  if (selectedCityId != null && selectedCityId != existing.customerCityId) {
    payload['customer_city_id'] = selectedCityId;
  }
  if (addressOne != existing.streetAddress.trim()) {
    payload['address_one'] = addressOne;
  }
  final prevNotes = (existing.deliveryNotes ?? '').trim();
  if (instructions != prevNotes) {
    payload['delivery_instructions'] =
        instructions.isEmpty ? null : instructions;
  }
  final prevLat = existing.hasCoordinates ? existing.latitude : null;
  final prevLng = existing.hasCoordinates ? existing.longitude : null;
  if (latitude != prevLat || longitude != prevLng) {
    payload['latitude'] =
        latitude != null ? double.parse(latitude.toStringAsFixed(6)) : null;
    payload['longitude'] =
        longitude != null ? double.parse(longitude.toStringAsFixed(6)) : null;
  }
  if (isDefault != existing.isDefault) {
    payload['is_default'] = isDefault;
  }
  return payload;
}
