import 'dart:convert';

/// Formats a numeric [value] with thousands separators and a [currency] suffix.
String formatCatalogMoney(num? value, [String currency = 'AFN']) {
  final amount = (value ?? 0).toDouble();
  final isWhole = amount == amount.roundToDouble();
  final raw = isWhole ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);
  final parts = raw.split('.');
  final withSeparators = parts.first.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
  final formatted = parts.length > 1
      ? '$withSeparators.${parts[1]}'
      : withSeparators;
  final code = currency.trim().isEmpty ? 'AFN' : currency.trim();
  return '$formatted $code';
}

/// Decodes a base64 identifier back to its integer value when possible.
///
/// Solid integer strings (for example, `'11'`) are returned directly.
int? decodeCatalogId(String? value) {
  if (value == null) return null;
  final clean = value.trim();
  if (clean.isEmpty) return null;

  final direct = int.tryParse(clean);
  if (direct != null) return direct;

  try {
    final normalized = base64.normalize(clean);
    final decoded = utf8.decode(base64.decode(normalized)).trim();
    return int.tryParse(decoded);
  } catch (_) {
    return null;
  }
}

/// Parses a dynamic JSON [value] into an integer when possible.
int? parseCatalogInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value == null) return null;
  return int.tryParse(value.toString());
}

/// Parses a dynamic JSON [value] into a double when possible.
double? parseCatalogDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value == null) return null;
  return double.tryParse(value.toString().replaceAll(',', ''));
}

/// Returns [value] trimmed if it is a non-empty [String], otherwise `null`.
String? firstNonEmptyCatalogString(dynamic value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}
