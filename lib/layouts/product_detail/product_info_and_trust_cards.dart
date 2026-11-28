import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Product details summary card containing seller info, title, model,
/// pricing, stock badge, and expandable description.
class ProductDetailsInfoCard extends StatelessWidget {
  /// Product currently being displayed.
  final Product product;

  /// Whether live stock details are still loading.
  final bool isLoadingLiveDetails;

  /// Whether the description text is currently expanded.
  final bool isDescriptionExpanded;

  /// Accent color for price, category pill, and Read more toggle.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Surface card background color.
  final Color cardBg;

  /// Border color around the card.
  final Color borderColor;

  /// Secondary text color.
  final Color subtextColor;

  /// Callback invoked when toggling description expansion.
  final VoidCallback onToggleDescription;

  /// Creates a [ProductDetailsInfoCard].
  const ProductDetailsInfoCard({
    super.key,
    required this.product,
    required this.isLoadingLiveDetails,
    required this.isDescriptionExpanded,
    required this.brandColor,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.subtextColor,
    required this.onToggleDescription,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSellerRow(context),
          const Divider(height: 24),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.tag_rounded, size: 14, color: subtextColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  product.model,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: subtextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: PriceTag(
                    price: product.price,
                    oldPrice: product.oldPrice,
                    fontSize: 24,
                    brandColor: brandColor,
                    priceColor: brandColor,
                    isDark: isDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_rounded, size: 13, color: Colors.green),
                    SizedBox(width: 4),
                    Text(
                      'In Stock',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isLoadingLiveDetails && product.description.isEmpty) ...[
            const SizedBox(height: 14),
            const ShimmerLoading(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: double.infinity, height: 12),
                  SizedBox(height: 6),
                  SkeletonBox(width: double.infinity, height: 12),
                  SizedBox(height: 6),
                  SkeletonBox(width: 180, height: 12),
                ],
              ),
            ),
          ] else if (product.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              product.description,
              maxLines: isDescriptionExpanded ? null : 3,
              overflow: isDescriptionExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                height: 1.45,
              ),
            ),
            GestureDetector(
              onTap: onToggleDescription,
              child: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  isDescriptionExpanded ? 'Read less' : 'Read more',
                  style: TextStyle(
                    color: brandColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSellerRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            key: const ValueKey('product_detail_business_row'),
            onTap: () {
              final business = AppDataManager.instance
                  .resolveBusinessForProduct(product);
              Navigator.of(context).push(
                RtlSlideRoute(
                  page: BusinessDetailPage(
                    business: business,
                    brandColor: brandColor,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SellerAvatar(
                    imageUrl: product.sellerAvatarUrl,
                    sellerBusiness: product.sellerBusiness,
                    radius: 16,
                    brandColor: brandColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                product.sellerBusiness,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1B232D),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              size: 14,
                              color: Colors.green,
                            ),
                          ],
                        ),
                        if (product.brand.isNotEmpty)
                          Text(
                            product.brand,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: subtextColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (product.category.isNotEmpty &&
            product.category.toLowerCase() != 'general') ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: brandColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              product.category,
              style: TextStyle(
                color: brandColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
