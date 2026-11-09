import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Runs a smooth parabolic "fly-to-cart" animation where a product badge
/// lifts off from the tapped position and arcs either:
/// 1. Into an explicit [targetKey] (such as the top-end AppBar cart icon on Category / Product Detail pages).
/// 2. Towards the top-end AppBar cart icon if on a pushed sub-page route.
/// 3. Down into the bottom-end floating cart button if on a root tab page.
void flyProductToCart({
  required BuildContext context,
  required Product product,
  required Color brandColor,
  Offset? startOffset,
  GlobalKey? targetKey,
  VoidCallback? onComplete,
}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) {
    onComplete?.call();
    return;
  }

  final media = MediaQuery.of(context);
  final isRtl = Directionality.of(context) == TextDirection.rtl;

  // Determine starting coordinates immediately while the tapped widget context is active
  Offset origin = startOffset ?? Offset(media.size.width / 2, media.size.height / 2);
  if (startOffset == null) {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.hasSize && renderBox.attached) {
      final pos = renderBox.localToGlobal(Offset.zero);
      origin = Offset(
        pos.dx + renderBox.size.width / 2,
        pos.dy + renderBox.size.height / 2,
      );
    }
  }

  // Ensure flight launches after the frame builds so newly force-shown FloatingCartButton
  // has completed layout and can report its exact pixel coordinates on screen.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!overlay.mounted) {
      onComplete?.call();
      return;
    }

    Offset targetOffset;

    // 1. Check explicit targetKey first (e.g. top-end cart button in AppBar)
    RenderBox? explicitTargetBox;
    if (targetKey != null) {
      final box = targetKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize && box.attached) {
        explicitTargetBox = box;
      }
    }

    if (explicitTargetBox != null) {
      final pos = explicitTargetBox.localToGlobal(Offset.zero);
      targetOffset = Offset(
        pos.dx + explicitTargetBox.size.width / 2,
        pos.dy + explicitTargetBox.size.height / 2,
      );
    } else {
      // 2. Check if the current route is a sub-page pushed on top of AppLayout.
      // On sub-pages (like CategoryProductsPage or ProductDetailPage), the cart
      // icon is located at the top-end of the screen in the AppBar actions.
      final route = ModalRoute.of(context);
      final isSubPage = route != null && !route.isFirst;

      if (isSubPage) {
        final topY = media.padding.top + (kToolbarHeight / 2);
        final topX = isRtl
            ? (media.padding.left + 36.0)
            : (media.size.width - media.padding.right - 36.0);
        targetOffset = Offset(topX, topY);
      } else {
        // 3. On root pages (Home/Discover), target the bottom-end floating cart button
        final cartRenderBox = FloatingCartButton.cartKey.currentContext?.findRenderObject() as RenderBox?;
        if (cartRenderBox != null && cartRenderBox.hasSize && cartRenderBox.attached) {
          final cartPos = cartRenderBox.localToGlobal(Offset.zero);
          targetOffset = Offset(
            cartPos.dx + cartRenderBox.size.width / 2,
            cartPos.dy + cartRenderBox.size.height / 2,
          );
        } else {
          // Dynamic fallback based on orientation and bottom navigation bar presence
          final isPortrait = media.orientation == Orientation.portrait;
          final isBottomNavVisible = AppController.instance.isBottomNavVisible;
          final bottomOffset = (isPortrait && isBottomNavVisible)
              ? (media.padding.bottom + 60.0 + 16.0 + 28.0) // Nav bar + margin + FAB radius
              : (media.padding.bottom + 16.0 + 28.0);
          targetOffset = Offset(
            isRtl ? 44.0 : (media.size.width - 44.0),
            media.size.height - bottomOffset,
          );
        }
      }
    }

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _FlyToCartOverlayWidget(
        startOffset: origin,
        targetOffset: targetOffset,
        product: product,
        brandColor: brandColor,
        onComplete: () {
          entry.remove();
          onComplete?.call();
        },
      ),
    );

    overlay.insert(entry);
  });
}

class _FlyToCartOverlayWidget extends StatefulWidget {
  final Offset startOffset;
  final Offset targetOffset;
  final Product product;
  final Color brandColor;
  final VoidCallback onComplete;

  const _FlyToCartOverlayWidget({
    required this.startOffset,
    required this.targetOffset,
    required this.product,
    required this.brandColor,
    required this.onComplete,
  });

  @override
  State<_FlyToCartOverlayWidget> createState() => _FlyToCartOverlayWidgetState();
}

class _FlyToCartOverlayWidgetState extends State<_FlyToCartOverlayWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutQuad,
    );

    _controller.forward().then((_) {
      if (mounted) {
        widget.onComplete();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final t = _animation.value;
        // Interpolate horizontal position
        final currentX = ui.lerpDouble(widget.startOffset.dx, widget.targetOffset.dx, t)!;
        // Interpolate vertical position with arc
        final linearY = ui.lerpDouble(widget.startOffset.dy, widget.targetOffset.dy, t)!;
        final totalDy = widget.targetOffset.dy - widget.startOffset.dy;
        final isFlyingUp = totalDy < 0;
        final baseArc = isFlyingUp
            ? (-((widget.startOffset.dy - widget.targetOffset.dy).abs() * 0.20).clamp(20.0, 60.0))
            : -90.0;
        final arcY = baseArc * 4.0 * t * (1.0 - t);
        final safeTop = (MediaQuery.maybePaddingOf(context)?.top ?? 24.0) + 4.0;
        final currentY = (linearY + arcY).clamp(safeTop, double.infinity);

        // Shrink towards cart
        final scale = ui.lerpDouble(1.0, 0.28, t)!;
        final opacity = (1.0 - (t * 0.25)).clamp(0.0, 1.0);

        return Positioned(
          left: currentX - 24,
          top: currentY - 24,
          child: IgnorePointer(
            child: Opacity(
              opacity: opacity,
              child: Transform.scale(
                scale: scale,
                child: Material(
                  elevation: 8,
                  shape: const CircleBorder(),
                  color: Colors.transparent,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.brandColor,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: widget.brandColor.withValues(alpha: 0.45),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: widget.product.imageUrl != null &&
                            widget.product.imageUrl!.isNotEmpty
                        ? Image.network(
                            widget.product.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              widget.product.fallbackIcon,
                              color: Colors.white,
                              size: 24,
                            ),
                          )
                        : Icon(
                            widget.product.fallbackIcon,
                            color: Colors.white,
                            size: 24,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
