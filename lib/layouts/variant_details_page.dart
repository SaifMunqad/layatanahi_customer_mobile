import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail/variant_gallery_and_summary.dart';
import 'package:layatanahi_mobile/layouts/product_detail/variant_specs_stocks_reviews.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/discover_search_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Full detail screen for a single product variant.
///
/// Loads `GET /api/v1/customer/variants/{variant_id}` and shows:
/// - Photo gallery, brand, title, and aggregated price range
/// - Every seller/branch currently offering the variant (`available_stocks`)
/// - Specifications and review summary
///
/// Each seller row can add that exact stock lot to the cart using its
/// base64-encoded stock ID, which checkout expects.
class VariantDetailsPage extends StatefulWidget {
  /// Backend identifier of the variant to display.
  final String variantId;

  /// Optional search result used for instant placeholder title/photo.
  final VariantSearchResult? initialResult;

  /// Accent color applied across buttons, borders, and highlights.
  final Color brandColor;

  /// Whether to query `/v1/customer/products/variant/{id}` before
  /// `/v1/customer/variants/{id}` (used for `scout_variants` search results).
  final bool preferProductVariantEndpoint;

  /// Creates a [VariantDetailsPage].
  const VariantDetailsPage({
    super.key,
    required this.variantId,
    this.initialResult,
    this.brandColor = Colors.cyan,
    this.preferProductVariantEndpoint = false,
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
      preferProductVariantEndpoint: widget.preferProductVariantEndpoint,
    );
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.success && result.details != null) {
        _details = result.details;
        _selectedPhoto = 0;
      } else {
        _errorMessage = sanitizeUserErrorMessage(
          result.message,
          fallback: 'Unable to load variant details',
        );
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
      category: details.category ?? '',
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
              child: _buildBody(isDark),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    if (_isLoading && _details == null) {
      return const VariantDetailsSkeleton();
    }

    if (_details == null) {
      return VariantDetailsErrorState(
        message: _errorMessage ?? 'Unable to load variant details',
        brandColor: widget.brandColor,
        onRetry: _loadDetails,
      );
    }

    final details = _details!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VariantImageGallery(
          photos: details.photos,
          fallbackPhoto: widget.initialResult?.primaryPhoto,
          selectedPhotoIndex: _selectedPhoto,
          brandColor: widget.brandColor,
          isDark: isDark,
          onSelectPhoto: (index) => setState(() => _selectedPhoto = index),
        ),
        const SizedBox(height: 16),
        VariantSummaryCard(
          details: details,
          brandColor: widget.brandColor,
          isDark: isDark,
        ),
        const SizedBox(height: 20),
        VariantSpecificationsCard(details: details, isDark: isDark),
        const SizedBox(height: 24),
        VariantAvailableStocksSection(
          details: details,
          brandColor: widget.brandColor,
          isDark: isDark,
          onOpenStock: (stock) => _openStockProduct(stock, details),
          onAddStock: _addStockToCart,
        ),
        if (details.reviews.reviews.isNotEmpty) ...[
          const SizedBox(height: 24),
          VariantReviewsSection(details: details, isDark: isDark),
        ],
      ],
    );
  }
}
