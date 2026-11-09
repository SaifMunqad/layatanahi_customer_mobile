import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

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
  int _selectedImageIndex = 0;
  bool _isFavorite = false;
  bool _isDescriptionExpanded = false;

  List<String> get _galleryImages {
    final imgs = widget.product.allImages;
    if (imgs.isEmpty) {
      return const [];
    }
    return imgs;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF10151C) : const Color(0xFFF7F9FB);
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    final isTablet = AppResponsive.isTablet(context);
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final bool useTwoColumn = isTablet || isLandscape;

    // Filter similar products (same category, different id)
    final similarProducts = Product.sampleProducts
        .where((p) => p.id != widget.product.id && p.category == widget.product.category)
        .toList();

    // Filter other products (different categories)
    final otherProducts = Product.sampleProducts
        .where((p) => p.id != widget.product.id && p.category != widget.product.category)
        .take(6)
        .toList();

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        // Product name is directly the AppBar title as requested
        title: Text(
          widget.product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove from wishlist' : 'Add to wishlist',
            icon: Icon(
              _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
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
                tooltip: 'Cart',
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () => showCartBottomSheet(context, widget.brandColor),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: AppResponsive.padding(context, defaultHorizontal: 16.0)
                  .copyWith(top: 12, bottom: 32),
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
                        ),
                ),
              ),
            ),
          ),

          // Sticky Bottom Action Bar
          _buildStickyBottomBar(context, isDark, cardBg, borderColor, subtextColor, l10n),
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
                  _buildUnifiedImageCard(context, isDark, cardBg, borderColor, subtextColor, l10n),
                  const SizedBox(height: 16),
                  _buildTrustBadgeCard(isDark, cardBg, borderColor, subtextColor),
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
                  _buildProductDetailsCard(context, isDark, cardBg, borderColor, subtextColor),
                  const SizedBox(height: 18),
                  _buildAttributesCard(isDark, cardBg, borderColor),
                  const SizedBox(height: 20),
                  _buildReviewsSection(isDark, cardBg, borderColor, subtextColor),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 36),
        // Similar products & Other products below the 2 columns
        if (similarProducts.isNotEmpty) ...[
          _buildRecommendationsSection(
            title: 'Similar Products in ${widget.product.category}',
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
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Unified Square Image & Thumbnails Card
        _buildUnifiedImageCard(context, isDark, cardBg, borderColor, subtextColor, l10n),
        const SizedBox(height: 18),

        // 2. Product Details Card
        _buildProductDetailsCard(context, isDark, cardBg, borderColor, subtextColor),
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
            title: 'Similar Products in ${widget.product.category}',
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
      ],
    );
  }

  /// Unified card containing the square product image (1:1) and the thumbnail
  /// selector inside the same card without division.
  Widget _buildUnifiedImageCard(
    BuildContext context,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color subtextColor,
    AppLocalizations? l10n,
  ) {
    return Container(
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Square Product Image (1:1 aspect ratio for all images)
          AspectRatio(
            aspectRatio: 1.0,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _galleryImages.isNotEmpty
                      ? Image.network(
                          _galleryImages[
                              _selectedImageIndex.clamp(0, _galleryImages.length - 1)],
                          fit: BoxFit.contain, // pristine square display for all types of images
                          errorBuilder: (context, error, stackTrace) =>
                              ProductImageThumbnail(
                            imageUrl: null,
                            fallbackIcon: widget.product.fallbackIcon,
                            brandColor: widget.brandColor,
                            iconSize: 64,
                          ),
                        )
                      : ProductImageThumbnail(
                          imageUrl: widget.product.imageUrl,
                          fallbackIcon: widget.product.fallbackIcon,
                          brandColor: widget.brandColor,
                          iconSize: 64,
                        ),
                ),
                // Sale tag if old price exists
                if (widget.product.oldPrice != null &&
                    widget.product.oldPrice!.isNotEmpty)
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
                // Image counter tag if gallery has multiple photos
                if (_galleryImages.length > 1)
                  PositionedDirectional(
                    bottom: 12,
                    end: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_selectedImageIndex + 1} / ${_galleryImages.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Under that: Thumbnail selector for changing images inside the same card (not divided)
          if (_galleryImages.length > 1) ...[
            Divider(height: 1, thickness: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
              child: SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _galleryImages.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = index == _selectedImageIndex;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedImageIndex = index);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 56,
                        height: 56,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF161D26) : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? widget.brandColor : borderColor,
                            width: isSelected ? 2.5 : 1.0,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: widget.brandColor.withValues(alpha: 0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Image.network(
                            _galleryImages[index],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              widget.product.fallbackIcon,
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
            ),
          ],
        ],
      ),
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
          // Seller Row (Avatar, Business Name, Brand, Category Pill)
          Row(
            children: [
              SellerAvatar(
                imageUrl: widget.product.sellerAvatarUrl,
                sellerBusiness: widget.product.sellerBusiness,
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
                            widget.product.sellerBusiness,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF1B232D),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: Colors.blueAccent,
                        ),
                      ],
                    ),
                    if (widget.product.brand.isNotEmpty)
                      Text(
                        'Brand: ${widget.product.brand}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: subtextColor,
                        ),
                      ),
                  ],
                ),
              ),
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
                  widget.product.category,
                  style: TextStyle(
                    color: widget.brandColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          // Product Title
          Text(
            widget.product.name,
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
                  widget.product.model,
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
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              PriceTag(
                price: widget.product.price,
                oldPrice: widget.product.oldPrice,
                fontSize: 24,
                brandColor: widget.brandColor,
                priceColor: widget.brandColor,
                isDark: isDark,
              ),
              const Spacer(),
              // In Stock Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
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

          // Rating Score & Reviews summary
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.shade700,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, size: 13, color: Colors.white),
                    const SizedBox(width: 2),
                    Text(
                      '${widget.product.rating ?? 4.9}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${widget.product.reviewsCount > 0 ? widget.product.reviewsCount : 124} customer reviews)',
                style: TextStyle(
                  fontSize: 12,
                  color: subtextColor,
                ),
              ),
            ],
          ),

          if (widget.product.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              widget.product.description,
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
              _buildAttributeRow(
                'Brand',
                widget.product.brand.isNotEmpty ? widget.product.brand : 'Standard',
                isDark,
                isEven: false,
              ),
              _buildAttributeRow(
                'Model',
                widget.product.model,
                isDark,
                isEven: true,
              ),
              _buildAttributeRow(
                'Category',
                widget.product.category,
                isDark,
                isEven: false,
              ),
              _buildAttributeRow(
                'Condition',
                'Brand New (Original Pack)',
                isDark,
                isEven: true,
              ),
              _buildAttributeRow(
                'Dispatched From',
                'Kabul, Afghanistan (Next Day Delivery)',
                isDark,
                isEven: false,
              ),
              ...widget.product.attributes.entries.map((entry) {
                return _buildAttributeRow(
                  entry.key,
                  entry.value,
                  isDark,
                  isEven: true,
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
              '${widget.product.reviewsCount > 0 ? widget.product.reviewsCount : 124} reviews',
              style: TextStyle(fontSize: 12, color: subtextColor),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Rating Breakdown Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Column(
                children: [
                  Text(
                    '${widget.product.rating ?? 4.9}',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Row(
                    children: [
                      Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                      Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                      Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                      Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                      Icon(Icons.star_half_rounded, size: 16, color: Colors.amber),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'out of 5.0',
                    style: TextStyle(fontSize: 11, color: subtextColor),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    _buildRatingBar(5, 0.85, isDark, widget.brandColor),
                    _buildRatingBar(4, 0.10, isDark, widget.brandColor),
                    _buildRatingBar(3, 0.03, isDark, widget.brandColor),
                    _buildRatingBar(2, 0.01, isDark, widget.brandColor),
                    _buildRatingBar(1, 0.01, isDark, widget.brandColor),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Sample Reviews
        _buildReviewCard(
          author: 'Ahmad Wali Rahimi',
          rating: 5,
          date: '2 days ago',
          comment:
              'Exceptional quality! Exactly as described by the seller. Fast delivery in Kabul within 24 hours. Highly recommended!',
          isDark: isDark,
          borderColor: borderColor,
          cardBg: cardBg,
        ),
        const SizedBox(height: 8),
        _buildReviewCard(
          author: 'Zabihullah Naderi',
          rating: 5,
          date: '1 week ago',
          comment:
              '100% genuine and verified product. Packaging was pristine and works flawlessly. Very satisfied with Layatanahi store!',
          isDark: isDark,
          borderColor: borderColor,
          cardBg: cardBg,
        ),
        const SizedBox(height: 8),
        _buildReviewCard(
          author: 'Maryam Karimi',
          rating: 4,
          date: '2 weeks ago',
          comment:
              'Great build quality and very responsive customer service. Will definitely purchase again.',
          isDark: isDark,
          borderColor: borderColor,
          cardBg: cardBg,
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
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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
          height: 270,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final prod = products[index];
              return SizedBox(
                width: 180,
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
                      AppController.instance.forceShowCart();
                      AppController.instance.addProductToCart(prod);
                      flyProductToCart(
                        context: btnCtx,
                        product: prod,
                        brandColor: widget.brandColor,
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
                        price: widget.product.price,
                        oldPrice: widget.product.oldPrice,
                        fontSize: 18,
                        brandColor: widget.brandColor,
                        priceColor: isDark ? Colors.white : const Color(0xFF1B232D),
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
                    final isInCart = AppController.instance.isInCart(widget.product.id);

                    return Builder(
                      builder: (btnCtx) {
                        return FilledButton.icon(
                          onPressed: () {
                            if (!isInCart) {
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
                            backgroundColor:
                                isInCart ? Colors.green.shade600 : widget.brandColor,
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

  Widget _buildRatingBar(int stars, double percentage, bool isDark, Color brandColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text(
            '$stars',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star_rounded, size: 12, color: Colors.amber),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percentage,
                minHeight: 6,
                backgroundColor: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(brandColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard({
    required String author,
    required int rating,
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
                backgroundColor: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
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
          Row(
            children: List.generate(
              5,
              (i) => Icon(
                i < rating ? Icons.star_rounded : Icons.star_border_rounded,
                size: 14,
                color: Colors.amber,
              ),
            ),
          ),
          const SizedBox(height: 6),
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
