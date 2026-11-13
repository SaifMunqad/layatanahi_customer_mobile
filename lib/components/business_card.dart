import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';

/// Branch representation for a verified business.
class BusinessBranch {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String workingHours;
  final String? whatsapp;
  final String? city;
  final String? managerName;
  final String? email;
  final bool isOpenNow;
  final List<String> services;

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
    this.services = const [
      'In-Store Pickup',
      'Official Warranty',
      'Customer Support Desk',
      'Cash & Card Payment',
    ],
  });

  factory BusinessBranch.fromMap(
    Map<String, dynamic> map, {
    String fallbackBusinessName = 'Business',
    String fallbackAddress = '',
    String fallbackPhone = '',
    String? fallbackWhatsapp,
    String fallbackCity = 'Kabul',
  }) {
    String resolvedCity = fallbackCity;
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
    final rawPhone = (map['phone'] ??
            map['phone_number'] ??
            map['contact_phone'] ??
            fallbackPhone)
        .toString()
        .trim();
    final rawWhatsapp =
        (map['whatsapp'] ?? fallbackWhatsapp ?? rawPhone).toString().trim();
    final rawHours = (map['working_hours'] ??
            map['workingHours'] ??
            map['hours'] ??
            'Sat - Thu: 8:30 AM - 7:00 PM')
        .toString()
        .trim();

    List<String> parsedServices = const [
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
      services: parsedServices,
    );
  }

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
      'services': services,
    };
  }
}

/// Data model representing a registered merchant/business.
class BusinessItem {
  final String id;
  final String name;
  final String category;
  final String address;
  final String city;
  final IconData icon;
  final String? logoUrl;
  final String? coverUrl;
  final String website;
  final String phone;
  final String whatsapp;
  final String description;
  final bool isVerified;
  final List<BusinessBranch> branches;

  const BusinessItem({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.city,
    required this.icon,
    this.logoUrl,
    this.coverUrl,
    required this.website,
    required this.phone,
    required this.whatsapp,
    required this.description,
    this.isVerified = true,
    required this.branches,
  });

  BusinessItem copyWith({
    String? id,
    String? name,
    String? category,
    String? address,
    String? city,
    IconData? icon,
    String? logoUrl,
    String? coverUrl,
    String? website,
    String? phone,
    String? whatsapp,
    String? description,
    bool? isVerified,
    List<BusinessBranch>? branches,
  }) {
    return BusinessItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      address: address ?? this.address,
      city: city ?? this.city,
      icon: icon ?? this.icon,
      logoUrl: logoUrl ?? this.logoUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      website: website ?? this.website,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      description: description ?? this.description,
      isVerified: isVerified ?? this.isVerified,
      branches: branches ?? this.branches,
    );
  }

  /// Extracts a list of raw branch maps from various backend response shapes.
  static List<Map<String, dynamic>> extractBranchMaps(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (raw is Map) {
      for (final key in const [
        'branches',
        'business_branches',
        'locations',
        'store_branches',
        'data',
      ]) {
        final nested = raw[key];
        if (nested is List) {
          return nested
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        if (nested is Map && nested['data'] is List) {
          return (nested['data'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    }
    return const [];
  }

  factory BusinessItem.fromServerJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final img = (json['image'] ?? json['logo'] ?? json['avatar_url'])?.toString();
    final cover = (json['cover_image'] ?? json['cover_url'] ?? img)?.toString();
    final name =
        (json['name'] ?? json['business_name'] ?? 'Business').toString().trim();
    final phone =
        (json['phone'] ?? json['phone_number'] ?? '').toString().trim();
    final whatsapp =
        (json['whatsapp'] ?? phone).toString().trim();
    final rawAddress =
        (json['address'] ?? json['address_one'] ?? '').toString().trim();
    String city = 'Kabul';
    if (json['city'] is Map) {
      city = (json['city']['name'] ?? 'Kabul').toString();
    } else if (json['city'] != null &&
        json['city'].toString().trim().isNotEmpty) {
      city = json['city'].toString().trim();
    }
    final effectiveAddress =
        rawAddress.isNotEmpty ? rawAddress : 'Central City, Afghanistan';
    final website = (json['website'] ?? '').toString().trim();

    final rawBranchMaps = extractBranchMaps(json);
    List<BusinessBranch> branchesList = rawBranchMaps
        .map(
          (br) => BusinessBranch.fromMap(
            br,
            fallbackBusinessName: name,
            fallbackAddress: effectiveAddress,
            fallbackPhone: phone,
            fallbackWhatsapp: whatsapp,
            fallbackCity: city,
          ),
        )
        .toList();

    if (branchesList.isEmpty) {
      branchesList = [
        BusinessBranch(
          id: id.isNotEmpty ? 'fallback_$id' : 'fallback_main',
          name: '$name - Main Branch',
          address: '$effectiveAddress, $city',
          phone: phone,
          whatsapp: whatsapp.isNotEmpty ? whatsapp : null,
          workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
          city: city,
        ),
      ];
    }

    return BusinessItem(
      id: id,
      name: name,
      category: (json['category'] is Map
              ? (json['category']['name'] ?? 'Official Merchant')
              : (json['category'] ?? 'Official Merchant'))
          .toString(),
      address: effectiveAddress,
      city: city,
      icon: Icons.storefront_rounded,
      logoUrl: img,
      coverUrl: cover,
      website: website,
      phone: phone,
      whatsapp: whatsapp,
      description:
          (json['full_name'] ?? json['description'] ?? name).toString(),
      isVerified: json['is_verified'] == null
          ? true
          : (json['is_verified'] == true || json['is_verified'] == 1),
      branches: branchesList,
    );
  }

  /// Master list of verified businesses
  static const List<BusinessItem> sampleBusinesses = [
    BusinessItem(
      id: 'b1',
      name: 'Kabul Tech Hub',
      category: 'Electronics & Computing',
      address: 'Street 4, Shar-e-Naw',
      city: 'Kabul',
      icon: Icons.computer_rounded,
      website: 'www.kabultechhub.af',
      phone: '+93 700 123 456',
      whatsapp: '+93 799 123 456',
      description:
          'Premier supplier of certified computers, hardware, audio gear, and electronic accessories in Afghanistan.',
      branches: [
        BusinessBranch(
          name: 'Shar-e-Naw Flagship Store',
          address: 'Street 4, Shar-e-Naw, Kabul',
          phone: '+93 700 123 456',
          workingHours: 'Sat - Thu: 8:00 AM - 7:00 PM',
        ),
        BusinessBranch(
          name: 'Kote Sangi Tech Branch',
          address: 'Mirwais Maidan, Kabul',
          phone: '+93 700 123 457',
          workingHours: 'Sat - Thu: 8:30 AM - 6:30 PM',
        ),
        BusinessBranch(
          name: 'Mazar City Hub',
          address: 'Darwaza-e-Balkh, Mazar-i-Sharif',
          phone: '+93 700 123 458',
          workingHours: 'Sat - Thu: 9:00 AM - 6:00 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b2',
      name: 'Pamir Silk & Textiles',
      category: 'Traditional & Modern Apparel',
      address: 'Jadeh Behzad, City Center',
      city: 'Herat',
      icon: Icons.texture_rounded,
      website: 'www.pamirsilk.af',
      phone: '+93 700 234 567',
      whatsapp: '+93 799 234 567',
      description:
          'Authentic handcrafted Afghan textiles, modern fashion, and premium silk garments tailored with classic embroidery.',
      branches: [
        BusinessBranch(
          name: 'Herat Main Boutique',
          address: 'Jadeh Behzad, City Center, Herat',
          phone: '+93 700 234 567',
          workingHours: 'Sat - Thu: 9:00 AM - 7:00 PM',
        ),
        BusinessBranch(
          name: 'Kabul Fashion Showroom',
          address: 'Wazir Akbar Khan, Kabul',
          phone: '+93 700 234 568',
          workingHours: 'Sat - Thu: 9:30 AM - 6:30 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b3',
      name: 'Hindukush Organic Goods',
      category: 'Fresh Groceries & Dry Fruits',
      address: 'Rawza Plaza',
      city: 'Mazar-i-Sharif',
      icon: Icons.eco_rounded,
      website: 'www.hindukushorganic.af',
      phone: '+93 700 345 678',
      whatsapp: '+93 799 345 678',
      description:
          '100% natural, certified organic dry fruits, saffron, wild mountain honey, and specialty groceries from northern Afghanistan.',
      branches: [
        BusinessBranch(
          name: 'Mazar Central Store',
          address: 'Rawza Plaza, Mazar-i-Sharif',
          phone: '+93 700 345 678',
          workingHours: 'Sat - Thu: 7:30 AM - 8:00 PM',
        ),
        BusinessBranch(
          name: 'Kabul Distribution Center',
          address: 'Karte Parwan, Kabul',
          phone: '+93 700 345 679',
          workingHours: 'Sat - Thu: 8:00 AM - 7:30 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b4',
      name: 'Ariana Home Furnishings',
      category: 'Handcrafted Carpets & Decor',
      address: 'Main Boulevard, Wazir Akbar Khan',
      city: 'Kabul',
      icon: Icons.chair_rounded,
      website: 'www.arianahome.af',
      phone: '+93 700 456 789',
      whatsapp: '+93 799 456 789',
      description:
          'Award-winning hand-woven Afghan carpets, luxury walnut furniture, and authentic cultural living room decor.',
      branches: [
        BusinessBranch(
          name: 'Wazir Akbar Khan Gallery',
          address: 'Main Boulevard, Wazir Akbar Khan, Kabul',
          phone: '+93 700 456 789',
          workingHours: 'Sat - Thu: 9:00 AM - 6:30 PM',
        ),
        BusinessBranch(
          name: 'Herat Heritage Workshop',
          address: 'Shahr-e-Naw, Herat',
          phone: '+93 700 456 790',
          workingHours: 'Sat - Thu: 9:00 AM - 6:00 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b5',
      name: 'TechDepot Electronics',
      category: 'Cameras, Audio & Gaming',
      address: 'Ansari Square, Shar-e-Naw',
      city: 'Kabul',
      icon: Icons.headphones_rounded,
      website: 'www.techdepot.af',
      phone: '+93 700 567 890',
      whatsapp: '+93 799 567 890',
      description:
          'Specialist digital imaging, studio headphones, ergonomic accessories, and high-performance gaming gear.',
      branches: [
        BusinessBranch(
          name: 'Ansari Center Branch',
          address: 'Ansari Square, Shar-e-Naw, Kabul',
          phone: '+93 700 567 890',
          workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
        ),
      ],
    ),
    BusinessItem(
      id: 'b6',
      name: 'AutoPro Parts & Accessories',
      category: 'Automotive & Maintenance',
      address: 'Airport Road',
      city: 'Kabul',
      icon: Icons.directions_car_rounded,
      website: 'www.autopro.af',
      phone: '+93 700 678 901',
      whatsapp: '+93 799 678 901',
      description:
          'Official supplier of genuine vehicle maintenance components, performance tires, automotive diagnostics, and GPS systems.',
      branches: [
        BusinessBranch(
          name: 'Airport Road Superstore',
          address: 'Airport Road, Kabul',
          phone: '+93 700 678 901',
          workingHours: 'Sat - Thu: 8:00 AM - 6:00 PM',
        ),
        BusinessBranch(
          name: 'Jalalabad Road Service Hub',
          address: 'Industrial District, Jalalabad Road, Kabul',
          phone: '+93 700 678 902',
          workingHours: 'Sat - Thu: 8:00 AM - 5:30 PM',
        ),
      ],
    ),
  ];
}

/// Vertically oriented Business Card.
///
/// Features:
/// - Prominent circular logo/icon with brand accent
/// - Business Name with verified checkmark badge
/// - Category badge pill
/// - Address with location pin icon
/// - "View" button opening the full Business View Page
/// - Optimized for responsive 2 (phone portrait), 3 (phone landscape & tablet portrait), and 4 (tablet landscape) column grids.
class BusinessCard extends StatelessWidget {
  final BusinessItem business;
  final Color brandColor;
  final VoidCallback onView;

  const BusinessCard({
    super.key,
    required this.business,
    this.brandColor = Colors.cyan,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onView,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top Logo with subtle halo
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: brandColor.withValues(alpha: 0.14),
                    child: Icon(business.icon, color: brandColor, size: 28),
                  ),
                  if (business.isVerified)
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: brandColor,
                        size: 16,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Business Name
              Text(
                business.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),

              // Category Label
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  business.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: brandColor,
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Address with location icon
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 13,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      '${business.address}, ${business.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),

              // View Button
              SizedBox(
                width: double.infinity,
                height: 34,
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    foregroundColor: brandColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: onView,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n?.view ?? 'View',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fully featured card for a verified [BusinessBranch], matching the styling
/// of the branch listings on the main Business Detail and Branch pages.
///
/// Displays:
/// - Prominent storefront avatar with halo and brand color tint
/// - Branch name with optional parent business badge
/// - "Open Now" / operating status pill and "View Branch" arrow pill
/// - Physical address with location pin icon
/// - Operating hours with schedule icon
/// - Direct phone call action button with phone icon
class BusinessBranchCard extends StatelessWidget {
  final BusinessBranch branch;
  final String? businessName;
  final BusinessItem? business;
  final Color brandColor;
  final VoidCallback? onTap;
  final VoidCallback? onCall;

  const BusinessBranchCard({
    super.key,
    required this.branch,
    this.businessName,
    this.business,
    this.brandColor = Colors.cyan,
    this.onTap,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final effectiveBusinessName = business?.name ?? businessName;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      elevation: isDark ? 0 : 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header: Avatar + Branch Name & Parent Biz + Actions
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: brandColor.withValues(alpha: 0.12),
                    child: Icon(
                      business?.icon ?? Icons.storefront_rounded,
                      size: 20,
                      color: brandColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          branch.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (effectiveBusinessName != null && effectiveBusinessName.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  effectiveBusinessName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: brandColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 3),
                              Icon(
                                Icons.check_circle_rounded,
                                size: 12,
                                color: brandColor,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (branch.isOpenNow)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n?.openNow ?? 'Open Now',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: brandColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n?.viewBranch ?? 'View',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: brandColor,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                          size: 14,
                          color: brandColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 2. Physical Address with pin
              if (branch.address.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        branch.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),

              // 3. Working Hours & Phone Call
              Row(
                children: [
                  Icon(
                    Icons.schedule_outlined,
                    size: 13,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      branch.workingHours,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ),
                  if (branch.phone.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: onCall ??
                          () => ExternalLauncherService.makePhoneCall(context, branch.phone),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.call_outlined,
                              size: 13,
                              color: brandColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              branch.phone,
                              style: TextStyle(
                                fontSize: 11,
                                color: brandColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact single-line card representation of a [BusinessBranch] for the search dropdown.
///
/// Contains: logo/storefront avatar, branch name, and other values (parent business,
/// city/address, open indicator) in ONE line with trailing chevron navigation.
class BusinessBranchSearchTile extends StatelessWidget {
  final BusinessBranch branch;
  final String? businessName;
  final Color brandColor;
  final VoidCallback onTap;

  const BusinessBranchSearchTile({
    super.key,
    required this.branch,
    this.businessName,
    this.brandColor = Colors.cyan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final effectiveBiz = businessName ?? branch.city;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              // Logo / Storefront avatar
              CircleAvatar(
                radius: 14,
                backgroundColor: brandColor.withValues(alpha: 0.12),
                child: Icon(Icons.storefront_rounded, size: 16, color: brandColor),
              ),
              const SizedBox(width: 8),

              // Name and other values in one line
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        branch.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (effectiveBiz != null && effectiveBiz.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: brandColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          effectiveBiz,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: brandColor,
                          ),
                        ),
                      ),
                    ],
                    if (branch.address.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '• ${branch.address}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Trailing chevron
              Icon(
                isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                size: 18,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

