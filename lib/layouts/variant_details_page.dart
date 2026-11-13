import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/discover_search_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Full detail screen for a single product variant.
///
/// Loads `GET /api/v1/customer/variants/{variant_id}` and shows:
/// - Photo gallery, brand, title and aggregated price range
/// - Every seller/branch currently offering the variant (`available_stocks`)
/// - Specifications and review summary
///
/// Each seller row can add that exact stock lot to the cart using its
/// base64-encoded stock ID, which is what checkout expects.
class VariantDetailsPage extends StatefulWidget {
  final String variantId;
  final VariantSearchResult? initialResult;
  final Color brandColor;

  const VariantDetailsPage({
    super.key,
    required this.variantId,
    this.initialResult,
    this.brandColor = Colors.cyan,
  });

  @override
  State<VariantDetailsPage> createState() => _VariantDetailsPageState();
}

class _VariantDetailsPageState extends State<VariantDetailsPage> {
  VariantDetails? _details;
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedPhoto = 0;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await DiscoverSearchService.instance.fetchVariantDetails(
      widget.variantId,
    );
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.success && result.details != null) {
        _details = result.details;
        _selectedPhoto = 0;
      } else {
        _errorMessage = result.message ?? 'Unable to load variant details';
      }
    });
  }

  void _addStockToCart(AvailableStock stock) {
    final details = _details;
    if (details == null) return;

    final product = _productFromStock(stock, details);
    AppController.instance.addProductToCart(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${details.title} added from ${stock.effectiveStoreName}',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Opens the full product detail page for this seller's specific stock lot.
  void _openStockProduct(AvailableStock stock, VariantDetails details) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(
          product: _productFromStock(stock, details),
          brandColor: widget.brandColor,
        ),
      ),
    );
  }

  Product _productFromStock(AvailableStock stock, VariantDetails details) {
    final photo = details.photos.isNotEmpty
        ? details.photos.first
        : widget.initialResult?.primaryPhoto;
    final modelLine = details.specifications
        .take(2)
        .map((spec) => spec.value)
        .join(' • ');

    return stock.toProduct(
      title: details.title,
      brand: details.brandName,
      image: photo,
      images: details.photos,
      model: modelLine,
      category: details.category ?? 'General',
      description: details.description ?? '',
      attributes: details.specificationsMap,
      rating: details.reviews.hasReviews ? details.reviews.averageRating : null,
      reviewsCount: details.reviews.totalReviews,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark
        ? const Color(0xFF10151C)
        : const Color(0xFFF7F9FB);
    final title =
        _details?.title ?? widget.initialResult?.title ?? 'Product Details';

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        color: widget.brandColor,
        onRefresh: _loadDetails,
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
              child: _buildBody(context, isDark),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, bool isDark) {
    if (_isLoading && _details == null) {
      return _buildSkeleton(context);
    }

    if (_details == null) {
      return _buildErrorState();
    }

    final details = _details!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGallery(details, isDark),
        const SizedBox(height: 16),
        _buildSummaryCard(details, isDark),
        const SizedBox(height: 20),
        _buildSpecificationsCard(details, isDark),
        const SizedBox(height: 24),
        _buildAvailableStocksSection(context, details, isDark),
        if (details.reviews.reviews.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildReviewsSection(details, isDark),
        ],
      ],
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AspectRatio(
          aspectRatio: 1.0,
          child: ShimmerLoading(
            child: SkeletonBox(
              width: double.infinity,
              height: double.infinity,
              borderRadius: 20,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ShimmerLoading(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 90, height: 12),
                SizedBox(height: 10),
                SkeletonBox(width: double.infinity, height: 20),
                SizedBox(height: 8),
                SkeletonBox(width: 180, height: 14),
                SizedBox(height: 18),
                SkeletonBox(width: 140, height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64.0),
      child: Column(
        children: [
          Icon(Icons.wifi_off_rounded, size: 54, color: Colors.orange.shade400),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Unable to load variant details',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.brandColor,
              foregroundColor: Colors.white,
            ),
            onPressed: _loadDetails,
          ),
        ],
      ),
    );
  }

  Widget _buildGallery(VariantDetails details, bool isDark) {
    if (details.photos.isEmpty) {
      return AspectRatio(
        aspectRatio: 1.0,
        child: ProductImageThumbnail(
          imageUrl: widget.initialResult?.primaryPhoto,
          brandColor: widget.brandColor,
          borderRadius: 20,
          iconSize: 64,
        ),
      );
    }

    final selected = _selectedPhoto.clamp(0, details.photos.length - 1);

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.0,
          child: ProductImageThumbnail(
            imageUrl: details.photos[selected],
            brandColor: widget.brandColor,
            borderRadius: 20,
            iconSize: 64,
          ),
        ),
        if (details.photos.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: details.photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = index == selected;
                final ringColor = isDark ? Colors.white : widget.brandColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPhoto = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? ringColor
                            : (isDark
                                  ? const Color(0xFF2C394A)
                                  : Colors.grey.shade200),
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    child: ProductImageThumbnail(
                      imageUrl: details.photos[index],
                      brandColor: widget.brandColor,
                      borderRadius: 9,
                      iconSize: 20,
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

  Widget _buildSummaryCard(VariantDetails details, bool isDark) {
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final priceRange =
        details.maxPrice != null && details.maxPrice! > details.startingPrice
        ? '${details.startingPriceLabel} – ${formatCatalogMoney(details.maxPrice, details.currency)}'
        : details.startingPriceLabel;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (details.brandName.isNotEmpty) ...[
            Row(
              children: [
                Icon(
                  Icons.verified_rounded,
                  size: 15,
                  color: widget.brandColor,
                ),
                const SizedBox(width: 5),
                Text(
                  details.brandName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: widget.brandColor,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Text(
            details.title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          if (details.reviews.hasReviews) ...[
            const SizedBox(height: 10),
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
                      const Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        details.reviews.averageRating.toStringAsFixed(1),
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
                  '(${details.reviews.totalReviews} customer reviews)',
                  style: TextStyle(fontSize: 12, color: subtextColor),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  priceRange,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: widget.brandColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      (details.totalQuantity > 0
                              ? Colors.green
                              : Colors.redAccent)
                          .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      details.totalQuantity > 0
                          ? Icons.check_circle_rounded
                          : Icons.remove_circle_outline_rounded,
                      size: 13,
                      color: details.totalQuantity > 0
                          ? Colors.green
                          : Colors.redAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      details.totalQuantity > 0
                          ? '${details.totalQuantity} in stock'
                          : 'Out of stock',
                      style: TextStyle(
                        color: details.totalQuantity > 0
                            ? Colors.green
                            : Colors.redAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${details.stocksCount} ${details.stocksCount == 1 ? "seller offers" : "sellers offer"} this variant',
            style: TextStyle(fontSize: 12, color: subtextColor),
          ),
          if (details.description != null &&
              details.description!.isNotEmpty) ...[
            const Divider(height: 26),
            Text(
              details.description!,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSpecificationsCard(VariantDetails details, bool isDark) {
    final rows = <MapEntry<String, String>>[];
    if (details.brandName.isNotEmpty) {
      rows.add(MapEntry('Brand', details.brandName));
    }
    if (details.category != null && details.category!.isNotEmpty) {
      rows.add(MapEntry('Category', details.category!));
    }
    rows.addAll(
      details.specifications.map((spec) => MapEntry(spec.name, spec.value)),
    );

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Specifications & Attributes',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: i.isOdd
                      ? (isDark
                            ? Colors.white.withValues(alpha: 0.02)
                            : Colors.grey.shade50)
                      : Colors.transparent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          rows[i].key,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          rows[i].value,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvailableStocksSection(
    BuildContext context,
    VariantDetails details,
    bool isDark,
  ) {
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Available Sellers & Stock',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              '${details.availableStocks.length}',
              style: TextStyle(fontSize: 12, color: subtextColor),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (details.availableStocks.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 40,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Currently out of stock from all sellers.',
                    style: TextStyle(fontSize: 13, color: subtextColor),
                  ),
                ],
              ),
            ),
          )
        else
          ...details.availableStocks.map(
            (stock) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildStockRow(stock, details, isDark),
            ),
          ),
      ],
    );
  }

  Widget _buildStockRow(
    AvailableStock stock,
    VariantDetails details,
    bool isDark,
  ) {
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final canAdd = stock.availableQuantity > 0;

    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => _openStockProduct(stock, details),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ProductImageThumbnail(
            imageUrl: stock.storeLogo,
            width: 46,
            height: 46,
            borderRadius: 23,
            fallbackIcon: Icons.storefront_rounded,
            brandColor: widget.brandColor,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stock.effectiveStoreName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${stock.branchName ?? 'Main Branch'} • ${stock.availableQuantity} in stock',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: subtextColor),
                ),
                const SizedBox(height: 6),
                Text(
                  stock.priceLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: canAdd ? Colors.green : subtextColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 34,
            child: FilledButton(
              onPressed: canAdd ? () => _addStockToCart(stock) : null,
              style: FilledButton.styleFrom(
                backgroundColor: widget.brandColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Add',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(VariantDetails details, bool isDark) {
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Customer Reviews',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              '${details.reviews.totalReviews} reviews',
              style: TextStyle(fontSize: 12, color: subtextColor),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...details.reviews.reviews.take(5).map((review) {
          final author =
              review['author_name']?.toString() ??
              review['user_name']?.toString() ??
              'Customer';
          final comment =
              review['review']?.toString() ??
              review['comment']?.toString() ??
              '';
          final rating = review['rating'] is num
              ? (review['rating'] as num).toInt()
              : 5;
          final date = review['created_at']?.toString() ?? '';
          final formattedDate = date.isNotEmpty && date.length >= 10
              ? date.substring(0, 10)
              : 'Recent';

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        formattedDate,
                        style: TextStyle(fontSize: 10.5, color: subtextColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(
                      5,
                      (index) => Icon(
                        index < rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 14,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                  if (comment.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      comment,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: subtextColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
