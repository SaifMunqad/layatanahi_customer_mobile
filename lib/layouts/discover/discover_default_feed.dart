import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Default Discover feed displayed when no search query is active.
///
/// Showcases featured categories in a horizontal carousel followed by verified
/// store branch cards.
class DiscoverDefaultFeed extends StatelessWidget {
  /// Accent color applied to category and branch cards.
  final Color brandColor;

  /// Creates a [DiscoverDefaultFeed].
  const DiscoverDefaultFeed({
    super.key,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = AppDataManager.instance.categories.isNotEmpty
        ? AppDataManager.instance.categories
        : CategoryItem.sampleCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n?.tabCategories ?? 'Categories',
          padding: const EdgeInsets.only(bottom: 12),
        ),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return SizedBox(
                width: 120,
                child: CategoryCard(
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
              );
            },
          ),
        ),
        const SizedBox(height: 28),
        if (AppDataManager.instance.businesses.isNotEmpty) ...[
          SectionHeader(
            title: l10n?.branchLocations ?? 'Verified Store Branches',
            padding: const EdgeInsets.only(bottom: 12),
          ),
          ...AppDataManager.instance.businesses
              .expand((b) => b.branches.map((br) => (business: b, branch: br)))
              .take(3)
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: BusinessBranchCard(
                    branch: item.branch,
                    business: item.business,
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
              ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}
