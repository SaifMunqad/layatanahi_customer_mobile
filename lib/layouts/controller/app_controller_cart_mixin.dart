part of '../app_controller.dart';

/// Shopping cart and scroll-reactive chrome visibility controls for
/// [AppController].
mixin _AppControllerCartMixin on _AppControllerBase {
  final Map<String, CartItem> _cartItems = {};
  bool _isBottomNavVisible = true;
  bool _isKeyboardVisible = false;
  bool _isCartButtonVisible = true;

  @override
  void _clearCartState() => _cartItems.clear();

  /// Snapshot list of all [CartItem] entries currently in the cart.
  List<CartItem> get cartItems => _cartItems.values.toList();

  /// Total unit count across all items currently in the cart.
  int get cartItemCount =>
      _cartItems.values.fold(0, (sum, item) => sum + item.quantity);

  /// Whether a product matching [productId] is currently in the cart.
  bool isInCart(String productId) => _cartItems.containsKey(productId);

  /// Current cart quantity for [productId], or `0` if absent.
  int getProductQuantity(String productId) =>
      _cartItems[productId]?.quantity ?? 0;

  /// Combined monetary total across all items in the cart.
  double get cartTotalPrice =>
      _cartItems.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Formatted total price string with thousands separators and `AFN` suffix.
  String get cartFormattedTotal {
    final formatted = cartTotalPrice
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    return '$formatted AFN';
  }

  /// Adds [quantity] units of [product] to the cart.
  void addProductToCart(Product product, [int quantity = 1]) {
    if (_cartItems.containsKey(product.id)) {
      _cartItems[product.id]!.quantity += quantity;
    } else {
      _cartItems[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  /// Toggles [product] in the cart and returns `true` if added or `false`
  /// if removed.
  bool toggleProductInCart(Product product) {
    if (_cartItems.containsKey(product.id)) {
      _cartItems.remove(product.id);
      notifyListeners();
      return false;
    }
    _cartItems[product.id] = CartItem(product: product, quantity: 1);
    notifyListeners();
    return true;
  }

  /// Increments quantity for [productId] in the cart.
  void incrementProduct(String productId) {
    if (_cartItems.containsKey(productId)) {
      _cartItems[productId]!.quantity++;
      notifyListeners();
    }
  }

  /// Decrements quantity for [productId], removing it when quantity reaches `0`.
  void decrementProduct(String productId) {
    if (_cartItems.containsKey(productId)) {
      if (_cartItems[productId]!.quantity > 1) {
        _cartItems[productId]!.quantity--;
      } else {
        _cartItems.remove(productId);
      }
      notifyListeners();
    }
  }

  /// Removes [productId] completely from the cart.
  void removeProductFromCart(String productId) {
    if (_cartItems.remove(productId) != null) {
      notifyListeners();
    }
  }

  /// Empties all items from the cart.
  void clearCart() {
    if (_cartItems.isEmpty) {
      return;
    }
    _cartItems.clear();
    notifyListeners();
  }

  /// Legacy counter helper retained for compatibility.
  void addToCart([int quantity = 1]) => notifyListeners();

  /// Legacy helper decrementing the first cart item when non-empty.
  void removeFromCart([int quantity = 1]) {
    if (_cartItems.isNotEmpty) {
      decrementProduct(_cartItems.keys.first);
    }
  }

  /// Whether the adaptive bottom navigation bar is currently visible.
  bool get isBottomNavVisible => _isBottomNavVisible;

  /// Updates bottom navigation visibility.
  void setBottomNavVisible(bool visible) {
    if (_isBottomNavVisible != visible) {
      _isBottomNavVisible = visible;
      notifyListeners();
    }
  }

  /// Whether an on-screen software keyboard is currently open.
  bool get isKeyboardVisible => _isKeyboardVisible;

  /// Updates tracked software keyboard visibility.
  void setKeyboardVisible(bool visible) {
    if (_isKeyboardVisible != visible) {
      _isKeyboardVisible = visible;
      notifyListeners();
    }
  }

  /// Whether the floating shopping cart button is currently visible.
  bool get isCartButtonVisible => _isCartButtonVisible;

  /// Updates floating cart button visibility.
  void setCartButtonVisible(bool visible) {
    if (_isCartButtonVisible != visible) {
      _isCartButtonVisible = visible;
      notifyListeners();
    }
  }

  /// Force-shows both the cart button and bottom navigation bar.
  void forceShowCart() {
    var changed = false;
    if (!_isCartButtonVisible) {
      _isCartButtonVisible = true;
      changed = true;
    }
    if (!_isBottomNavVisible) {
      _isBottomNavVisible = true;
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }
}
