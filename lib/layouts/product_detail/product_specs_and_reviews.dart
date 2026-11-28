import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

export 'package:layatanahi_mobile/layouts/product_detail/product_reviews_section.dart';

/// Displays product brand, model, category, and attribute rows, or a loading skeleton.
class ProductSpecificationsCard extends StatelessWidget {
  /// Product whose specifications are rendered.
  final Product product;

  /// Whether live specifications are still being fetched.
  final bool isLoadingLiveDetails;

  /// Whether dark mode is active.
  final bool isDark;

  /// Card background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Creates a [ProductSpecificationsCard].
  const ProductSpecificationsCard({
    super.key,
    required this.product,
    required this.isLoadingLiveDetails,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xFF1B232D);

    if (isLoadingLiveDetails && product.attributes.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Specifications & Attributes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 10),
          ShimmerLoading(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: const Column(
                children: [
                  _SkeletonSpecRow(90, 120),
                  SizedBox(height: 12),
                  _SkeletonSpecRow(80, 140),
                  SizedBox(height: 12),
                  _SkeletonSpecRow(100, 90),
                  SizedBox(height: 12),
                  _SkeletonSpecRow(70, 110),
                ],
              ),
            ),
          ),
        ],
      );
    }

    var rowIndex = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Specifications & Attributes',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (product.brand.isNotEmpty)
                _ProductAttributeRow(
                  label: 'Brand',
                  value: product.brand,
                  isDark: isDark,
                  isEven: rowIndex++ % 2 == 1,
                ),
              if (product.model.isNotEmpty)
                _ProductAttributeRow(
                  label: 'Model',
                  value: product.model,
                  isDark: isDark,
                  isEven: rowIndex++ % 2 == 1,
                ),
              if (product.category.isNotEmpty &&
                  product.category.toLowerCase() != 'general')
                _ProductAttributeRow(
                  label: 'Category',
                  value: product.category,
                  isDark: isDark,
                  isEven: rowIndex++ % 2 == 1,
                ),
              ...product.attributes.entries.map(
                (entry) => _ProductAttributeRow(
                  label: entry.key,
                  value: entry.value,
                  isDark: isDark,
                  isEven: rowIndex++ % 2 == 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SkeletonSpecRow extends StatelessWidget {
  final double leftWidth;
  final double rightWidth;

  const _SkeletonSpecRow(this.leftWidth, this.rightWidth);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SkeletonBox(width: leftWidth, height: 14),
        SkeletonBox(width: rightWidth, height: 14),
      ],
    );
  }
}

class _ProductAttributeRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  final bool isEven;

  const _ProductAttributeRow({
    required this.label,
    required this.value,
    required this.isDark,
    required this.isEven,
  });

  @override
  Widget build(BuildContext context) {
    final rowBg = isEven
        ? (isDark ? const Color(0xFF161D26) : const Color(0xFFF9FAFB))
        : Colors.transparent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: rowBg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : const Color(0xFF1B232D),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
