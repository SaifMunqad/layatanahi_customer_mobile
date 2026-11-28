import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/models/catalog.dart';

export 'package:layatanahi_mobile/layouts/product_detail/variant_reviews_section.dart';

/// Displays variant brand, category, and specification attributes in a zebra-striped card.
class VariantSpecificationsCard extends StatelessWidget {
  /// Loaded variant details payload.
  final VariantDetails details;

  /// Whether dark mode is active.
  final bool isDark;

  /// Creates a [VariantSpecificationsCard].
  const VariantSpecificationsCard({
    super.key,
    required this.details,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<String, String>>[
      if (details.brandName.isNotEmpty) MapEntry('Brand', details.brandName),
      if (details.category != null && details.category!.isNotEmpty)
        MapEntry('Category', details.category!),
      ...details.specifications.map((spec) => MapEntry(spec.name, spec.value)),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Specifications & Attributes',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: i.isOdd
                      ? (isDark
                            ? Colors.white.withValues(alpha: 0.02)
                            : Colors.grey.shade50)
                      : Colors.transparent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          rows[i].key,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          rows[i].value,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Lists all seller/branch stock lots offering a product variant.
class VariantAvailableStocksSection extends StatelessWidget {
  /// Loaded variant details payload containing `availableStocks`.
  final VariantDetails details;

  /// Accent color for action buttons and store thumbnails.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Callback invoked when tapping a stock row to open full product details.
  final ValueChanged<AvailableStock> onOpenStock;

  /// Callback invoked when tapping Add to add a stock lot directly to cart.
  final ValueChanged<AvailableStock> onAddStock;

  /// Creates a [VariantAvailableStocksSection].
  const VariantAvailableStocksSection({
    super.key,
    required this.details,
    required this.brandColor,
    required this.isDark,
    required this.onOpenStock,
    required this.onAddStock,
  });

  @override
  Widget build(BuildContext context) {
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Available Sellers & Stock',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              '${details.availableStocks.length}',
              style: TextStyle(fontSize: 12, color: subtextColor),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (details.availableStocks.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 40,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Currently out of stock from all sellers.',
                    style: TextStyle(fontSize: 13, color: subtextColor),
                  ),
                ],
              ),
            ),
          )
        else
          ...details.availableStocks.map(
            (stock) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _VariantStockRow(
                stock: stock,
                brandColor: brandColor,
                isDark: isDark,
                onTap: () => onOpenStock(stock),
                onAdd: () => onAddStock(stock),
              ),
            ),
          ),
      ],
    );
  }
}

class _VariantStockRow extends StatelessWidget {
  final AvailableStock stock;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _VariantStockRow({
    required this.stock,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final canAdd = stock.availableQuantity > 0;

    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ProductImageThumbnail(
            imageUrl: stock.storeLogo,
            width: 46,
            height: 46,
            borderRadius: 23,
            fallbackIcon: Icons.storefront_rounded,
            brandColor: brandColor,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stock.effectiveStoreName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${stock.branchName ?? 'Main Branch'} • ${stock.availableQuantity} in stock',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: subtextColor),
                ),
                const SizedBox(height: 6),
                Text(
                  stock.priceLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: canAdd ? Colors.green : subtextColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 34,
            child: FilledButton(
              onPressed: canAdd ? onAdd : null,
              style: FilledButton.styleFrom(
                backgroundColor: brandColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Add',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
