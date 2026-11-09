import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// Floating cart action button that automatically watches [AppController.instance.cartItemCount].
///
/// Features:
/// - Smooth slide and opacity transitions when visibility toggles during scroll.
/// - Theme-adaptive styling: crisp dark background in light mode, clean white in dark mode.
/// - Shows active badge counter with brand accent color.
/// - Tapping opens the interactive [showCartBottomSheet].
class FloatingCartButton extends StatelessWidget {
  /// GlobalKey to reliably resolve the exact screen coordinates of the cart button
  /// for parabolic fly-to-cart animations in all orientations and devices.
  static final GlobalKey cartKey = GlobalKey();

  /// Whether the FAB is currently visible (animated slide & opacity).
  /// If null, defaults to [AppController.instance.isCartButtonVisible].
  final bool? isVisible;

  /// Brand accent color. Defaults to [Colors.cyan].
  final Color brandColor;

  /// Custom tap handler. When null, defaults to [showCartBottomSheet].
  final VoidCallback? onPressed;

  const FloatingCartButton({
    super.key,
    this.isVisible,
    this.brandColor = Colors.cyan,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final cartCount = AppController.instance.cartItemCount;
        if (cartCount <= 0) return const SizedBox.shrink();

        final effectiveVisible = isVisible ?? AppController.instance.isCartButtonVisible;
        final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
        final isBottomNavVisible = AppController.instance.isBottomNavVisible;
        final isKeyboardOpen = AppController.instance.isKeyboardVisible ||
            MediaQuery.viewInsetsOf(context).bottom > 0;
        // In portrait mode, float neatly above the 60dp bottom navigation bar; collapse when keyboard is open
        final bottomPadding = (isPortrait && isBottomNavVisible && !isKeyboardOpen) ? 68.0 : 0.0;

        final l10n = AppLocalizations.of(context);
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cartBgColor = isDark ? Colors.white : const Color(0xFF1B232D);
        final cartFgColor = isDark ? Colors.black : Colors.white;

        return AnimatedPadding(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            offset: effectiveVisible ? Offset.zero : const Offset(0, 2.0),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: effectiveVisible ? 1.0 : 0.0,
              child: FloatingActionButton(
                key: FloatingCartButton.cartKey,
                backgroundColor: cartBgColor,
                foregroundColor: cartFgColor,
                elevation: 4,
                shape: const CircleBorder(),
                tooltip: '${l10n?.myCart ?? 'Cart'} ($cartCount)',
                onPressed: onPressed ?? () => showCartBottomSheet(context, brandColor),
                child: Badge(
                  label: Text(
                    '$cartCount',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                  backgroundColor: brandColor,
                  textColor: Colors.white,
                  child: Icon(Icons.shopping_cart_rounded, size: 24, color: cartFgColor),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A wrapper widget that listens to vertical scroll notifications and coordinates
/// scroll-to-hide behavior for floating buttons and the app's bottom navigation bar.
///
/// Uses an accumulated scroll threshold (default: 20px) to prevent micro-jitters
/// (like a single 1-pixel scroll) from triggering visibility toggles.
class ScrollToHideListener extends StatefulWidget {
  /// The scrollable child widget.
  final Widget child;

  /// Optional callback when scroll direction changes visibility.
  final ValueChanged<bool>? onVisibilityChanged;

  /// Whether scroll-to-hide also hides the bottom navigation bar in portrait mode.
  final bool manageBottomNav;

  /// Minimum accumulated scroll pixels required to trigger hide/show (default: 20.0).
  final double threshold;

  const ScrollToHideListener({
    super.key,
    required this.child,
    this.onVisibilityChanged,
    this.manageBottomNav = true,
    this.threshold = 20.0,
  });

  @override
  State<ScrollToHideListener> createState() => _ScrollToHideListenerState();
}

class _ScrollToHideListenerState extends State<ScrollToHideListener> {
  double _accumulatedDelta = 0.0;

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis != Axis.vertical) return false;

        if (notification is ScrollUpdateNotification) {
          final delta = notification.scrollDelta ?? 0.0;
          if (delta == 0.0) return false;

          // If direction reverses, reset accumulated delta towards the new direction
          if ((delta > 0 && _accumulatedDelta < 0) || (delta < 0 && _accumulatedDelta > 0)) {
            _accumulatedDelta = 0.0;
          }

          _accumulatedDelta += delta;

          // Scrolling DOWN: accumulated > threshold (20px) -> hide bottom nav & cart
          if (_accumulatedDelta > widget.threshold) {
            _accumulatedDelta = 0.0;
            final isNavVisible = AppController.instance.isBottomNavVisible;
            final isCartVisible = AppController.instance.isCartButtonVisible;
            if (isNavVisible || isCartVisible) {
              widget.onVisibilityChanged?.call(false);
              AppController.instance.setCartButtonVisible(false);
              if (widget.manageBottomNav && !isLandscape) {
                AppController.instance.setBottomNavVisible(false);
              }
            }
          }
          // Scrolling UP: accumulated < -threshold (-20px) -> reveal bottom nav & cart
          else if (_accumulatedDelta < -widget.threshold) {
            _accumulatedDelta = 0.0;
            final isNavVisible = AppController.instance.isBottomNavVisible;
            final isCartVisible = AppController.instance.isCartButtonVisible;
            if (!isNavVisible || !isCartVisible) {
              widget.onVisibilityChanged?.call(true);
              AppController.instance.setCartButtonVisible(true);
              if (widget.manageBottomNav && !isLandscape) {
                AppController.instance.setBottomNavVisible(true);
              }
            }
          }
        }
        return false;
      },
      child: widget.child,
    );
  }
}
