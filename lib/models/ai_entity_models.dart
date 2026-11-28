/// Lightweight entity reference returned by the AI chatbot.
class EntityReference {
  /// Entity kind (`'product'`, `'brand'`, `'category'`, or `'branch'`).
  final String type;

  /// Numeric backend entity identifier.
  final int id;

  /// Creates an [EntityReference].
  const EntityReference({required this.type, required this.id});

  /// Parses an [EntityReference] from JSON.
  factory EntityReference.fromJson(Map<String, dynamic> json) {
    return EntityReference(
      type: (json['type'] ?? '').toString().toLowerCase().trim(),
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
    );
  }

  /// Serializes this reference to JSON.
  Map<String, dynamic> toJson() => {'type': type, 'id': id};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EntityReference &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          id == other.id;

  @override
  int get hashCode => Object.hash(type, id);

  @override
  String toString() => 'EntityRef($type, #$id)';
}

/// Entity identifiers grouped by catalog category.
class GroupedEntityIds {
  /// Matched product IDs.
  final List<int> products;

  /// Matched brand IDs.
  final List<int> brands;

  /// Matched category IDs.
  final List<int> categories;

  /// Matched business branch IDs.
  final List<int> branches;

  /// Creates a [GroupedEntityIds] container.
  const GroupedEntityIds({
    this.products = const [],
    this.brands = const [],
    this.categories = const [],
    this.branches = const [],
  });

  /// Parses a [GroupedEntityIds] instance from JSON.
  factory GroupedEntityIds.fromJson(Map<String, dynamic> json) {
    List<int> parseList(dynamic val) {
      if (val is List) {
        return val
            .map((e) => e is num ? e.toInt() : int.tryParse(e.toString()) ?? 0)
            .where((id) => id > 0)
            .toList();
      }
      return const [];
    }

    return GroupedEntityIds(
      products: parseList(json['products']),
      brands: parseList(json['brands']),
      categories: parseList(json['categories']),
      branches: parseList(json['branches']),
    );
  }

  /// Serializes grouped IDs to JSON.
  Map<String, dynamic> toJson() => {
        'products': products,
        'brands': brands,
        'categories': categories,
        'branches': branches,
      };

  /// Whether all entity ID lists are empty.
  bool get isEmpty =>
      products.isEmpty &&
      brands.isEmpty &&
      categories.isEmpty &&
      branches.isEmpty;

  /// Whether at least one entity ID is present.
  bool get isNotEmpty => !isEmpty;

  /// Total count of entity IDs across all groups.
  int get totalCount =>
      products.length + brands.length + categories.length + branches.length;
}

/// Parses non-empty follow-up suggestion strings from a raw JSON field.
List<String> parseAiSuggestions(dynamic raw) {
  final suggestions = <String>[];
  if (raw is List) {
    for (final s in raw) {
      if (s != null && s.toString().trim().isNotEmpty) {
        suggestions.add(s.toString().trim());
      }
    }
  }
  return suggestions;
}

/// Parses valid [EntityReference] entries from a raw JSON list.
List<EntityReference> parseAiEntities(dynamic raw) {
  final entities = <EntityReference>[];
  if (raw is List) {
    for (final e in raw) {
      if (e is Map) {
        final ref = EntityReference.fromJson(Map<String, dynamic>.from(e));
        if (ref.id > 0 && ref.type.isNotEmpty) {
          entities.add(ref);
        }
      }
    }
  }
  return entities;
}

/// Parses a [GroupedEntityIds] object from a raw JSON map.
GroupedEntityIds parseAiGroupedEntityIds(dynamic raw) {
  if (raw is Map) {
    return GroupedEntityIds.fromJson(Map<String, dynamic>.from(raw));
  }
  return const GroupedEntityIds();
}
