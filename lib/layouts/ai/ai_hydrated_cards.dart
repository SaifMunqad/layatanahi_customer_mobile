import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/components/variant_search_card.dart';
import 'package:layatanahi_mobile/layouts/brand_products_page.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/layouts/variant_details_page.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';

/// Displays hydrated entity cards (products, brands, categories, branches)
/// attached to an AI Assistant response message.
class AiHydratedCardsSection extends StatelessWidget {
  /// Batch of hydrated cards resolved from the assistant response.
  final BatchHydratedCards cards;

  /// Primary accent color passed to nested cards and detail routes.
  final Color brandColor;

  /// Creates an [AiHydratedCardsSection].
  const AiHydratedCardsSection({
    super.key,
    required this.cards,
    required this.brandColor,
  });

  Widget _buildSectionTitle(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, HydratedProductCard product) {
    final stocksCount = product.stocksCount ??
        (product.branches.isNotEmpty
            ? product.branches.length
            : (product.available ? 1 : 0));
    final totalQuantity = product.totalQuantity ??
        (product.available ? (stocksCount > 0 ? stocksCount : 1) : 0);

    final variant = VariantSearchResult(
      id: product.variantIdentifier ?? product.id.toString(),
      rawId: product.variantId,
      title: product.name,
      brand: (product.brand?.trim().isNotEmpty ?? false)
          ? CatalogBrand(name: product.brand!.trim())
          : null,
      primaryPhoto: product.imageUrl,
      startingPrice: product.price.toDouble(),
      currency: product.currency,
      stocksCount: stocksCount,
      totalQuantity: totalQuantity,
      attributes: product.attributes,
      category: product.category,
    );

    return SizedBox(
      width: 200,
      child: VariantSearchCard(
        variant: variant,
        brandColor: brandColor,
        onTap: () => _openProductCard(context, product, variant),
        onViewOffers: () => _openProductCard(context, product, variant),
      ),
    );
  }

  void _openProductCard(
    BuildContext context,
    HydratedProductCard product,
    VariantSearchResult variant,
  ) {
    final variantId = product.variantIdentifier;
    if (variantId != null && variantId.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VariantDetailsPage(
            variantId: variantId,
            initialResult: variant,
            brandColor: brandColor,
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(
          product: product.toProduct(),
          brandColor: brandColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Hydrated Product Cards
        if (cards.products.isNotEmpty) ...[
          _buildSectionTitle('RECOMMENDED PRODUCTS'),
          SizedBox(
            height: 396,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cards.products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) =>
                  _buildProductCard(context, cards.products[index]),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // 2. Hydrated Brand Cards
        if (cards.brands.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Text(
              'MATCHING BRANDS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: cards.brands.map((brand) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8.0),
                  child: ActionChip(
                    avatar: (brand.logoUrl != null && brand.logoUrl!.isNotEmpty)
                        ? ClipOval(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: AppCachedImage(
                                imageUrl: brand.logoUrl!,
                                fit: BoxFit.cover,
                                errorWidget: const Icon(
                                  Icons.verified_rounded,
                                  size: 14,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: Colors.green,
                          ),
                    label: Text(
                      brand.name,
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BrandProductsPage(
                            brand: brand.toBrandItem(),
                            brandColor: brandColor,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // 3. Hydrated Category Cards (Matching main pages CategoryCard)
        if (cards.categories.isNotEmpty) ...[
          _buildSectionTitle('CATEGORIES'),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cards.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final cat = cards.categories[index];
                final catItem = cat.toCategoryItem();
                return SizedBox(
                  width: 120,
                  child: CategoryCard(
                    category: catItem,
                    brandColor: brandColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryProductsPage(
                            category: catItem,
                            brandColor: brandColor,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],

        // 4. Hydrated Branch Cards (Matching main pages BusinessBranchCard)
        if (cards.branches.isNotEmpty) ...[
          _buildSectionTitle('BUSINESS BRANCHES'),
          ...cards.branches.map((hydratedBranch) {
            final branch = hydratedBranch.toBusinessBranch();
            BusinessItem? parentBusiness;
            final allBiz = AppDataManager.instance.businesses;
            if (hydratedBranch.businessName != null) {
              final searchName =
                  hydratedBranch.businessName!.toLowerCase().trim();
              try {
                parentBusiness = allBiz.firstWhere(
                  (b) =>
                      b.name.toLowerCase().trim() == searchName ||
                      b.name.toLowerCase().contains(searchName) ||
                      searchName.contains(b.name.toLowerCase()),
                );
              } catch (_) {}
            }
            parentBusiness ??= hydratedBranch.toBusinessItem();

            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: BusinessBranchCard(
                branch: branch,
                business: parentBusiness,
                businessName: hydratedBranch.businessName,
                brandColor: brandColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BusinessBranchPage(
                        business: parentBusiness!,
                        branch: branch,
                        brandColor: brandColor,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ],
    );
  }
}
