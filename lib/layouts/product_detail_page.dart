import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail/product_image_gallery_card.dart';
import 'package:layatanahi_mobile/layouts/product_detail/product_info_and_trust_cards.dart';
import 'package:layatanahi_mobile/layouts/product_detail/product_recommendations_and_bar.dart';
import 'package:layatanahi_mobile/layouts/product_detail/product_specs_and_reviews.dart';
import 'package:layatanahi_mobile/layouts/product_detail/product_stock_loader.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Full-page detailed view showcasing a single [Product].
///
/// Features:
/// - AppBar displaying the product title, wishlist toggle, cart badge, and refresh.
/// - Unified square 1:1 image gallery with SALE badge and thumbnail selector.
/// - Responsive single-column (phone portrait) and two-column (tablet/landscape) layout.
/// - Live stock detail sync from `/api/v1/customer/products/{id}` and related items.
/// - Sticky bottom bar with total price and Add to Cart action.
class ProductDetailPage extends StatefulWidget {
  /// Product displayed on this detail page.
  final Product product;

  /// Accent color applied across controls, badges, and buttons.
  final Color brandColor;

  /// Creates a [ProductDetailPage].
  const ProductDetailPage({
    super.key,
    required this.product,
    this.brandColor = Colors.cyan,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final GlobalKey _cartKey = GlobalKey();
  int _selectedImageIndex = 0;
  bool _isFavorite = false;
  bool _isDescriptionExpanded = false;

  late Product _currentProduct;
  List<Map<String, dynamic>> _liveReviews = [];
  List<Product> _otherVariants = [];
  List<Product> _sameSellerProducts = [];
  bool _isLoadingLiveDetails = false;

  @override
  void initState() {
    super.initState();
    _currentProduct = widget.product;
    final hasStockId =
        _currentProduct.encodedStockId?.isNotEmpty == true ||
        _currentProduct.stockId != null;
    if (hasStockId) {
      _isLoadingLiveDetails = true;
      _loadLiveStockDetails();
      _loadRelatedProducts();
    }
  }

  Future<void> _loadRelatedProducts() async {
    final related = await fetchRelatedProducts(_currentProduct);
    if (related == null || !mounted) return;
    setState(() {
      _otherVariants = related.otherVariants;
      _sameSellerProducts = related.sameSellerProducts;
    });
  }

  Future<void> _loadLiveStockDetails() async {
    if (mounted && !_isLoadingLiveDetails) {
      setState(() => _isLoadingLiveDetails = true);
    }
    final result = await fetchProductLiveDetails(_currentProduct);
    if (!mounted) return;
    setState(() {
      if (result != null) {
        _currentProduct = result.product;
        _liveReviews = result.reviews;
      }
      _isLoadingLiveDetails = false;
    });
  }

  Future<void> _refreshAndClearCache() async {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    await AppDataManager.instance.clearProductCache(_currentProduct);
    await _loadLiveStockDetails();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cache cleared and product details updated!'),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark
        ? const Color(0xFF10151C)
        : const Color(0xFFF7F9FB);
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final useTwoColumn =
        AppResponsive.isTablet(context) ||
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final partitioned = partitionRelatedCatalogProducts(
      current: _currentProduct,
      sourceProducts: AppDataManager.instance.products,
    );
    final similarProducts = partitioned.similar;
    final otherProducts = partitioned.other;
    final sellerProducts = _sameSellerProducts.isNotEmpty
        ? _sameSellerProducts
        : partitioned.sellerFallback;

    final galleryCard = ProductImageGalleryCard(
      product: _currentProduct,
      galleryImages: _currentProduct.allImages,
      selectedImageIndex: _selectedImageIndex,
      isLoadingLiveDetails: _isLoadingLiveDetails,
      brandColor: widget.brandColor,
      isDark: isDark,
      cardBg: cardBg,
      borderColor: borderColor,
      subtextColor: subtextColor,
      onSelectImage: (i) => setState(() => _selectedImageIndex = i),
    );
    final detailsCard = ProductDetailsInfoCard(
      product: _currentProduct,
      isLoadingLiveDetails: _isLoadingLiveDetails,
      isDescriptionExpanded: _isDescriptionExpanded,
      brandColor: widget.brandColor,
      isDark: isDark,
      cardBg: cardBg,
      borderColor: borderColor,
      subtextColor: subtextColor,
      onToggleDescription: () =>
          setState(() => _isDescriptionExpanded = !_isDescriptionExpanded),
    );
    final specsCard = ProductSpecificationsCard(
      product: _currentProduct,
      isLoadingLiveDetails: _isLoadingLiveDetails,
      isDark: isDark,
      cardBg: cardBg,
      borderColor: borderColor,
    );
    final reviewsSection = ProductReviewsSection(
      reviewsCount: _currentProduct.reviewsCount,
      liveReviews: _liveReviews,
      isLoadingLiveDetails: _isLoadingLiveDetails,
      isDark: isDark,
      cardBg: cardBg,
      borderColor: borderColor,
      subtextColor: subtextColor,
    );

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text(
          _currentProduct.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove from wishlist' : 'Add to wishlist',
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _isFavorite ? Colors.redAccent : null,
            ),
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isFavorite
                        ? 'Added to your Wishlist'
                        : 'Removed from your Wishlist',
                  ),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          ListenableBuilder(
            listenable: AppController.instance,
            builder: (context, _) {
              final count = AppController.instance.cartItemCount;
              return IconButton(
                key: _cartKey,
                tooltip: 'Cart',
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () =>
                    showCartBottomSheet(context, widget.brandColor),
              );
            },
          ),
          if (!AppResponsive.isMobilePortrait(context))
            IconButton(
              tooltip: 'Refresh & Clear Cache',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _refreshAndClearCache,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshAndClearCache,
              color: widget.brandColor,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: AppResponsive.padding(
                  context,
                  defaultHorizontal: 16.0,
                ).copyWith(top: 12, bottom: 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppResponsive.defaultMaxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (useTwoColumn)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    galleryCard,
                                    const SizedBox(height: 16),
                                    ProductTrustBadgeCard(
                                      brandColor: widget.brandColor,
                                      cardBg: cardBg,
                                      borderColor: borderColor,
                                      subtextColor: subtextColor,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 6,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    detailsCard,
                                    const SizedBox(height: 18),
                                    specsCard,
                                    const SizedBox(height: 20),
                                    reviewsSection,
                                  ],
                                ),
                              ),
                            ],
                          )
                        else ...[
                          galleryCard,
                          const SizedBox(height: 18),
                          detailsCard,
                          const SizedBox(height: 20),
                          specsCard,
                          const SizedBox(height: 24),
                          reviewsSection,
                        ],
                        if (similarProducts.isNotEmpty) ...[
                          SizedBox(height: useTwoColumn ? 36 : 24),
                          _carousel(
                            'Similar Products in ${_currentProduct.category}',
                            similarProducts,
                            isDark,
                          ),
                        ],
                        if (otherProducts.isNotEmpty) ...[
                          SizedBox(height: useTwoColumn ? 28 : 24),
                          _carousel('Other Products You May Like', otherProducts, isDark),
                        ],
                        if (_otherVariants.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          _carousel('Other options', _otherVariants, isDark),
                        ],
                        if (sellerProducts.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          _carousel('More from this seller', sellerProducts, isDark),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          ProductStickyBottomBar(
            product: _currentProduct,
            brandColor: widget.brandColor,
            cartKey: _cartKey,
            isDark: isDark,
            cardBg: cardBg,
            borderColor: borderColor,
            subtextColor: subtextColor,
          ),
        ],
      ),
    );
  }

  Widget _carousel(String title, List<Product> products, bool isDark) =>
      ProductRecommendationsCarousel(
        title: title,
        products: products,
        brandColor: widget.brandColor,
        cartKey: _cartKey,
        isDark: isDark,
      );
}
