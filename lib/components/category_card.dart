import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';

/// Data model representing an e-commerce category.
class CategoryItem {
  final String id;
  final String title;
  final String count;
  final String? imageUrl;

  const CategoryItem({
    required this.id,
    required this.title,
    required this.count,
    this.imageUrl,
  });

  factory CategoryItem.fromServerJson(Map<String, dynamic> json) {
    final countVal = json['items_count'] ?? json['products_count'] ?? json['count'];
    return CategoryItem(
      id: (json['id'] ?? '').toString(),
      title: (json['name'] ?? json['title'] ?? 'Category').toString(),
      count: countVal != null ? '$countVal items' : 'Explore items',
      imageUrl: json['image']?.toString() ?? json['imageUrl']?.toString() ?? json['image_url']?.toString(),
    );
  }

  factory CategoryItem.fromDbMap(Map<String, dynamic> map) {
    return CategoryItem(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? map['name'] ?? 'Category').toString(),
      count: (map['count'] ?? 'Explore items').toString(),
      imageUrl: map['image_url']?.toString(),
    );
  }

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'title': title,
        'count': count,
        'image_url': imageUrl,
      };

  /// Master list of sample categories
  static const List<CategoryItem> sampleCategories = [
    CategoryItem(
      id: 'cat_electronics',
      title: 'Electronics',
      count: '1,240 items',
      imageUrl: 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_fashion',
      title: 'Fashion & Apparel',
      count: '3,890 items',
      imageUrl: 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_home',
      title: 'Home & Living',
      count: '980 items',
      imageUrl: 'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_beauty',
      title: 'Beauty & Health',
      count: '1,560 items',
      imageUrl: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_sports',
      title: 'Sports & Fitness',
      count: '820 items',
      imageUrl: 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_food',
      title: 'Food & Groceries',
      count: '2,110 items',
      imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_automotive',
      title: 'Automotive',
      count: '450 items',
      imageUrl: 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_books',
      title: 'Books & Stationery',
      count: '760 items',
      imageUrl: 'https://images.unsplash.com/photo-1457369804613-52c61a468e7d?w=600&q=80',
    ),
  ];
}

/// Standalone category card component formatted with a portrait 4:3 shape (aspectRatio 3 / 4 = 0.75).
/// Features rich cover photography, dark gradient scrim, clean typography, and zero icons.
class CategoryCard extends StatelessWidget {
  final CategoryItem category;
  final Color brandColor;
  final VoidCallback? onTap;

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
      aspectRatio: 3 / 4, // 4:3 portrait ratio (width 3, height 4)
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
              // Background Cover Image cached permanently on device storage
              if (category.imageUrl != null && category.imageUrl!.isNotEmpty)
                AppCachedImage(
                  imageUrl: category.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          brandColor.withValues(alpha: 0.25),
                          isDark ? const Color(0xFF1B232D) : Colors.grey.shade300,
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
                          isDark ? const Color(0xFF1B232D) : Colors.grey.shade300,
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

              // Gradient scrim overlay for high text contrast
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

              // Title and count positioned at bottom (NO ICONS)
              PositionedDirectional(
                start: 12,
                end: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 3,
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: brandColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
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

/// Compact single-line card representation of a [CategoryItem] for the search dropdown.
///
/// Contains: category cover thumbnail/logo, category title, and other values (count / items)
/// in ONE line with trailing chevron navigation.
class CategorySearchTile extends StatelessWidget {
  final CategoryItem category;
  final Color brandColor;
  final VoidCallback onTap;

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
              // Logo / Thumbnail
              if (category.imageUrl != null && category.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: AppCachedImage(
                      imageUrl: category.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: Container(
                        color: brandColor.withValues(alpha: 0.15),
                        child: Icon(Icons.category_rounded, size: 16, color: brandColor),
                      ),
                      errorWidget: Container(
                        color: brandColor.withValues(alpha: 0.15),
                        child: Icon(Icons.category_rounded, size: 16, color: brandColor),
                      ),
                    ),
                  ),
                )
              else
                CircleAvatar(
                  radius: 16,
                  backgroundColor: brandColor.withValues(alpha: 0.12),
                  child: Icon(Icons.category_rounded, size: 16, color: brandColor),
                ),
              const SizedBox(width: 10),

              // Name and other values in one line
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
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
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

              // Trailing chevron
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

