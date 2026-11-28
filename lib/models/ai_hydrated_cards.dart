import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/ai_hydrated_product_card.dart';
import 'package:layatanahi_mobile/models/brand_item.dart';
import 'package:layatanahi_mobile/models/business_item.dart';
import 'package:layatanahi_mobile/models/category_item.dart';

export 'package:layatanahi_mobile/models/ai_hydrated_product_card.dart';

/// Hydrated brand card model returned by batch card resolution.
class HydratedBrandCard {
  /// Brand identifier.
  final int id;

  /// Brand display name.
  final String name;

  /// Brand logo image URL.
  final String? logoUrl;

  /// Website or catalog URL.
  final String? url;

  /// Country of origin.
  final String? country;

  /// Specialty tag.
  final String? tag;

  /// Creates a [HydratedBrandCard].
  const HydratedBrandCard({
    required this.id,
    required this.name,
    this.logoUrl,
    this.url,
    this.country,
    this.tag,
  });

  /// Parses a [HydratedBrandCard] from JSON.
  factory HydratedBrandCard.fromJson(Map<String, dynamic> json) {
    return HydratedBrandCard(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? 'Brand').toString(),
      logoUrl: cleanAiImageUrl(
        json['logo_url']?.toString() ?? json['image']?.toString(),
      ),
      url: json['url']?.toString(),
      country: parseAiNamedValue(json['country']),
      tag: json['tag']?.toString(),
    );
  }

  /// Converts this hydrated card into a core [BrandItem].
  BrandItem toBrandItem() {
    return BrandItem(
      id: id.toString(),
      name: name,
      tag: (tag != null && tag!.trim().isNotEmpty)
          ? tag!.trim()
          : 'Official Brand',
      country: (country != null && country!.trim().isNotEmpty)
          ? country!.trim()
          : 'Global',
      countryFlag: '🌐',
      website: url ?? '',
      icon: Icons.verified_rounded,
      description: 'Official verified brand on Layatanahi.',
    );
  }
}

/// Hydrated category card model returned by batch card resolution.
class HydratedCategoryCard {
  /// Category identifier.
  final int id;

  /// Category display name.
  final String name;

  /// Optional parent category name.
  final String? parent;

  /// Cover image URL.
  final String? imageUrl;

  /// Catalog URL for the category.
  final String? url;

  /// Creates a [HydratedCategoryCard].
  const HydratedCategoryCard({
    required this.id,
    required this.name,
    this.parent,
    this.imageUrl,
    this.url,
  });

  /// Parses a [HydratedCategoryCard] from JSON.
  factory HydratedCategoryCard.fromJson(Map<String, dynamic> json) {
    return HydratedCategoryCard(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? json['title'] ?? 'Category').toString(),
      parent: parseAiNamedValue(json['parent']),
      imageUrl: cleanAiImageUrl(
        json['image_url']?.toString() ?? json['image']?.toString(),
      ),
      url: json['url']?.toString(),
    );
  }

  /// Converts this hydrated card into a core [CategoryItem].
  CategoryItem toCategoryItem() {
    return CategoryItem(
      id: id.toString(),
      title: name,
      count: 'Explore items',
      imageUrl: imageUrl,
    );
  }
}

/// Hydrated business branch card model returned by batch card resolution.
class HydratedBranchCard {
  /// Branch identifier.
  final int id;

  /// Branch display name.
  final String name;

  /// Physical address of the branch.
  final String address;

  /// Parent business display name.
  final String? businessName;

  /// Contact phone number.
  final String? phone;

  /// Branch thumbnail or logo URL.
  final String? imageUrl;

  /// Web URL for the branch.
  final String? url;

  /// City name where the branch is located.
  final String? city;

  /// Creates a [HydratedBranchCard].
  const HydratedBranchCard({
    required this.id,
    required this.name,
    required this.address,
    this.businessName,
    this.phone,
    this.imageUrl,
    this.url,
    this.city,
  });

  /// Parses a [HydratedBranchCard] from JSON.
  factory HydratedBranchCard.fromJson(Map<String, dynamic> json) {
    return HydratedBranchCard(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? json['branch_name'] ?? 'Store Branch').toString(),
      address: (json['address'] ?? '').toString(),
      businessName: parseAiNamedValue(json['business']) ??
          json['business_name']?.toString(),
      phone: json['phone']?.toString(),
      imageUrl: cleanAiImageUrl(
        json['image_url']?.toString() ?? json['image']?.toString(),
      ),
      url: json['url']?.toString(),
      city: parseAiNamedValue(json['city']),
    );
  }

  /// Converts this hydrated card into a [BusinessBranch].
  BusinessBranch toBusinessBranch() {
    final resolvedCity = (city != null && city!.trim().isNotEmpty)
        ? city!.trim()
        : (address.contains(',') ? address.split(',').last.trim() : 'Kabul');
    return BusinessBranch(
      id: id.toString(),
      name: name,
      address: address.isNotEmpty ? address : 'Central City, Afghanistan',
      phone: phone ?? '',
      workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
      city: resolvedCity,
    );
  }

  /// Converts this hydrated card into a parent [BusinessItem] wrapper.
  BusinessItem toBusinessItem() {
    final bName =
        businessName ?? (name.isNotEmpty ? name : 'Verified Business');
    final resolvedCity = (city != null && city!.trim().isNotEmpty)
        ? city!.trim()
        : (address.contains(',') ? address.split(',').last.trim() : 'Kabul');
    return BusinessItem(
      id: 'biz_$id',
      name: bName,
      category: 'Official Merchant',
      address: address.isNotEmpty ? address : 'Central City, Afghanistan',
      city: resolvedCity,
      icon: Icons.storefront_rounded,
      logoUrl: imageUrl,
      coverUrl: imageUrl,
      website: url ?? '',
      phone: phone ?? '',
      whatsapp: phone ?? '',
      description: 'Official partner and branch on Layatanahi.',
      isVerified: true,
      branches: [toBusinessBranch()],
    );
  }
}
