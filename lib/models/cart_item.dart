import 'package:layatanahi_mobile/models/product.dart';

/// Item stored in the user's shopping cart.
class CartItem {
  /// Product associated with this cart line.
  final Product product;

  /// Quantity of [product] currently in the cart.
  int quantity;

  /// Creates a [CartItem] with the given [product] and [quantity].
  CartItem({
    required this.product,
    this.quantity = 1,
  });

  /// Total line price calculated from [Product.numericPrice] and [quantity].
  double get totalPrice => product.numericPrice * quantity;

  /// Serializes this cart item to a JSON-compatible map for preference storage.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'product': product.toMap(),
        'quantity': quantity,
      };

  /// Reconstructs a [CartItem] from decoded JSON, returning `null` if invalid.
  static CartItem? fromJson(dynamic raw) {
    if (raw is! Map) {
      return null;
    }
    final map = Map<String, dynamic>.from(raw);
    final rawProduct = map['product'];
    if (rawProduct is! Map) {
      return null;
    }
    final product = Product.fromCacheJson(Map<String, dynamic>.from(rawProduct));
    if (product.id.trim().isEmpty) {
      return null;
    }
    final rawQty = map['quantity'];
    final qty = rawQty is num
        ? rawQty.toInt()
        : (int.tryParse(rawQty?.toString() ?? '') ?? 1);
    return CartItem(
      product: product,
      quantity: qty < 1 ? 1 : qty,
    );
  }
}
