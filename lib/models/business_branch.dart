/// Physical or operational branch belonging to a verified business.
class BusinessBranch {
  /// Unique branch identifier.
  final String id;

  /// Display name of the branch.
  final String name;

  /// Street address of the branch.
  final String address;

  /// Contact phone number for the branch.
  final String phone;

  /// Human-readable operating hours.
  final String workingHours;

  /// Optional WhatsApp contact number.
  final String? whatsapp;

  /// City where the branch is located.
  final String? city;

  /// Optional name of the branch manager.
  final String? managerName;

  /// Optional branch contact email address.
  final String? email;

  /// Whether the branch is currently open.
  final bool isOpenNow;

  /// Whether this branch is marked as the primary/main branch.
  final bool isMain;

  /// Services offered at this branch.
  final List<String> services;

  /// Creates a [BusinessBranch].
  const BusinessBranch({
    this.id = '',
    required this.name,
    required this.address,
    required this.phone,
    required this.workingHours,
    this.whatsapp,
    this.city,
    this.managerName,
    this.email,
    this.isOpenNow = true,
    this.isMain = false,
    this.services = const [
      'In-Store Pickup',
      'Official Warranty',
      'Customer Support Desk',
      'Cash & Card Payment',
    ],
  });

  /// Parses a [BusinessBranch] from a backend or cached map.
  factory BusinessBranch.fromMap(
    Map<String, dynamic> map, {
    String fallbackBusinessName = 'Business',
    String fallbackAddress = '',
    String fallbackPhone = '',
    String? fallbackWhatsapp,
    String fallbackCity = 'Kabul',
  }) {
    var resolvedCity = fallbackCity;
    final rawCity = map['city'];
    if (rawCity is Map) {
      resolvedCity =
          (rawCity['name'] ?? rawCity['title'] ?? fallbackCity).toString();
    } else if (rawCity != null && rawCity.toString().trim().isNotEmpty) {
      resolvedCity = rawCity.toString().trim();
    }

    final rawName =
        (map['name'] ?? map['branch_name'] ?? map['title'] ?? '').toString().trim();
    final rawAddress = (map['address'] ??
            map['address_one'] ??
            map['street_address'] ??
            map['location'] ??
            '')
        .toString()
        .trim();
    final rawPhone = [
      map['phone'],
      map['phone_number'],
      map['contact_phone'],
      fallbackPhone,
    ].map((e) => (e ?? '').toString().trim()).firstWhere(
          (e) => e.isNotEmpty,
          orElse: () => '',
        );
    final rawWhatsapp = [
      map['whatsapp'],
      fallbackWhatsapp,
      rawPhone,
    ].map((e) => (e ?? '').toString().trim()).firstWhere(
          (e) => e.isNotEmpty,
          orElse: () => '',
        );
    final rawHours = (map['working_hours'] ??
            map['workingHours'] ??
            map['hours'] ??
            'Sat - Thu: 8:30 AM - 7:00 PM')
        .toString()
        .trim();

    var parsedServices = const [
      'In-Store Pickup',
      'Official Warranty',
      'Customer Support Desk',
      'Cash & Card Payment',
    ];
    if (map['services'] is List && (map['services'] as List).isNotEmpty) {
      parsedServices =
          (map['services'] as List).map((e) => e.toString()).toList();
    }

    final isOpen = map['is_open'] == null && map['isOpenNow'] == null
        ? true
        : (map['is_open'] == true ||
            map['is_open'] == 1 ||
            map['isOpenNow'] == true ||
            map['isOpenNow'] == 1);

    final isMainBranch = map['is_main'] == true ||
        map['is_main'] == 1 ||
        map['isMain'] == true ||
        map['isMain'] == 1;

    final effectiveAddress = rawAddress.isNotEmpty
        ? rawAddress
        : (fallbackAddress.isNotEmpty
            ? fallbackAddress
            : '$resolvedCity, Afghanistan');

    return BusinessBranch(
      id: (map['id'] ?? map['branch_id'] ?? '').toString(),
      name: rawName.isNotEmpty ? rawName : '$fallbackBusinessName - Main Branch',
      address: effectiveAddress,
      phone: rawPhone,
      workingHours:
          rawHours.isNotEmpty ? rawHours : 'Sat - Thu: 8:30 AM - 7:00 PM',
      whatsapp: rawWhatsapp.isNotEmpty ? rawWhatsapp : null,
      city: resolvedCity,
      managerName:
          (map['manager_name'] ?? map['managerName'] ?? map['manager'])
              ?.toString(),
      email: map['email']?.toString(),
      isOpenNow: isOpen,
      isMain: isMainBranch,
      services: parsedServices,
    );
  }

  /// Serializes this branch to a map for persistence or transport.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'working_hours': workingHours,
      'whatsapp': whatsapp,
      'city': city,
      'manager_name': managerName,
      'email': email,
      'is_open': isOpenNow,
      'is_main': isMain,
      'services': services,
    };
  }
}
