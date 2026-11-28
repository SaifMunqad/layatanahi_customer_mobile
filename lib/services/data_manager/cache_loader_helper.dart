import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Maps a cached brand SQLite row [b] into a [BrandItem].
BrandItem brandFromDbRow(Map<String, dynamic> b) {
  final rawCountry = (b['country'] ?? '').toString().trim();
  final country = rawCountry.toLowerCase() == 'global' ? '' : rawCountry;
  final flag = (b['country_flag'] ?? '').toString().trim();
  return BrandItem(
    id: b['id']?.toString() ?? '',
    name: b['name']?.toString() ?? '',
    tag: b['category']?.toString() ?? 'Brand',
    country: country,
    countryFlag: flag.isNotEmpty ? flag : '🌐',
    website: '',
    icon: Icons.verified_rounded,
    description: 'Official brand on Layatanahi',
  );
}

/// Maps a cached business SQLite row [b] into a [BusinessItem], reconstructing
/// branches or synthesizing a default branch entry.
BusinessItem businessFromDbRow(Map<String, dynamic> b) {
  final id = b['id']?.toString() ?? '';
  final name = b['name']?.toString() ?? 'Business';
  final address = b['address']?.toString() ?? 'Central City, Afghanistan';
  final phone = b['phone']?.toString() ?? '';
  final whatsapp = b['whatsapp']?.toString() ?? phone;

  var parsedBranches = <BusinessBranch>[];
  final rawBranchesJson = b['branches_json']?.toString() ?? '';
  if (rawBranchesJson.isNotEmpty) {
    try {
      final decoded = jsonDecode(rawBranchesJson);
      final rawMaps = BusinessItem.extractBranchMaps(decoded);
      parsedBranches = rawMaps
          .map(
            (br) => BusinessBranch.fromMap(
              br,
              fallbackBusinessName: name,
              fallbackAddress: address,
              fallbackPhone: phone,
              fallbackWhatsapp: whatsapp,
              fallbackCity: 'Kabul',
            ),
          )
          .toList();
    } catch (_) {}
  }

  if (parsedBranches.isEmpty) {
    parsedBranches = [
      BusinessBranch(
        id: id.isNotEmpty ? 'fallback_$id' : 'fallback_main',
        name: '$name - Main Branch',
        address: '$address, Kabul',
        phone: phone,
        whatsapp: whatsapp.isNotEmpty ? whatsapp : null,
        workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
        city: 'Kabul',
      ),
    ];
  }

  return BusinessItem(
    id: id,
    name: name,
    category: b['category']?.toString() ?? 'Official Merchant',
    address: address,
    city: 'Kabul',
    icon: Icons.storefront_rounded,
    logoUrl: ApiConfig.resolveImageUrl(b['avatar_url']?.toString()),
    coverUrl: ApiConfig.resolveImageUrl(b['cover_url']?.toString()),
    website: b['website']?.toString() ?? '',
    phone: phone,
    whatsapp: whatsapp,
    description: b['description']?.toString() ?? '',
    isVerified: b['verified'] == 1,
    branches: parsedBranches,
  );
}

/// Converts a [BusinessItem] into a map suitable for `AppDatabase.cacheBusinesses`.
Map<String, dynamic> businessToCacheRow(BusinessItem b) => {
  'id': b.id,
  'name': b.name,
  'category': b.category,
  'rating': 5.0,
  'isVerified': b.isVerified,
  'avatarUrl': b.logoUrl,
  'coverUrl': b.coverUrl,
  'description': b.description,
  'address': b.address,
  'phone': b.phone,
  'whatsapp': b.whatsapp,
  'website': b.website,
  'branches': b.branches.map((br) => br.toMap()).toList(),
};

/// Resolves the best matching [BusinessItem] for [product] from
/// [cachedBusinesses], or builds a fallback merchant entry.
BusinessItem resolveBusinessForCachedProduct(
  Product product,
  List<BusinessItem> cachedBusinesses,
) {
  final targetId = product.businessId?.trim() ?? '';
  final rawSeller = product.sellerBusiness.trim();
  final targetName = rawSeller.toLowerCase();

  if (targetId.isNotEmpty) {
    for (final b in cachedBusinesses) {
      if (b.id == targetId) {
        return b;
      }
    }
  }

  if (targetName.isNotEmpty) {
    for (final b in cachedBusinesses) {
      if (b.name.toLowerCase().trim() == targetName) {
        return b;
      }
    }
    for (final b in cachedBusinesses) {
      for (final br in b.branches) {
        if (br.name.toLowerCase().trim() == targetName) {
          return b;
        }
      }
    }
    for (final b in cachedBusinesses) {
      final bLower = b.name.toLowerCase().trim();
      if (bLower.isNotEmpty &&
          (targetName.contains(bLower) || bLower.contains(targetName))) {
        return b;
      }
    }
  }

  final cleanName = rawSeller.isNotEmpty
      ? rawSeller.split(' - ').first.trim()
      : 'Layatanahi Store';

  return BusinessItem(
    id: targetId,
    name: cleanName.isNotEmpty ? cleanName : 'Layatanahi Store',
    category: 'Official Merchant',
    address: 'Kabul, Afghanistan',
    city: 'Kabul',
    icon: Icons.storefront_rounded,
    logoUrl: product.sellerAvatarUrl,
    coverUrl: product.sellerAvatarUrl,
    website: '',
    phone: '',
    whatsapp: '',
    description: '',
    isVerified: true,
    branches: const [],
  );
}

/// Normalizes any [Product.sellerBusiness] holding a branch name to its parent
/// business name. Returns `null` if no product changed.
List<Product>? normalizeProductBusinessNames(
  List<Product> products,
  List<BusinessItem> businesses,
) {
  if (businesses.isEmpty || products.isEmpty) {
    return null;
  }
  var changed = false;
  final updated = products.map((p) {
    final sLower = p.sellerBusiness.toLowerCase().trim();
    if (sLower.isEmpty) {
      return p;
    }
    if (businesses.any((b) => b.name.toLowerCase().trim() == sLower)) {
      return p;
    }
    for (final b in businesses) {
      final bLower = b.name.toLowerCase().trim();
      final matchesBranch = b.branches.any(
        (br) => br.name.toLowerCase().trim() == sLower,
      );
      if (matchesBranch || (bLower.isNotEmpty && sLower.startsWith(bLower))) {
        changed = true;
        return p.copyWith(
          sellerBusiness: b.name,
          businessId: p.businessId ?? (b.id.isNotEmpty ? b.id : null),
          sellerAvatarUrl: p.sellerAvatarUrl ?? b.logoUrl,
        );
      }
    }
    return p;
  }).toList();
  return changed ? updated : null;
}
