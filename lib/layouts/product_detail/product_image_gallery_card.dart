import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Square 1:1 product photo card with optional SALE badge and thumbnail strip.
class ProductImageGalleryCard extends StatelessWidget {
  /// Product currently being displayed.
  final Product product;

  /// Gallery image URLs (may be empty while loading or offline).
  final List<String> galleryImages;

  /// Index of the selected thumbnail in [galleryImages].
  final int selectedImageIndex;

  /// Whether live product details are still being fetched.
  final bool isLoadingLiveDetails;

  /// Accent color for selected rings and fallback icons.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Surface card background color.
  final Color cardBg;

  /// Border color matching the parent page theme.
  final Color borderColor;

  /// Secondary text/icon color.
  final Color subtextColor;

  /// Callback invoked when the user taps a thumbnail index.
  final ValueChanged<int> onSelectImage;

  /// Creates a [ProductImageGalleryCard].
  const ProductImageGalleryCard({
    super.key,
    required this.product,
    required this.galleryImages,
    required this.selectedImageIndex,
    required this.isLoadingLiveDetails,
    required this.brandColor,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.subtextColor,
    required this.onSelectImage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.0,
          child: Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                galleryImages.isNotEmpty
                    ? Image.network(
                        galleryImages[selectedImageIndex.clamp(
                          0,
                          galleryImages.length - 1,
                        )],
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ProductImageThumbnail(
                          imageUrl: null,
                          fallbackIcon: product.fallbackIcon,
                          brandColor: brandColor,
                          iconSize: 64,
                        ),
                      )
                    : ProductImageThumbnail(
                        imageUrl: product.imageUrl,
                        fallbackIcon: product.fallbackIcon,
                        brandColor: brandColor,
                        iconSize: 64,
                      ),
                if (product.oldPrice != null && product.oldPrice!.isNotEmpty)
                  PositionedDirectional(
                    top: 14,
                    start: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        l10n?.saleTag ?? 'SALE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (isLoadingLiveDetails && galleryImages.length <= 1) ...[
          const SizedBox(height: 12),
          ShimmerLoading(
            child: SizedBox(
              height: 58,
              child: Row(
                children: List.generate(
                  4,
                  (_) => Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: const SkeletonBox(
                      width: 58,
                      height: 58,
                      borderRadius: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ] else if (galleryImages.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: galleryImages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = index == selectedImageIndex;
                final ringColor = isDark ? Colors.white : brandColor;

                return GestureDetector(
                  onTap: () => onSelectImage(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF161D26)
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? ringColor : borderColor,
                        width: isSelected ? 2.5 : 1.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: ringColor.withValues(
                                  alpha: isDark ? 0.35 : 0.25,
                                ),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.network(
                        galleryImages[index],
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          product.fallbackIcon,
                          size: 20,
                          color: subtextColor,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// Delivery, authenticity, and return-policy guarantee card for tablet layouts.
class ProductTrustBadgeCard extends StatelessWidget {
  /// Accent color for guarantee icons.
  final Color brandColor;

  /// Card background color.
  final Color cardBg;

  /// Border color around the card.
  final Color borderColor;

  /// Subtitle text color.
  final Color subtextColor;

  /// Creates a [ProductTrustBadgeCard].
  const ProductTrustBadgeCard({
    super.key,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
    required this.subtextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          _buildItem(
            icon: Icons.local_shipping_outlined,
            title: 'Express Delivery',
            subtitle: 'Delivered within 24-48 hours across Kabul',
          ),
          const Divider(height: 16),
          _buildItem(
            icon: Icons.shield_outlined,
            title: 'Authenticity Guarantee',
            subtitle: '100% verified original genuine products',
          ),
          const Divider(height: 16),
          _buildItem(
            icon: Icons.assignment_return_outlined,
            title: '7-Day Return Policy',
            subtitle: 'Hassle-free replacement if damaged',
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Icon(icon, size: 22, color: brandColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10.5, color: subtextColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
