import 'package:layatanahi_mobile/services/api/api_models.dart';

/// Product category displayed in home grids and search results.
class CategoryItem {
  /// Unique category identifier.
  final String id;

  /// Localized display title of the category.
  final String title;

  /// Formatted item count subtitle (for example, `'1,240 items'`).
  final String count;

  /// Optional cover image URL for the category card.
  final String? imageUrl;

  /// Creates a [CategoryItem].
  const CategoryItem({
    required this.id,
    required this.title,
    required this.count,
    this.imageUrl,
  });

  /// Parses a [CategoryItem] from a backend JSON payload.
  factory CategoryItem.fromServerJson(Map<String, dynamic> json) {
    final countVal =
        json['items_count'] ?? json['products_count'] ?? json['count'];
    final rawImage = json['image']?.toString() ??
        json['imageUrl']?.toString() ??
        json['image_url']?.toString();
    return CategoryItem(
      id: (json['id'] ?? '').toString(),
      title: (json['name'] ?? json['title'] ?? 'Category').toString(),
      count: countVal != null ? '$countVal items' : 'Explore items',
      imageUrl: ApiConfig.resolveImageUrl(rawImage),
    );
  }

  /// Reconstructs a [CategoryItem] from a cached JSON map.
  factory CategoryItem.fromJson(Map<String, dynamic> map) {
    return CategoryItem(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? map['name'] ?? 'Category').toString(),
      count: (map['count'] ?? 'Explore items').toString(),
      imageUrl: ApiConfig.resolveImageUrl(
        (map['image_url'] ?? map['imageUrl'])?.toString(),
      ),
    );
  }

  /// Serializes this category to a JSON cache map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'count': count,
        'image_url': imageUrl,
      };

  /// Reconstructs a [CategoryItem] from a SQLite database row.
  factory CategoryItem.fromDbMap(Map<String, dynamic> map) =>
      CategoryItem.fromJson(map);

  /// Serializes this category to a map suitable for SQLite storage.
  Map<String, dynamic> toDbMap() => toJson();

  /// Master list of sample categories used as fallback or in tests.
  static const List<CategoryItem> sampleCategories = [
    CategoryItem(
      id: 'cat_electronics',
      title: 'Electronics',
      count: '1,240 items',
      imageUrl:
          'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_fashion',
      title: 'Fashion & Apparel',
      count: '3,890 items',
      imageUrl:
          'https://images.unsplash.com/photo-1445205170230-053b83016050?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_home',
      title: 'Home & Living',
      count: '980 items',
      imageUrl:
          'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_beauty',
      title: 'Beauty & Health',
      count: '1,560 items',
      imageUrl:
          'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_sports',
      title: 'Sports & Fitness',
      count: '820 items',
      imageUrl:
          'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_food',
      title: 'Food & Groceries',
      count: '2,110 items',
      imageUrl:
          'https://images.unsplash.com/photo-1542838132-92c53300491e?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_automotive',
      title: 'Automotive',
      count: '450 items',
      imageUrl:
          'https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=600&q=80',
    ),
    CategoryItem(
      id: 'cat_books',
      title: 'Books & Stationery',
      count: '760 items',
      imageUrl:
          'https://images.unsplash.com/photo-1457369804613-52c61a468e7d?w=600&q=80',
    ),
  ];
}
