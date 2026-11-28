import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';

/// Header card displaying a brand's verified badge, origin country,
/// clickable official website link, and description.
class BrandProfileHeaderCard extends StatelessWidget {
  /// Brand whose profile metadata is displayed.
  final BrandItem brand;

  /// Accent color applied to the avatar and website link.
  final Color brandColor;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Creates a [BrandProfileHeaderCard].
  const BrandProfileHeaderCard({
    super.key,
    required this.brand,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      borderColor: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: brandColor.withValues(alpha: 0.15),
                child: Icon(brand.icon, color: brandColor, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            brand.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified_rounded,
                          color: Colors.green,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          brand.countryFlag,
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n?.originCountry(brand.country) ??
                              'Origin: ${brand.country}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => ExternalLauncherService.openWebsite(
                        context,
                        brand.website,
                        title: brand.name,
                        brandColor: brandColor,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.language_rounded,
                              size: 13,
                              color: brandColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              brand.website,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: brandColor,
                                decoration: TextDecoration.underline,
                                decorationColor: brandColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            brand.description,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
