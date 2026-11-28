import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/models/catalog.dart';

/// Summary card showing brand, title, review badge, price range, and stock count.
class VariantSummaryCard extends StatelessWidget {
  /// Loaded variant details payload.
  final VariantDetails details;

  /// Accent color for brand label and price range.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Creates a [VariantSummaryCard].
  const VariantSummaryCard({
    super.key,
    required this.details,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final priceRange =
        details.maxPrice != null && details.maxPrice! > details.startingPrice
        ? '${details.startingPriceLabel} – ${formatCatalogMoney(details.maxPrice, details.currency)}'
        : details.startingPriceLabel;
    final hasStock = details.totalQuantity > 0;
    final stockColor = hasStock ? Colors.green : Colors.redAccent;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (details.brandName.isNotEmpty) ...[
            Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  size: 15,
                  color: Colors.green,
                ),
                const SizedBox(width: 5),
                Text(
                  details.brandName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: brandColor,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Text(
            details.title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          if (details.reviews.hasReviews) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade700,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        details.reviews.averageRating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '(${details.reviews.totalReviews} customer reviews)',
                  style: TextStyle(fontSize: 12, color: subtextColor),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  priceRange,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: brandColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: stockColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasStock
                          ? Icons.verified_rounded
                          : Icons.remove_circle_outline_rounded,
                      size: 13,
                      color: stockColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hasStock
                          ? '${details.totalQuantity} in stock'
                          : 'Out of stock',
                      style: TextStyle(
                        color: stockColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${details.stocksCount} ${details.stocksCount == 1 ? "seller offers" : "sellers offer"} this variant',
            style: TextStyle(fontSize: 12, color: subtextColor),
          ),
          if (details.description != null &&
              details.description!.isNotEmpty) ...[
            const Divider(height: 26),
            Text(
              details.description!,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
