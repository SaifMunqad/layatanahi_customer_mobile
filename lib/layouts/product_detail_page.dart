import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Full-page detailed view showcasing a single [Product].
///
/// Features:
/// 1. AppBar title displays the product name directly.
/// 2. Unified square product image (1:1 aspect ratio) with integrated thumbnail
///    selector inside the exact same card.
/// 3. Responsive split layout:
///    - Mobile Portrait: Clean stacked vertical layout.
///    - Tablet & Landscape: Elegant 2-column layout (Image & gallery on left,
///      details, specifications, and reviews on right; similar products below).
/// 4. PriceTag with guaranteed "Price + AFN" (price on left, AFN on right in LTR & RTL).
/// 5. Sticky bottom action bar with total price and Add to Cart action.
/// 6. Live stock detail synchronization: Fetches detailed specifications, reviews,
///    and multi-angle gallery images from `/api/v1/customer/products/{id}` using
///    either solid integer ID or Base64 encoded ID.
class ProductDetailPage extends StatefulWidget {
  final Product product;
  final Color brandColor;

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
  Map<String, String> _liveAttributes = {};
  List<Product> _otherVariants = [];
  List<Product> _sameSellerProducts = [];
  bool _isLoadingLiveDetails = false;

  @override
  void initState() {
    super.initState();
    _currentProduct = widget.product;
    _liveAttributes = Map.of(widget.product.attributes);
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
    final identifiers = <String>{
      if (_currentProduct.encodedStockId?.isNotEmpty == true)
        _currentProduct.encodedStockId!,
      if (_currentProduct.stockId != null) _currentProduct.stockId.toString(),
    };
    if (identifiers.isEmpty) return;

    try {
      ApiResponse? response;
      for (final identifier in identifiers) {
        response = await ApiService.instance.get(
          '/v1/customer/products/$identifier/same-seller',
        );
        if (response.isSuccess) break;
      }
      if (response == null ||
          !response.isSuccess ||
          response.data is! Map ||
          !mounted) {
        return;
      }
      final payload = response.data['data'];
      if (payload is! Map) return;
      setState(() {
        _otherVariants = _productsFromResponse(payload['other_variants']);
        _sameSellerProducts = _productsFromResponse(
          payload['same_business_products'],
        );
      });
    } catch (_) {
      // Related products are optional; keep the detail page available offline.
    }
  }

  List<Product> _productsFromResponse(dynamic value) {
    if (value is! List) return const [];
    return value.whereType<Map>().map((item) {
      final json = Map<String, dynamic>.from(item);
      final seller = json['seller'];
      if (seller is Map) {
        json['business_name'] ??=
            seller['business_name'] ?? seller['name'] ?? seller['branch_name'];
        json['business_image'] ??= seller['image'];
      }
      final rawImg = json['image_path'] ?? json['image'] ?? json['imageUrl'];
      if (rawImg != null && rawImg.toString().isNotEmpty) {
        json['image_path'] = _relatedImageUrl(rawImg.toString());
      }
      return Product.fromServerJson(json);
    }).toList();
  }

  String? _relatedImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    final uri = Uri.tryParse(path);
    if (uri?.hasScheme == true) return path;
    final base = Uri.parse(ApiConfig.baseUrl);
    final origin = '${base.scheme}://${base.authority}';
    return '$origin${path.startsWith('/') ? path : '/$path'}';
  }

  Widget _buildRelatedProductsSection(
    String title,
    List<Product> products,
    bool isDark,
  ) {
    if (products.isEmpty) return const SizedBox.shrink();
    return _buildRecommendationsSection(
      title: title,
      products: products,
      isDark: isDark,
    );
  }

  /// Fetches live stock and product variant details from the Laravel backend.
  /// Seamlessly accepts both solid integer ID (e.g. 2) or Base64 encoded ID (e.g. "Mg").
  Future<void> _loadLiveStockDetails() async {
    final identifier = _currentProduct.encodedStockId?.isNotEmpty == true
        ? _currentProduct.encodedStockId!
        : _currentProduct.stockId?.toString();

    if (identifier == null || identifier.isEmpty) {
      if (mounted) setState(() => _isLoadingLiveDetails = false);
      return;
    }

    if (mounted && !_isLoadingLiveDetails) {
      setState(() => _isLoadingLiveDetails = true);
    }

    try {
      final res = await ApiService.instance.get(
        '/v1/customer/products/$identifier',
      );
      if (res.isSuccess && res.data is Map && mounted) {
        final data = res.data['data'] as Map<String, dynamic>? ?? {};
        final stock =
            data['stock'] as Map<String, dynamic>? ??
            data['product'] as Map<String, dynamic>? ??
            {};

        // 1. Parse live reviews
        if (data['reviews'] is List) {
          _liveReviews = (data['reviews'] as List)
              .whereType<Map<String, dynamic>>()
              .toList();
        }

        // 2. Parse live attributes (Color, RAM, Storage, CPU, etc.)
        final Map<String, String> parsedAttrs = {};

        // A. From attributes_map
        if (data['attributes_map'] is Map) {
          (data['attributes_map'] as Map).forEach((k, v) {
            if (v is Map) {
              final aName =
                  v['attribute_name']?.toString() ??
                  v['name']?.toString() ??
                  k.toString();
              final rawVal = v['value']?.toString() ?? '';
              final rawUnit =
                  (v['unit_symbol'] != null &&
                      v['unit_symbol'].toString() != 'null')
                  ? v['unit_symbol'].toString()
                  : ((v['unit'] != null && v['unit'].toString() != 'null')
                        ? v['unit'].toString()
                        : '');
              final aVal = '$rawVal $rawUnit'.trim();
              if (aName.isNotEmpty && aVal.isNotEmpty) {
                parsedAttrs[aName] = aVal;
              }
            } else if (v != null) {
              parsedAttrs[k.toString()] = v.toString();
            }
          });
        }

        // B. From attributes list
        if (data['attributes'] is List) {
          for (final attr in data['attributes']) {
            if (attr is Map) {
              final aName =
                  attr['name']?.toString() ??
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
                parsedAttrs[aName] = aVal;
              }
            }
          }
        }

        // C. Check stock-level attributes map
        if (parsedAttrs.isEmpty && stock['attributes_map'] is Map) {
          (stock['attributes_map'] as Map).forEach((k, v) {
            if (v is Map) {
              final aName =
                  v['attribute_name']?.toString() ??
                  v['name']?.toString() ??
                  k.toString();
              final rawVal = v['value']?.toString() ?? '';
              final rawUnit =
                  (v['unit_symbol'] != null &&
                      v['unit_symbol'].toString() != 'null')
                  ? v['unit_symbol'].toString()
                  : ((v['unit'] != null && v['unit'].toString() != 'null')
                        ? v['unit'].toString()
                        : '');
              final aVal = '$rawVal $rawUnit'.trim();
              if (aName.isNotEmpty && aVal.isNotEmpty) {
                parsedAttrs[aName] = aVal;
              }
            }
          });
        }

        if (parsedAttrs.isNotEmpty) {
          _liveAttributes = parsedAttrs;
        }

        // 3. Parse gallery images
        List<String> liveImages = [];
        if (data['images'] is List) {
          liveImages = (data['images'] as List)
              .map((e) => e.toString())
              .toList();
        } else if (stock['images'] is List) {
          liveImages = (stock['images'] as List)
              .map((e) => e.toString())
              .toList();
        }

        // 4. Update product with latest stock details
        if (stock.isNotEmpty) {
          final liveProd = Product.fromServerJson(stock);
          _currentProduct = _currentProduct.copyWith(
            name: liveProd.name.isNotEmpty ? liveProd.name : null,
            model: liveProd.model.isNotEmpty ? liveProd.model : null,
            sellerBusiness: liveProd.sellerBusiness.isNotEmpty
                ? liveProd.sellerBusiness
                : null,
            brand: liveProd.brand.isNotEmpty ? liveProd.brand : null,
            sellerAvatarUrl: liveProd.sellerAvatarUrl,
            price: liveProd.price.isNotEmpty ? liveProd.price : null,
            oldPrice: liveProd.oldPrice,
            imageUrl: liveProd.imageUrl,
            images: liveImages.isNotEmpty
                ? liveImages
                : (liveProd.images.isNotEmpty ? liveProd.images : null),
            category: liveProd.category.isNotEmpty ? liveProd.category : null,
            description: liveProd.description.isNotEmpty
                ? liveProd.description
                : null,
            rating: liveProd.rating,
            reviewsCount: _liveReviews.isNotEmpty ? _liveReviews.length : null,
            stockId: liveProd.stockId,
            encodedStockId: liveProd.encodedStockId,
            availableQuantity: liveProd.availableQuantity,
            attributes: _liveAttributes.isNotEmpty ? _liveAttributes : null,
          );
        } else if (_liveAttributes.isNotEmpty) {
          _currentProduct = _currentProduct.copyWith(
            attributes: _liveAttributes,
          );
        }
      }
    } catch (_) {
      // Offline fallback: retains initial cached product gracefully
    } finally {
      if (mounted) {
        setState(() => _isLoadingLiveDetails = false);
      }
    }
  }

  /// Clears cache for this product (SQLite & memory & images) and reloads live details.
  Future<void> _refreshAndClearCache() async {
    // 1. Clear Flutter image caches
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();

    // 2. Clear product cache and disk image cache
    await AppDataManager.instance.clearProductCache(_currentProduct);

    // 3. Re-fetch live stock details from backend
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

  List<String> get _galleryImages {
    final imgs = _currentProduct.allImages;
    if (imgs.isEmpty) {
      return const [];
    }
    return imgs;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark
        ? const Color(0xFF10151C)
        : const Color(0xFFF7F9FB);
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    final isTablet = AppResponsive.isTablet(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final bool useTwoColumn = isTablet || isLandscape;

    final sourceProducts = AppDataManager.instance.products;

    // Filter similar products (same non-empty category, different id)
    final hasSpecificCategory =
        _currentProduct.category.isNotEmpty &&
        _currentProduct.category.toLowerCase() != 'general';
    final similarProducts = hasSpecificCategory
        ? sourceProducts
              .where(
                (p) =>
                    p.id != _currentProduct.id &&
                    p.category == _currentProduct.category,
              )
              .toList()
        : <Product>[];

    // Filter other products (different categories or when category is empty)
    final otherProducts = sourceProducts
        .where(
          (p) =>
              p.id != _currentProduct.id &&
              (!hasSpecificCategory || p.category != _currentProduct.category),
        )
        .take(6)
        .toList();

    // Filter more products from this seller
    final sellerProducts = _sameSellerProducts.isNotEmpty
        ? _sameSellerProducts
        : sourceProducts.where((p) {
            if (p.id == _currentProduct.id) return false;
            final s1 = p.sellerBusiness.toLowerCase().trim();
            final s2 = _currentProduct.sellerBusiness.toLowerCase().trim();
            return s1.isNotEmpty &&
                s2.isNotEmpty &&
                (s1 == s2 || s1.contains(s2) || s2.contains(s1));
          }).toList();

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        // Product name is directly the AppBar title as requested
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
          // Scrollable content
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
                    child: useTwoColumn
                        ? _buildTwoColumnLayout(
                            context,
                            isDark,
                            cardBg,
                            borderColor,
                            subtextColor,
                            l10n,
                            similarProducts,
                            otherProducts,
                            sellerProducts,
                          )
                        : _buildSingleColumnLayout(
                            context,
                            isDark,
                            cardBg,
                            borderColor,
                            subtextColor,
                            l10n,
                            similarProducts,
                            otherProducts,
                            sellerProducts,
                          ),
                  ),
                ),
              ),
            ),
          ),

          // Sticky Bottom Action Bar
          _buildStickyBottomBar(
            context,
            isDark,
            cardBg,
            borderColor,
            subtextColor,
            l10n,
          ),
        ],
      ),
    );
  }

  /// Two-Column Responsive Layout for Tablets and Landscape orientation.
  Widget _buildTwoColumnLayout(
    BuildContext context,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color subtextColor,
    AppLocalizations? l10n,
    List<Product> similarProducts,
    List<Product> otherProducts,
    List<Product> sellerProducts,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column: Square image & thumbnail card + trust badges
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildUnifiedImageCard(
                    context,
                    isDark,
                    cardBg,
                    borderColor,
                    subtextColor,
                    l10n,
                  ),
                  const SizedBox(height: 16),
                  _buildTrustBadgeCard(
                    isDark,
                    cardBg,
                    borderColor,
                    subtextColor,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            // Right Column: Details, Specifications, Reviews
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProductDetailsCard(
                    context,
                    isDark,
                    cardBg,
                    borderColor,
                    subtextColor,
                  ),
                  const SizedBox(height: 18),
                  _buildAttributesCard(isDark, cardBg, borderColor),
                  const SizedBox(height: 20),
                  _buildReviewsSection(
                    isDark,
                    cardBg,
                    borderColor,
                    subtextColor,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 36),
        // Similar products & Other products below the 2 columns
        if (similarProducts.isNotEmpty) ...[
          _buildRecommendationsSection(
            title: 'Similar Products in ${_currentProduct.category}',
            products: similarProducts,
            isDark: isDark,
          ),
          const SizedBox(height: 28),
        ],
        if (otherProducts.isNotEmpty) ...[
          _buildRecommendationsSection(
            title: 'Other Products You May Like',
            products: otherProducts,
            isDark: isDark,
          ),
        ],
        if (_otherVariants.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildRelatedProductsSection('Other options', _otherVariants, isDark),
        ],
        if (sellerProducts.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildRelatedProductsSection(
            'More from this seller',
            sellerProducts,
            isDark,
          ),
        ],
      ],
    );
  }

  /// Single-Column Layout for Mobile Phones in Portrait orientation.
  Widget _buildSingleColumnLayout(
    BuildContext context,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color subtextColor,
    AppLocalizations? l10n,
    List<Product> similarProducts,
    List<Product> otherProducts,
    List<Product> sellerProducts,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Unified Square Image & Thumbnails Card
        _buildUnifiedImageCard(
          context,
          isDark,
          cardBg,
          borderColor,
          subtextColor,
          l10n,
        ),
        const SizedBox(height: 18),

        // 2. Product Details Card
        _buildProductDetailsCard(
          context,
          isDark,
          cardBg,
          borderColor,
          subtextColor,
        ),
        const SizedBox(height: 20),

        // 3. Attributes / Specifications Table
        _buildAttributesCard(isDark, cardBg, borderColor),
        const SizedBox(height: 24),

        // 4. Customer Reviews Section
        _buildReviewsSection(isDark, cardBg, borderColor, subtextColor),
        const SizedBox(height: 24),

        // 5. Similar Products
        if (similarProducts.isNotEmpty) ...[
          _buildRecommendationsSection(
            title: 'Similar Products in ${_currentProduct.category}',
            products: similarProducts,
            isDark: isDark,
          ),
          const SizedBox(height: 24),
        ],

        // 6. Other Products
        if (otherProducts.isNotEmpty) ...[
          _buildRecommendationsSection(
            title: 'Other Products You May Like',
            products: otherProducts,
            isDark: isDark,
          ),
        ],
        if (_otherVariants.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildRelatedProductsSection('Other options', _otherVariants, isDark),
        ],
        if (sellerProducts.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildRelatedProductsSection(
            'More from this seller',
            sellerProducts,
            isDark,
          ),
        ],
      ],
    );
  }

  /// Dedicated card containing the square product image (1:1 ratio) with rounded corners,
  /// SALE tag placed on it, and clean thumbnail selector below it.
  Widget _buildUnifiedImageCard(
    BuildContext context,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color subtextColor,
    AppLocalizations? l10n,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Square Product Image (1:1 aspect ratio always with rounded corners)
        AspectRatio(
          aspectRatio: 1.0,
          child: Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _galleryImages.isNotEmpty
                    ? Image.network(
                        _galleryImages[_selectedImageIndex.clamp(
                          0,
                          _galleryImages.length - 1,
                        )],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            ProductImageThumbnail(
                              imageUrl: null,
                              fallbackIcon: _currentProduct.fallbackIcon,
                              brandColor: widget.brandColor,
                              iconSize: 64,
                            ),
                      )
                    : ProductImageThumbnail(
                        imageUrl: _currentProduct.imageUrl,
                        fallbackIcon: _currentProduct.fallbackIcon,
                        brandColor: widget.brandColor,
                        iconSize: 64,
                      ),
                // Sale tag if old price exists (placed directly on the square product image)
                if (_currentProduct.oldPrice != null &&
                    _currentProduct.oldPrice!.isNotEmpty)
                  PositionedDirectional(
                    top: 14,
                    start: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        l10n?.saleTag ?? 'SALE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Thumbnail selector below the square image card (or skeleton loading while fetching extra images)
        if (_isLoadingLiveDetails && _galleryImages.length <= 1) ...[
          const SizedBox(height: 12),
          ShimmerLoading(
            child: SizedBox(
              height: 58,
              child: Row(
                children: List.generate(
                  4,
                  (index) => Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: const SkeletonBox(
                      width: 58,
                      height: 58,
                      borderRadius: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ] else if (_galleryImages.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _galleryImages.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = index == _selectedImageIndex;
                final selectedRingColor = isDark
                    ? Colors.white
                    : widget.brandColor;

                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedImageIndex = index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF161D26)
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? selectedRingColor : borderColor,
                        width: isSelected ? 2.5 : 1.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: selectedRingColor.withValues(
                                  alpha: isDark ? 0.35 : 0.25,
                                ),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.network(
                        _galleryImages[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          _currentProduct.fallbackIcon,
                          size: 20,
                          color: subtextColor,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  /// Product Details Card (Seller info, title, model, price, in stock, rating, description).
  Widget _buildProductDetailsCard(
    BuildContext context,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color subtextColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Seller Row (Fully rounded Avatar, Business Name, Brand, Optional Category Pill)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const ValueKey('product_detail_business_row'),
                  onTap: () {
                    final business = AppDataManager.instance
                        .resolveBusinessForProduct(_currentProduct);
                    Navigator.of(context).push(
                      RtlSlideRoute(
                        page: BusinessDetailPage(
                          business: business,
                          brandColor: widget.brandColor,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SellerAvatar(
                          imageUrl: _currentProduct.sellerAvatarUrl,
                          sellerBusiness: _currentProduct.sellerBusiness,
                          radius: 16,
                          brandColor: widget.brandColor,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      _currentProduct.sellerBusiness,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : const Color(0xFF1B232D),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 14,
                                    color: Colors.green,
                                  ),
                                ],
                              ),
                              if (_currentProduct.brand.isNotEmpty)
                                Text(
                                  _currentProduct.brand,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: subtextColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_currentProduct.category.isNotEmpty &&
                  _currentProduct.category.toLowerCase() != 'general') ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: widget.brandColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _currentProduct.category,
                    style: TextStyle(
                      color: widget.brandColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),

          const Divider(height: 24),

          // Product Title
          Text(
            _currentProduct.name,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),

          // Product Model
          Row(
            children: [
              Icon(Icons.tag_rounded, size: 14, color: subtextColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _currentProduct.model,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: subtextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Price Row (Price on Left, AFN on Right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: PriceTag(
                    price: _currentProduct.price,
                    oldPrice: _currentProduct.oldPrice,
                    fontSize: 24,
                    brandColor: widget.brandColor,
                    priceColor: widget.brandColor,
                    isDark: isDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // In Stock Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 13,
                      color: Colors.green,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'In Stock',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_isLoadingLiveDetails && _currentProduct.description.isEmpty) ...[
            const SizedBox(height: 14),
            const ShimmerLoading(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: double.infinity, height: 12),
                  SizedBox(height: 6),
                  SkeletonBox(width: double.infinity, height: 12),
                  SizedBox(height: 6),
                  SkeletonBox(width: 180, height: 12),
                ],
              ),
            ),
          ] else if (_currentProduct.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              _currentProduct.description,
              maxLines: _isDescriptionExpanded ? null : 3,
              overflow: _isDescriptionExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                height: 1.45,
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isDescriptionExpanded = !_isDescriptionExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  _isDescriptionExpanded ? 'Read less' : 'Read more',
                  style: TextStyle(
                    color: widget.brandColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Attributes / Specifications table.
  Widget _buildAttributesCard(bool isDark, Color cardBg, Color borderColor) {
    if (_isLoadingLiveDetails && _currentProduct.attributes.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Specifications & Attributes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1B232D),
            ),
          ),
          const SizedBox(height: 10),
          ShimmerLoading(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: const Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 90, height: 14),
                      SkeletonBox(width: 120, height: 14),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 80, height: 14),
                      SkeletonBox(width: 140, height: 14),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 100, height: 14),
                      SkeletonBox(width: 90, height: 14),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 70, height: 14),
                      SkeletonBox(width: 110, height: 14),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    int rowIndex = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Specifications & Attributes',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1B232D),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (_currentProduct.brand.isNotEmpty)
                _buildAttributeRow(
                  'Brand',
                  _currentProduct.brand,
                  isDark,
                  isEven: (rowIndex++ % 2 == 1),
                ),
              if (_currentProduct.model.isNotEmpty)
                _buildAttributeRow(
                  'Model',
                  _currentProduct.model,
                  isDark,
                  isEven: (rowIndex++ % 2 == 1),
                ),
              if (_currentProduct.category.isNotEmpty &&
                  _currentProduct.category.toLowerCase() != 'general')
                _buildAttributeRow(
                  'Category',
                  _currentProduct.category,
                  isDark,
                  isEven: (rowIndex++ % 2 == 1),
                ),
              ..._currentProduct.attributes.entries.map((entry) {
                return _buildAttributeRow(
                  entry.key,
                  entry.value,
                  isDark,
                  isEven: (rowIndex++ % 2 == 1),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  /// Customer Reviews Section.
  Widget _buildReviewsSection(
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color subtextColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Customer Reviews',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1B232D),
              ),
            ),
            Text(
              '${_currentProduct.reviewsCount} reviews',
              style: TextStyle(fontSize: 12, color: subtextColor),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Customer Reviews List (live reviews from server) or Skeleton loading
        if (_isLoadingLiveDetails && _liveReviews.isEmpty) ...[
          ShimmerLoading(
            child: Column(
              children: List.generate(
                2,
                (index) => Container(
                  margin: const EdgeInsets.only(bottom: 8.0),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SkeletonBox(width: 110, height: 14),
                          SkeletonBox(width: 60, height: 12),
                        ],
                      ),
                      SizedBox(height: 8),
                      SkeletonBox(width: 80, height: 12),
                      SizedBox(height: 8),
                      SkeletonBox(width: double.infinity, height: 12),
                      SizedBox(height: 4),
                      SkeletonBox(width: 200, height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ] else if (_liveReviews.isNotEmpty) ...[
          ..._liveReviews.map((rev) {
            final author = rev['author_name']?.toString() ?? 'Customer';
            final comment =
                rev['review']?.toString() ?? rev['comment']?.toString() ?? '';
            final dateStr = rev['created_at']?.toString() ?? '';
            final formattedDate = dateStr.isNotEmpty && dateStr.length >= 10
                ? dateStr.substring(0, 10)
                : 'Recent';

            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: _buildReviewCard(
                author: author,
                date: formattedDate,
                comment: comment,
                isDark: isDark,
                borderColor: borderColor,
                cardBg: cardBg,
              ),
            );
          }),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.rate_review_outlined,
                    size: 40,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No customer reviews yet for this product',
                    style: TextStyle(fontSize: 13, color: subtextColor),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Trust & Guarantee card for tablet left column.
  Widget _buildTrustBadgeCard(
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color subtextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          _buildTrustItem(
            icon: Icons.local_shipping_outlined,
            title: 'Express Delivery',
            subtitle: 'Delivered within 24-48 hours across Kabul',
            isDark: isDark,
            subtextColor: subtextColor,
          ),
          const Divider(height: 16),
          _buildTrustItem(
            icon: Icons.shield_outlined,
            title: 'Authenticity Guarantee',
            subtitle: '100% verified original genuine products',
            isDark: isDark,
            subtextColor: subtextColor,
          ),
          const Divider(height: 16),
          _buildTrustItem(
            icon: Icons.assignment_return_outlined,
            title: '7-Day Return Policy',
            subtitle: 'Hassle-free replacement if damaged',
            isDark: isDark,
            subtextColor: subtextColor,
          ),
        ],
      ),
    );
  }

  Widget _buildTrustItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
    required Color subtextColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 22, color: widget.brandColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10.5, color: subtextColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Recommendations horizontal carousel (Similar products / Other products).
  Widget _buildRecommendationsSection({
    required String title,
    required List<Product> products,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1B232D),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 365,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final prod = products[index];
              return SizedBox(
                width: 205,
                child: ProductCard(
                  product: prod,
                  brandColor: widget.brandColor,
                  isInCart: AppController.instance.isInCart(prod.id),
                  onViewProduct: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(
                          product: prod,
                          brandColor: widget.brandColor,
                        ),
                      ),
                    );
                  },
                  onAddToCart: (btnCtx) {
                    final inCart = AppController.instance.isInCart(prod.id);
                    if (!inCart) {
                      AppController.instance.addProductToCart(prod);
                      flyProductToCart(
                        context: btnCtx,
                        product: prod,
                        brandColor: widget.brandColor,
                        targetKey: _cartKey,
                      );
                    } else {
                      AppController.instance.removeProductFromCart(prod.id);
                    }
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Sticky Bottom Action Bar.
  Widget _buildStickyBottomBar(
    BuildContext context,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color subtextColor,
    AppLocalizations? l10n,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(top: BorderSide(color: borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppResponsive.defaultMaxContentWidth,
            ),
            child: Row(
              children: [
                // Total Price display
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total Price',
                        style: TextStyle(
                          fontSize: 11,
                          color: subtextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      PriceTag(
                        price: _currentProduct.price,
                        oldPrice: _currentProduct.oldPrice,
                        fontSize: 18,
                        brandColor: widget.brandColor,
                        priceColor: isDark
                            ? Colors.white
                            : const Color(0xFF1B232D),
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Add to Cart Button
                ListenableBuilder(
                  listenable: AppController.instance,
                  builder: (context, _) {
                    final isInCart = AppController.instance.isInCart(
                      _currentProduct.id,
                    );

                    return Builder(
                      builder: (btnCtx) {
                        return FilledButton.icon(
                          onPressed: () {
                            if (!isInCart) {
                              AppController.instance.addProductToCart(
                                _currentProduct,
                              );
                              flyProductToCart(
                                context: btnCtx,
                                product: _currentProduct,
                                brandColor: widget.brandColor,
                                targetKey: _cartKey,
                              );
                            } else {
                              AppController.instance.removeProductFromCart(
                                _currentProduct.id,
                              );
                            }
                          },
                          icon: Icon(
                            isInCart
                                ? Icons.shopping_cart_rounded
                                : Icons.add_shopping_cart_rounded,
                            size: 18,
                          ),
                          label: Text(
                            isInCart
                                ? (l10n?.addedToCart ?? 'In Cart')
                                : (l10n?.addToCart ?? 'Add to Cart'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: isInCart
                                ? Colors.green.shade600
                                : widget.brandColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAttributeRow(
    String label,
    String value,
    bool isDark, {
    required bool isEven,
  }) {
    final rowBg = isEven
        ? (isDark ? const Color(0xFF161D26) : const Color(0xFFF9FAFB))
        : Colors.transparent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: rowBg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : const Color(0xFF1B232D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard({
    required String author,
    required String date,
    required String comment,
    required bool isDark,
    required Color borderColor,
    required Color cardBg,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: isDark
                    ? const Color(0xFF2C394A)
                    : Colors.grey.shade200,
                child: Text(
                  author.isNotEmpty ? author[0].toUpperCase() : 'U',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B232D),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          size: 11,
                          color: Colors.green,
                        ),
                        SizedBox(width: 3),
                        Text(
                          'Verified Buyer',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                date,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
