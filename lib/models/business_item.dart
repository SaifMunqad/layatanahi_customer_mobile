import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/business_branch.dart';
import 'package:layatanahi_mobile/models/business_sample_data.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';

export 'package:layatanahi_mobile/models/business_branch.dart';

/// Registered merchant or business profile on Layatanahi.
class BusinessItem {
  /// Unique business identifier.
  final String id;

  /// Display name of the business.
  final String name;

  /// Business category or sector label.
  final String category;

  /// Primary street address.
  final String address;

  /// City where the business is headquartered.
  final String city;

  /// Fallback icon shown when no logo URL is present.
  final IconData icon;

  /// Optional business logo URL.
  final String? logoUrl;

  /// Optional cover banner URL.
  final String? coverUrl;

  /// Official website domain or URL.
  final String website;

  /// Primary phone number.
  final String phone;

  /// Primary WhatsApp contact number.
  final String whatsapp;

  /// Short description of the business.
  final String description;

  /// Whether the business has been verified by Layatanahi.
  final bool isVerified;

  /// Operational branches associated with this business.
  final List<BusinessBranch> branches;

  /// Creates a [BusinessItem].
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

  /// Returns a copy of this business with updated fields.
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

  /// Extracts a list of raw branch maps from supported backend response shapes.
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

  /// Parses a [BusinessItem] from a backend JSON payload.
  factory BusinessItem.fromServerJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final img =
        (json['image'] ?? json['logo'] ?? json['avatar_url'])?.toString();
    final cover =
        (json['cover_image'] ?? json['cover_url'] ?? img)?.toString();
    final name =
        (json['name'] ?? json['business_name'] ?? 'Business').toString().trim();
    final phone =
        (json['phone'] ?? json['phone_number'] ?? '').toString().trim();
    final rawWhatsapp = (json['whatsapp'] ?? '').toString().trim();
    final whatsapp = rawWhatsapp.isNotEmpty ? rawWhatsapp : phone;
    final rawAddress =
        (json['address'] ?? json['address_one'] ?? '').toString().trim();
    var city = 'Kabul';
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
    var branchesList = rawBranchMaps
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
      logoUrl: ApiConfig.resolveImageUrl(img),
      coverUrl: ApiConfig.resolveImageUrl(cover),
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

  /// Master list of sample verified businesses used as fallback or in tests.
  static const List<BusinessItem> sampleBusinesses = sampleBusinessItems;
}
