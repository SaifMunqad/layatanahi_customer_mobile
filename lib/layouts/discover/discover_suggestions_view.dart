import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/layouts/brand_products_page.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/discover_search_service.dart';

/// As-you-type suggestions card showing matching products, categories,
/// verified business branches, and brands for the active query.
class DiscoverSuggestionsView extends StatelessWidget {
  /// Trimmed active search query.
  final String activeQuery;

  /// Latest server suggestion payload, or `null` if not loaded yet.
  final SearchSuggestionsResult? suggestionsResult;

  /// Accent color for action highlights and thumbnails.
  final Color brandColor;

  /// Whether dark mode surfaces should be applied.
  final bool isDark;

  /// Whether the layout direction is right-to-left.
  final bool isRtl;

  /// Callback invoked when the user chooses to run a full variant search.
  final ValueChanged<String> onSearchSubmitted;

  /// Creates a [DiscoverSuggestionsView].
  const DiscoverSuggestionsView({
    super.key,
    required this.activeQuery,
    required this.suggestionsResult,
    required this.brandColor,
    required this.isDark,
    required this.isRtl,
    required this.onSearchSubmitted,
  });

  List<({BusinessItem business, BusinessBranch branch})> _matchingBranches() {
    final matching = <({BusinessItem business, BusinessBranch branch})>[];
    final q = activeQuery.toLowerCase().trim();
    if (q.isEmpty) return matching;

    for (final b in AppDataManager.instance.businesses) {
      final bNameMatches =
          b.name.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q);
      for (final br in b.branches) {
        if (bNameMatches ||
            br.name.toLowerCase().contains(q) ||
            br.address.toLowerCase().contains(q) ||
            (br.city != null && br.city!.toLowerCase().contains(q))) {
          matching.add((business: b, branch: br));
          if (matching.length >= 3) return matching;
        }
      }
    }
    return matching;
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final matchingBranches = _matchingBranches();

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              dense: true,
              leading: Icon(Icons.search_rounded, color: brandColor, size: 22),
              title: Text(
                'Search for "$activeQuery"',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: brandColor,
                  fontSize: 14,
                ),
              ),
              trailing: Icon(
                isRtl ? Icons.north_west_rounded : Icons.north_east_rounded,
                size: 18,
                color: Colors.grey,
              ),
              onTap: () => onSearchSubmitted(activeQuery),
            ),
            const Divider(height: 1),
            if (suggestionsResult != null &&
                suggestionsResult!.products.isNotEmpty) ...[
              _sectionLabel('PRODUCTS'),
              ...suggestionsResult!.products.take(4).map(
                (p) => ListTile(
                  dense: true,
                  leading: ProductImageThumbnail(
                    imageUrl: p.imageUrl,
                    width: 40,
                    height: 40,
                    borderRadius: 8,
                  ),
                  title: Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: p.brand.isNotEmpty
                      ? Text(
                          p.brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: brandColor,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : null,
                  trailing: const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Colors.grey,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ProductDetailPage(product: p, brandColor: brandColor),
                    ),
                  ),
                ),
              ),
            ],
            if (suggestionsResult != null &&
                suggestionsResult!.categories.isNotEmpty) ...[
              const Divider(height: 1),
              _sectionLabel('CATEGORIES'),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Column(
                  children: suggestionsResult!.categories
                      .take(4)
                      .map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: CategorySearchTile(
                            category: cat,
                            brandColor: brandColor,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoryProductsPage(
                                  category: cat,
                                  brandColor: brandColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
            if (matchingBranches.isNotEmpty) ...[
              const Divider(height: 1),
              _sectionLabel('BUSINESS BRANCHES'),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Column(
                  children: matchingBranches
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: BusinessBranchSearchTile(
                            branch: item.branch,
                            businessName: item.business.name,
                            brandColor: brandColor,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BusinessBranchPage(
                                  business: item.business,
                                  branch: item.branch,
                                  brandColor: brandColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
            if (suggestionsResult != null &&
                suggestionsResult!.brands.isNotEmpty) ...[
              const Divider(height: 1),
              _sectionLabel('BRANDS'),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Column(
                  children: suggestionsResult!.brands
                      .take(4)
                      .map(
                        (brand) => Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: BrandSearchTile(
                            brand: brand,
                            brandColor: brandColor,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BrandProductsPage(
                                  brand: brand,
                                  brandColor: brandColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
