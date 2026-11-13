import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/models/catalog.dart';

/// Search result card for a single product variant.
///
/// Unlike the legacy stock-lot card, this card represents a distinct variant
/// (e.g. iPhone 15 Pro Max / 256GB / Natural Titanium) and aggregates every
/// seller offering it into one entry:
/// - brand and variant title
/// - starting price and optional price range
/// - number of sellers and total available quantity
/// - key specifications
class VariantSearchCard extends StatelessWidget {
  final VariantSearchResult variant;
  final Color brandColor;
  final VoidCallback? onTap;
  final VoidCallback? onViewOffers;

  const VariantSearchCard({
    super.key,
    required this.variant,
    this.brandColor = Colors.cyan,
    this.onTap,
    this.onViewOffers,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    final attributeLine = variant.attributes
        .where((attr) => attr.value.isNotEmpty)
        .take(2)
        .map((attr) => attr.value)
        .join(' • ');

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      elevation: isDark ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Square product photo
            AspectRatio(
              aspectRatio: 1.0,
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImageThumbnail(
                      imageUrl: variant.primaryPhoto,
                      brandColor: brandColor,
                      borderRadius: 10,
                      iconSize: 44,
                    ),
                    if (!variant.inStock)
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'OUT OF STOCK',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      )
                    else
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade600,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${variant.stocksCount} ${variant.stocksCount == 1 ? "SELLER" : "SELLERS"}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 2.0, 8.0, 6.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (variant.brandName.isNotEmpty)
                            Text(
                              variant.brandName.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: brandColor,
                              ),
                            ),
                          Text(
                            variant.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                          if (attributeLine.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              attributeLine,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                color: subtextColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                variant.startingPriceLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: brandColor,
                                ),
                              ),
                            ),
                            if (variant.hasPriceRange) ...[
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '– ${formatCatalogMoney(variant.maxPrice, variant.currency)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    color: subtextColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.storefront_rounded,
                              size: 11,
                              color: subtextColor,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                '${variant.stocksCount} seller(s) • ${variant.totalQuantity} in stock',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: subtextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          height: 30,
                          child: OutlinedButton(
                            onPressed: onViewOffers ?? onTap,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              side: BorderSide(
                                color: isDark
                                    ? Colors.white24
                                    : Colors.grey.shade300,
                              ),
                              foregroundColor: isDark
                                  ? Colors.white
                                  : const Color(0xFF1B232D),
                            ),
                            child: const Text(
                              'View Offers',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
