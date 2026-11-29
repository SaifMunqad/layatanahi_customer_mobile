/// Delivery and shipment address saved by a customer.
class ShipmentAddress {
  /// Unique address identifier.
  final String id;

  /// Backend city identifier associated with this address.
  final int customerCityId;

  /// Recipient full name.
  final String recipientName;

  /// Recipient contact phone number.
  final String phoneNumber;

  /// Province name.
  final String province;

  /// City name.
  final String city;

  /// District or neighborhood (nahia) name.
  final String district;

  /// Primary street address line.
  final String streetAddress;

  /// Optional delivery instructions for the courier.
  final String? deliveryNotes;

  /// Address category tag (`'Home'`, `'Office'`, or `'Other'`).
  final String label;

  /// Whether this is the customer's default delivery address.
  final bool isDefault;

  /// Map pin latitude (`0` when unset).
  final double latitude;

  /// Map pin longitude (`0` when unset).
  final double longitude;

  /// Creates a [ShipmentAddress].
  const ShipmentAddress({
    required this.id,
    this.customerCityId = 0,
    required this.recipientName,
    required this.phoneNumber,
    this.province = 'Kabul',
    required this.city,
    required this.district,
    required this.streetAddress,
    this.deliveryNotes,
    this.label = 'Home',
    this.isDefault = false,
    this.latitude = 0,
    this.longitude = 0,
  });

  /// Whether non-zero map coordinates are attached to this address.
  bool get hasCoordinates => latitude != 0 || longitude != 0;

  /// Returns a copy of this address with updated fields.
  ShipmentAddress copyWith({
    String? id,
    int? customerCityId,
    String? recipientName,
    String? phoneNumber,
    String? province,
    String? city,
    String? district,
    String? streetAddress,
    String? deliveryNotes,
    String? label,
    bool? isDefault,
    double? latitude,
    double? longitude,
  }) {
    return ShipmentAddress(
      id: id ?? this.id,
      customerCityId: customerCityId ?? this.customerCityId,
      recipientName: recipientName ?? this.recipientName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      province: province ?? this.province,
      city: city ?? this.city,
      district: district ?? this.district,
      streetAddress: streetAddress ?? this.streetAddress,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      label: label ?? this.label,
      isDefault: isDefault ?? this.isDefault,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  /// Serializes this address to a SQLite-compatible map.
  Map<String, dynamic> toMap() => {
        'id': id,
        'customer_city_id': customerCityId,
        'recipient_name': recipientName,
        'phone_number': phoneNumber,
        'province': province,
        'city': city,
        'district': district,
        'street_address': district.isNotEmpty
            ? '$district, $streetAddress'
            : streetAddress,
        'tag': label,
        'is_default': isDefault ? 1 : 0,
        'latitude': latitude,
        'longitude': longitude,
        'delivery_notes': deliveryNotes,
      };

  /// Serializes this address losslessly for JSON cache persistence without
  /// mutating [streetAddress].
  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'customer_city_id': customerCityId,
        'recipient_name': recipientName,
        'phone_number': phoneNumber,
        'province': province,
        'city': city,
        'district': district,
        'street_address': streetAddress,
        'tag': label,
        'is_default': isDefault,
        'latitude': latitude,
        'longitude': longitude,
        'delivery_notes': deliveryNotes,
      };

  /// Parses a [ShipmentAddress] from a backend API response map.
  factory ShipmentAddress.fromApi(Map<String, dynamic> map) {
    final rawCityObj =
        map['customerCity'] ?? map['customer_city'] ?? map['city'];
    final city = rawCityObj is Map
        ? Map<String, dynamic>.from(rawCityObj)
        : <String, dynamic>{};
    final cityNameCandidates = [
      city['name'],
      city['city_name'],
      city['title'],
      city['name_en'],
      city['name_prs'],
      city['code'],
      if (map['city'] is String) map['city'],
      map['city_name'],
    ];
    final cityName = cityNameCandidates
        .map((e) => (e ?? '').toString().trim())
        .firstWhere((e) => e.isNotEmpty, orElse: () => '');

    return ShipmentAddress(
      id: map['id']?.toString() ?? '',
      customerCityId:
          int.tryParse(map['customer_city_id']?.toString() ?? '') ??
              int.tryParse(city['id']?.toString() ?? '') ??
              0,
      recipientName: map['recipient_name']?.toString() ??
          map['contact_name']?.toString() ??
          map['name']?.toString() ??
          map['full_name']?.toString() ??
          '',
      phoneNumber: map['phone']?.toString() ??
          map['phone_number']?.toString() ??
          map['mobile']?.toString() ??
          map['contact_phone']?.toString() ??
          '',
      province: map['province']?.toString() ??
          city['province']?.toString() ??
          'Kabul',
      city: cityName,
      district: map['district']?.toString() ??
          map['address_two']?.toString() ??
          map['area']?.toString() ??
          map['nahia']?.toString() ??
          '',
      streetAddress: map['address_one']?.toString() ??
          map['street_address']?.toString() ??
          map['address']?.toString() ??
          map['address_line_1']?.toString() ??
          '',
      deliveryNotes: map['delivery_instructions']?.toString() ??
          map['notes']?.toString() ??
          map['instructions']?.toString() ??
          map['delivery_notes']?.toString(),
      label: map['label']?.toString() ??
          map['tag']?.toString() ??
          map['type']?.toString() ??
          'Home',
      isDefault: map['is_default'] == true ||
          map['is_default'] == 1 ||
          map['is_default'] == '1' ||
          map['default'] == true ||
          map['default'] == 1,
      latitude: double.tryParse(
            map['latitude']?.toString() ?? map['lat']?.toString() ?? '',
          ) ??
          0,
      longitude: double.tryParse(
            map['longitude']?.toString() ??
                map['lng']?.toString() ??
                map['long']?.toString() ??
                '',
          ) ??
          0,
    );
  }

  /// Reconstructs a [ShipmentAddress] from a local SQLite row.
  factory ShipmentAddress.fromMap(Map<String, dynamic> map) {
    final rawAddress = (map['street_address'] ??
            map['streetAddress'] ??
            map['address_one'] ??
            map['address']) as String? ??
        '';
    return ShipmentAddress(
      id: map['id']?.toString() ?? '',
      customerCityId:
          int.tryParse(map['customer_city_id']?.toString() ?? '') ?? 0,
      recipientName: (map['recipient_name'] ??
              map['recipientName'] ??
              map['name']) as String? ??
          '',
      phoneNumber: (map['phone_number'] ??
              map['phoneNumber'] ??
              map['phone']) as String? ??
          '',
      province: map['province'] as String? ?? 'Kabul',
      city: map['city'] as String? ?? 'Kabul',
      district: map['district'] as String? ?? '',
      streetAddress: rawAddress,
      deliveryNotes: (map['delivery_notes'] ??
              map['deliveryNotes'] ??
              map['delivery_instructions'] ??
              map['notes']) as String?,
      label: (map['tag'] ?? map['label']) as String? ?? 'Home',
      isDefault: map['is_default'] == 1 ||
          map['is_default'] == true ||
          map['isDefault'] == true,
      latitude: double.tryParse(
            map['latitude']?.toString() ?? map['lat']?.toString() ?? '',
          ) ??
          0,
      longitude: double.tryParse(
            map['longitude']?.toString() ??
                map['lng']?.toString() ??
                map['long']?.toString() ??
                '',
          ) ??
          0,
    );
  }
}
