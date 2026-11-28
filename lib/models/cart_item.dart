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
}
