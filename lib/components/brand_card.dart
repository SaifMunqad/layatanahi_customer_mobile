import 'package:flutter/material.dart';

/// Data model representing a recognized global or regional brand.
class BrandItem {
  final String id;
  final String name;
  final String tag;
  final String country;
  final String countryFlag;
  final String website;
  final IconData icon;
  final String description;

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

  factory BrandItem.fromServerJson(Map<String, dynamic> json) {
    final countryMap = json['country'] is Map
        ? Map<String, dynamic>.from(json['country'] as Map)
        : null;

    String countryCode = (json['country_code'] ??
            json['iso2'] ??
            countryMap?['code'] ??
            countryMap?['iso2'] ??
            countryMap?['country_code'] ??
            '')
        .toString()
        .trim();

    String rawCountry = '';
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
      rawCountry = _countryNameFromCode(countryCode) ?? countryCode.toUpperCase();
    }

    String rawFlag = (json['country_flag'] ??
            countryMap?['flag'] ??
            countryMap?['emoji'] ??
            '')
        .toString()
        .trim();
    if (rawFlag.isEmpty || rawFlag == 'null') {
      rawFlag = _flagFromCode(countryCode) ?? _flagFromCountryName(rawCountry) ?? '🌐';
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

  /// Master list of official brands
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

/// Vertically oriented Brand Card displaying origin country and official website instead of follow.
class BrandCard extends StatelessWidget {
  final BrandItem brand;
  final Color brandColor;
  final VoidCallback onTap;

  const BrandCard({
    super.key,
    required this.brand,
    this.brandColor = Colors.cyan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Brand Icon Halo
              CircleAvatar(
                radius: 26,
                backgroundColor: brandColor.withValues(alpha: 0.14),
                child: Icon(brand.icon, color: brandColor, size: 26),
              ),
              const SizedBox(height: 8),

              // Brand Name
              Text(
                brand.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),

              // Tag / Category
              Text(
                brand.tag,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const Spacer(),

              // Country Name with Flag (hidden if no country is known or generic 'Global')
              if (brand.country.trim().isNotEmpty &&
                  brand.country.trim().toLowerCase() != 'global')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: brandColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        brand.countryFlag,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          brand.country,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact single-line card representation of a [BrandItem] for the search dropdown.
///
/// Contains: brand logo/icon, brand name, and other values (verified flag, country, tag)
/// in ONE line with trailing chevron navigation.
class BrandSearchTile extends StatelessWidget {
  final BrandItem brand;
  final Color brandColor;
  final VoidCallback onTap;

  const BrandSearchTile({
    super.key,
    required this.brand,
    this.brandColor = Colors.cyan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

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
              // Logo / Icon
              CircleAvatar(
                radius: 14,
                backgroundColor: brandColor.withValues(alpha: 0.12),
                child: Icon(brand.icon, size: 16, color: brandColor),
              ),
              const SizedBox(width: 10),

              // Name and other values in one line
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        brand.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.verified_rounded, size: 13, color: Colors.green),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: brandColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${brand.countryFlag} ${brand.country}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: brandColor,
                        ),
                      ),
                    ),
                    if (brand.tag.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '• ${brand.tag}',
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

