import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/category_item.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';

export 'package:layatanahi_mobile/models/category_item.dart';

/// Portrait 3:4 category card featuring cover photography, gradient scrim, and
/// title/count typography.
class CategoryCard extends StatelessWidget {
  /// Category data rendered by this card.
  final CategoryItem category;

  /// Brand accent color used in fallback gradients.
  final Color brandColor;

  /// Callback invoked when the card is tapped.
  final VoidCallback? onTap;

  /// Creates a [CategoryCard].
  const CategoryCard({
    super.key,
    required this.category,
    this.brandColor = Colors.cyan,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Material(
        color: isDark ? const Color(0xFF1B232D) : Colors.grey.shade100,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: 1),
        ),
        elevation: isDark ? 0 : 2,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (category.imageUrl != null && category.imageUrl!.isNotEmpty)
                AppCachedImage(
                  imageUrl: category.imageUrl!,
                  fit: BoxFit.cover,
                  cacheWidth: (240 * MediaQuery.devicePixelRatioOf(context))
                      .round()
                      .clamp(120, 640),
                  placeholder: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          brandColor.withValues(alpha: 0.25),
                          isDark
                              ? const Color(0xFF1B232D)
                              : Colors.grey.shade300,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  errorWidget: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          brandColor.withValues(alpha: 0.35),
                          isDark
                              ? const Color(0xFF1B232D)
                              : Colors.grey.shade300,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        brandColor.withValues(alpha: 0.25),
                        isDark ? const Color(0xFF1B232D) : Colors.grey.shade200,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.15),
                      Colors.black.withValues(alpha: 0.75),
                      Colors.black.withValues(alpha: 0.92),
                    ],
                    stops: const [0.0, 0.45, 0.78, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              PositionedDirectional(
                start: 12,
                end: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        height: 1.2,
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      category.count,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact single-line tile representing a [CategoryItem] in search results.
class CategorySearchTile extends StatelessWidget {
  /// Category data rendered by this tile.
  final CategoryItem category;

  /// Brand accent color.
  final Color brandColor;

  /// Callback invoked when the tile is tapped.
  final VoidCallback onTap;

  /// Creates a [CategorySearchTile].
  const CategorySearchTile({
    super.key,
    required this.category,
    this.brandColor = Colors.cyan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              if (category.imageUrl != null && category.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: AppCachedImage(
                      imageUrl: category.imageUrl!,
                      fit: BoxFit.cover,
                      cacheWidth: (32 * MediaQuery.devicePixelRatioOf(context))
                          .round()
                          .clamp(48, 128),
                      placeholder: Container(
                        color: brandColor.withValues(alpha: 0.15),
                        child: Icon(
                          Icons.category_rounded,
                          size: 16,
                          color: brandColor,
                        ),
                      ),
                      errorWidget: Container(
                        color: brandColor.withValues(alpha: 0.15),
                        child: Icon(
                          Icons.category_rounded,
                          size: 16,
                          color: brandColor,
                        ),
                      ),
                    ),
                  ),
                )
              else
                CircleAvatar(
                  radius: 16,
                  backgroundColor: brandColor.withValues(alpha: 0.12),
                  child: Icon(
                    Icons.category_rounded,
                    size: 16,
                    color: brandColor,
                  ),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        category.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: brandColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        category.count,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: brandColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                size: 18,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
