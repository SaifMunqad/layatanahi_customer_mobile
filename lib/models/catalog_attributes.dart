import 'package:layatanahi_mobile/models/catalog_helpers.dart';

/// Brand reference attached to a product variant.
class CatalogBrand {
  /// Optional numeric brand identifier.
  final int? id;

  /// Display name of the brand.
  final String name;

  /// Creates a [CatalogBrand].
  const CatalogBrand({this.id, required this.name});

  /// Whether [name] contains no non-whitespace characters.
  bool get isEmpty => name.trim().isEmpty;

  /// Parses a [CatalogBrand] from a JSON map or string.
  factory CatalogBrand.fromJson(dynamic value) {
    if (value is Map) {
      final map = Map<String, dynamic>.from(value);
      return CatalogBrand(
        id: parseCatalogInt(map['id']),
        name: (map['name'] ?? map['brand_name'] ?? map['title'] ?? '')
            .toString(),
      );
    }
    if (value is String) {
      return CatalogBrand(name: value);
    }
    return const CatalogBrand(name: '');
  }
}

/// Single specification or attribute attached to a product variant.
class VariantAttribute {
  /// Attribute label (for example, `'Storage'` or `'Color'`).
  final String name;

  /// Formatted attribute value including optional unit.
  final String value;

  /// Creates a [VariantAttribute].
  const VariantAttribute({required this.name, required this.value});

  /// Parses a [VariantAttribute] from a backend JSON object.
  factory VariantAttribute.fromJson(Map<String, dynamic> json) {
    final name =
        (json['attribute'] ??
                json['name'] ??
                json['attribute_name'] ??
                json['slug'] ??
                json['key'] ??
                '')
            .toString()
            .trim();
    final rawValue = (json['value'] ?? json['attribute_value'] ?? '')
        .toString();
    final unit =
        json['unit']?.toString() ??
        json['unit_symbol']?.toString() ??
        json['unit_code']?.toString() ??
        '';
    final value = '$rawValue $unit'.trim();
    return VariantAttribute(name: name, value: value);
  }

  /// Parses a list or map of raw variant attributes into [VariantAttribute] items.
  static List<VariantAttribute> parseList(dynamic value) {
    final result = <VariantAttribute>[];
    if (value is List) {
      for (final item in value) {
        if (item is Map) {
          final attr = VariantAttribute.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (attr.name.isNotEmpty && attr.value.isNotEmpty) result.add(attr);
        }
      }
    } else if (value is Map) {
      value.forEach((key, raw) {
        if (raw is Map) {
          final attr = VariantAttribute.fromJson({
            ...Map<String, dynamic>.from(raw),
            if (raw['name'] == null && raw['attribute'] == null)
              'name': key.toString(),
          });
          if (attr.name.isNotEmpty && attr.value.isNotEmpty) result.add(attr);
        } else if (raw != null) {
          final text = raw.toString().trim();
          if (text.isNotEmpty) {
            result.add(VariantAttribute(name: key.toString(), value: text));
          }
        }
      });
    }
    return result;
  }

  /// Single-entry map representation `{name: value}`.
  Map<String, String> get asMap => {name: value};
}
