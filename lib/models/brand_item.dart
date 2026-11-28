import 'package:flutter/material.dart';

/// Recognized global or regional brand listed on Layatanahi.
class BrandItem {
  /// Unique brand identifier.
  final String id;

  /// Display name of the brand.
  final String name;

  /// Category or specialty tag for the brand.
  final String tag;

  /// Country of origin display name.
  final String country;

  /// Emoji flag representing [country].
  final String countryFlag;

  /// Official website URL or domain.
  final String website;

  /// Icon representing the brand when no custom logo is used.
  final IconData icon;

  /// Short summary describing the brand.
  final String description;

  /// Creates a [BrandItem].
  const BrandItem({
    required this.id,
    required this.name,
    required this.tag,
    required this.country,
    required this.countryFlag,
    required this.website,
    required this.icon,
    required this.description,
  });

  /// Parses a [BrandItem] from a backend JSON payload.
  factory BrandItem.fromServerJson(Map<String, dynamic> json) {
    final countryMap = json['country'] is Map
        ? Map<String, dynamic>.from(json['country'] as Map)
        : null;

    final countryCode = (json['country_code'] ??
            json['iso2'] ??
            countryMap?['code'] ??
            countryMap?['iso2'] ??
            countryMap?['country_code'] ??
            '')
        .toString()
        .trim();

    var rawCountry = '';
    if (countryMap != null) {
      rawCountry = (countryMap['name'] ??
              countryMap['title'] ??
              countryMap['country_name'] ??
              countryMap['en_name'] ??
              countryMap['label'] ??
              '')
          .toString()
          .trim();
    } else if (json['country'] != null) {
      rawCountry = json['country'].toString().trim();
    }

    if (rawCountry.isEmpty || rawCountry == 'null') {
      rawCountry = (json['country_name'] ??
              json['origin_country'] ??
              json['country_of_origin'] ??
              json['origin'] ??
              json['made_in'] ??
              '')
          .toString()
          .trim();
    }
    if (rawCountry == 'null' || rawCountry.toLowerCase() == 'global') {
      rawCountry = '';
    }
    if (rawCountry.isEmpty && countryCode.isNotEmpty) {
      rawCountry =
          _countryNameFromCode(countryCode) ?? countryCode.toUpperCase();
    }

    var rawFlag = (json['country_flag'] ??
            countryMap?['flag'] ??
            countryMap?['emoji'] ??
            '')
        .toString()
        .trim();
    if (rawFlag.isEmpty || rawFlag == 'null') {
      rawFlag =
          _flagFromCode(countryCode) ?? _flagFromCountryName(rawCountry) ?? '🌐';
    }

    return BrandItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Brand').toString(),
      tag: (json['tag'] ?? json['category'] ?? 'Official Brand').toString(),
      country: rawCountry,
      countryFlag: rawFlag,
      website: (json['website'] ?? '').toString(),
      icon: Icons.verified_rounded,
      description:
          (json['description'] ?? 'Verified official brand on Layatanahi.')
              .toString(),
    );
  }

  static String? _flagFromCode(String code) {
    final upper = code.trim().toUpperCase();
    if (upper.length != 2) return null;
    final c1 = upper.codeUnitAt(0);
    final c2 = upper.codeUnitAt(1);
    if (c1 < 65 || c1 > 90 || c2 < 65 || c2 > 90) return null;
    return String.fromCharCodes([0x1F1E6 + (c1 - 65), 0x1F1E6 + (c2 - 65)]);
  }

  static String? _flagFromCountryName(String name) {
    switch (name.trim().toLowerCase()) {
      case 'afghanistan':
        return '🇦🇫';
      case 'united states':
      case 'usa':
      case 'us':
        return '🇺🇸';
      case 'china':
        return '🇨🇳';
      case 'japan':
        return '🇯🇵';
      case 'south korea':
      case 'korea':
        return '🇰🇷';
      case 'germany':
        return '🇩🇪';
      case 'united kingdom':
      case 'uk':
        return '🇬🇧';
      case 'france':
        return '🇫🇷';
      case 'italy':
        return '🇮🇹';
      case 'switzerland':
        return '🇨🇭';
      case 'turkey':
      case 'türkiye':
        return '🇹🇷';
      case 'india':
        return '🇮🇳';
      case 'pakistan':
        return '🇵🇰';
      case 'iran':
        return '🇮🇷';
      case 'united arab emirates':
      case 'uae':
        return '🇦🇪';
      case 'saudi arabia':
        return '🇸🇦';
      case 'hong kong':
        return '🇭🇰';
      case 'taiwan':
        return '🇹🇼';
      case 'canada':
        return '🇨🇦';
      case 'netherlands':
        return '🇳🇱';
      case 'spain':
        return '🇪🇸';
      case 'sweden':
        return '🇸🇪';
      default:
        return null;
    }
  }

  static String? _countryNameFromCode(String code) {
    switch (code.trim().toUpperCase()) {
      case 'AF':
        return 'Afghanistan';
      case 'US':
        return 'United States';
      case 'CN':
        return 'China';
      case 'JP':
        return 'Japan';
      case 'KR':
        return 'South Korea';
      case 'DE':
        return 'Germany';
      case 'GB':
      case 'UK':
        return 'United Kingdom';
      case 'FR':
        return 'France';
      case 'IT':
        return 'Italy';
      case 'CH':
        return 'Switzerland';
      case 'TR':
        return 'Turkey';
      case 'IN':
        return 'India';
      case 'PK':
        return 'Pakistan';
      case 'IR':
        return 'Iran';
      case 'AE':
        return 'United Arab Emirates';
      case 'SA':
        return 'Saudi Arabia';
      case 'HK':
        return 'Hong Kong';
      case 'TW':
        return 'Taiwan';
      case 'CA':
        return 'Canada';
      default:
        return null;
    }
  }

  /// Master list of sample official brands used as fallback or in tests.
  static const List<BrandItem> sampleBrands = [
    BrandItem(
      id: 'brand_apple',
      name: 'Apple',
      tag: 'Consumer Electronics',
      country: 'United States',
      countryFlag: '🇺🇸',
      website: 'www.apple.com',
      icon: Icons.apple_rounded,
      description:
          'Designer and manufacturer of iPhone, Mac, Apple Watch, and iOS ecosystem products.',
    ),
    BrandItem(
      id: 'brand_samsung',
      name: 'Samsung',
      tag: 'Smart Devices & Screens',
      country: 'South Korea',
      countryFlag: '🇰🇷',
      website: 'www.samsung.com',
      icon: Icons.smartphone_rounded,
      description:
          'Global innovator in Galaxy mobile devices, OLED screens, microchips, and smart home appliances.',
    ),
    BrandItem(
      id: 'brand_sony',
      name: 'Sony',
      tag: 'Audio & Entertainment',
      country: 'Japan',
      countryFlag: '🇯🇵',
      website: 'www.sony.com',
      icon: Icons.headphones_rounded,
      description:
          'Industry benchmark for noise-canceling headphones, Alpha mirrorless cameras, and PlayStation.',
    ),
    BrandItem(
      id: 'brand_nike',
      name: 'Nike',
      tag: 'Athletic Wear & Footwear',
      country: 'United States',
      countryFlag: '🇺🇸',
      website: 'www.nike.com',
      icon: Icons.sports_soccer_rounded,
      description:
          'World premier footwear and performance athletic apparel designer for global champions.',
    ),
    BrandItem(
      id: 'brand_adidas',
      name: 'Adidas',
      tag: 'Sportswear & Originals',
      country: 'Germany',
      countryFlag: '🇩🇪',
      website: 'www.adidas.com',
      icon: Icons.sports_tennis_rounded,
      description:
          'Iconic sportswear manufacturer celebrating street culture, classic sneakers, and tournament athletic gear.',
    ),
    BrandItem(
      id: 'brand_keychron',
      name: 'Keychron',
      tag: 'Mechanical Keyboards',
      country: 'Hong Kong',
      countryFlag: '🇭🇰',
      website: 'www.keychron.com',
      icon: Icons.keyboard_rounded,
      description:
          'Maker of wireless custom mechanical keyboards crafted with full CNC aluminum and QMK/VIA customization.',
    ),
    BrandItem(
      id: 'brand_logitech',
      name: 'Logitech',
      tag: 'Computer Peripherals',
      country: 'Switzerland',
      countryFlag: '🇨🇭',
      website: 'www.logitech.com',
      icon: Icons.mouse_rounded,
      description:
          'Swiss engineering pioneer producing high-precision mice, ergonomic keyboards, and workspace tools.',
    ),
    BrandItem(
      id: 'brand_dell',
      name: 'Dell Technologies',
      tag: 'Computing & Hardware',
      country: 'United States',
      countryFlag: '🇺🇸',
      website: 'www.dell.com',
      icon: Icons.laptop_rounded,
      description:
          'Global computer hardware enterprise known for XPS laptops, UltraSharp displays, and servers.',
    ),
  ];
}
