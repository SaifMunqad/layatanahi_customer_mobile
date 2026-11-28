import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/home/home_tab_pagination.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Products tab feed displayed inside `HomeLayout`.
class HomeProductsTabView extends StatefulWidget {
  /// Accent color passed to product cards and refresh indicators.
  final Color brandColor;

  /// Top padding reserved for the collapsible portrait toolbar.
  final double extraTopPadding;

  /// Registers the tab's [ScrollController] with the parent layout.
  final void Function(ScrollController) onControllerCreated;

  /// Unregisters the tab's [ScrollController] on disposal.
  final void Function(ScrollController) onControllerDisposed;

  /// Creates a [HomeProductsTabView].
  const HomeProductsTabView({
    super.key,
    required this.brandColor,
    required this.extraTopPadding,
    required this.onControllerCreated,
    required this.onControllerDisposed,
  });

  @override
  State<HomeProductsTabView> createState() => _HomeProductsTabViewState();
}

class _HomeProductsTabViewState extends State<HomeProductsTabView>
    with
        AutomaticKeepAliveClientMixin,
        HomePaginatedTabScrollMixin<HomeProductsTabView> {
  @override
  bool get wantKeepAlive => true;

  @override
  void Function(ScrollController) get onRegisterController =>
      widget.onControllerCreated;

  @override
  void Function(ScrollController) get onUnregisterController =>
      widget.onControllerDisposed;

  @override
  bool get canLoadMore => AppDataManager.instance.productsState.hasMore;

  @override
  bool get isCurrentlyLoadingMore =>
      AppDataManager.instance.productsState.isLoadingMore;

  @override
  Future<bool> performLoadMore() => AppDataManager.instance.loadMoreProducts();

  @override
  void initState() {
    super.initState();
    initTabScrollController();
  }

  @override
  void dispose() {
    disposeTabScrollController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dataManager = AppDataManager.instance;
    final tabState = dataManager.productsState;

    return ListenableBuilder(
      listenable: tabState,
      builder: (context, _) {
        final products = tabState.items;
        final isLoading = tabState.isLoading && products.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true) => 3,
          (true, false) => 2,
          (false, true) => 3,
          (false, false) => 2,
        };

        const spacing = 8.0;
        final basePadding = AppResponsive.padding(
          context,
          defaultHorizontal: 10.0,
        );
        final gridPadding = basePadding.copyWith(
          top: basePadding.top + widget.extraTopPadding,
          bottom: 120,
        );

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: gridPadding,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: 0.65,
              ),
              itemCount: 6,
              itemBuilder: (context, index) => const ProductCardSkeleton(),
            ),
          );
        }

        if (products.isEmpty) {
          return Padding(
            padding: EdgeInsets.only(top: widget.extraTopPadding),
            child: NetworkErrorView(
              title: 'No Products Available',
              message: tabState.error != null
                  ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                  : 'No products were returned from the server.',
              onRetry: () => dataManager.refreshProducts(),
              onRefresh: dataManager.refreshProducts,
              brandColor: widget.brandColor,
            ),
          );
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: dataManager.refreshProducts,
              edgeOffset: widget.extraTopPadding,
              color: widget.brandColor,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final totalSpacing = spacing * (crossAxisCount - 1);
                  final itemWidth =
                      (constraints.maxWidth - totalSpacing) / crossAxisCount;
                  final itemHeight = itemWidth + 196.0;
                  final childAspectRatio = itemWidth / itemHeight;

                  return Scrollbar(
                    controller: scrollController,
                    child: GridView.builder(
                      controller: scrollController,
                      scrollCacheExtent: const ScrollCacheExtent.pixels(600.0),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: gridPadding,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return RepaintBoundary(
                          child: CartAwareProductCard(
                            key: ValueKey('home_prod_${product.id}'),
                            product: product,
                            brandColor: widget.brandColor,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            HomePaginationLoadingOverlay(
              isLoadingMore: tabState.isLoadingMore,
              brandColor: widget.brandColor,
            ),
          ],
        );
      },
    );
  }
}

/// Subscribes only to cart membership changes for a single [Product],
/// preventing full-grid rebuilds during scroll-to-hide toggles or unrelated
/// cart updates.
class CartAwareProductCard extends StatefulWidget {
  /// Product displayed by the card.
  final Product product;

  /// Accent color passed to [ProductCard].
  final Color brandColor;

  /// Creates a [CartAwareProductCard].
  const CartAwareProductCard({
    super.key,
    required this.product,
    required this.brandColor,
  });

  @override
  State<CartAwareProductCard> createState() => _CartAwareProductCardState();
}

class _CartAwareProductCardState extends State<CartAwareProductCard> {
  late bool _isInCart;

  @override
  void initState() {
    super.initState();
    _isInCart = AppController.instance.isInCart(widget.product.id);
    AppController.instance.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant CartAwareProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _isInCart = AppController.instance.isInCart(widget.product.id);
    }
  }

  @override
  void dispose() {
    AppController.instance.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    final next = AppController.instance.isInCart(widget.product.id);
    if (next != _isInCart && mounted) {
      setState(() => _isInCart = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProductCard(
      product: widget.product,
      brandColor: widget.brandColor,
      isInCart: _isInCart,
      onViewProduct: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(
              product: widget.product,
              brandColor: widget.brandColor,
            ),
          ),
        );
      },
      onAddToCart: (btnCtx) {
        final inCart = AppController.instance.isInCart(widget.product.id);
        if (!inCart) {
          AppController.instance.forceShowCart();
          AppController.instance.addProductToCart(widget.product);
          flyProductToCart(
            context: btnCtx,
            product: widget.product,
            brandColor: widget.brandColor,
          );
        } else {
          AppController.instance.removeProductFromCart(widget.product.id);
        }
      },
    );
  }
}
