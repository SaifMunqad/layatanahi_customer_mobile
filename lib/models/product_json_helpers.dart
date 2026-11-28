/// Formats a raw dynamic numeric price value with thousands separators.
String formatProductPriceValue(dynamic val) {
  if (val == null) return '0';
  if (val is String && val.contains(RegExp(r'[A-Za-z]'))) return val;
  final numVal = num.tryParse(val.toString().replaceAll(',', '')) ?? 0;
  return numVal.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

/// Parses attribute maps and lists from a server product JSON payload.
Map<String, String> parseProductAttributes(Map<String, dynamic> json) {
  final attrMap = <String, String>{};
  if (json['attributes_map'] is Map) {
    (json['attributes_map'] as Map).forEach((k, v) {
      if (v is Map) {
        final aName = v['attribute_name']?.toString() ??
            v['name']?.toString() ??
            k.toString();
        final rawVal = v['value']?.toString() ?? '';
        final rawUnit = (v['unit_symbol'] != null &&
                v['unit_symbol'].toString() != 'null')
            ? v['unit_symbol'].toString()
            : ((v['unit'] != null && v['unit'].toString() != 'null')
                ? v['unit'].toString()
                : '');
        final aVal = '$rawVal $rawUnit'.trim();
        if (aName.isNotEmpty && aVal.isNotEmpty) {
          attrMap[aName] = aVal;
        }
      } else if (v != null) {
        attrMap[k.toString()] = v.toString();
      }
    });
  }

  if (json['attributes'] is List) {
    for (final attr in json['attributes'] as List) {
      if (attr is Map) {
        final aName = attr['name']?.toString() ??
            attr['attribute_name']?.toString() ??
            attr['slug']?.toString() ??
            '';
        final rawVal = attr['value']?.toString() ?? '';
        final rawUnit =
            (attr['unit'] != null && attr['unit'].toString() != 'null')
                ? attr['unit'].toString()
                : ((attr['unit_symbol'] != null &&
                        attr['unit_symbol'].toString() != 'null')
                    ? attr['unit_symbol'].toString()
                    : '');
        final aVal = '$rawVal $rawUnit'.trim();
        if (aName.isNotEmpty && aVal.isNotEmpty) {
          attrMap[aName] = aVal;
        }
      }
    }
  } else if (json['attributes'] is Map) {
    (json['attributes'] as Map).forEach((k, v) {
      if (v != null) attrMap[k.toString()] = v.toString();
    });
  }
  return attrMap;
}
