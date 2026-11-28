import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/services/product_listing_controller.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/catalog_listing_widgets.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Dedicated page displaying paginated products belonging to a chosen
/// [CategoryItem] via `GET /api/v1/customer/products?category_id={id}`.
class CategoryProductsPage extends StatefulWidget {
  /// Selected category whose products are displayed.
  final CategoryItem category;

  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [CategoryProductsPage].
  const CategoryProductsPage({
    super.key,
    required this.category,
    this.brandColor = Colors.cyan,
  });

  @override
  State<CategoryProductsPage> createState() => _CategoryProductsPageState();
}

class _CategoryProductsPageState extends State<CategoryProductsPage> {
  final GlobalKey _cartKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  late ProductListingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _scrollController.addListener(_onScroll);
    _controller.loadInitial();
  }

  @override
  void didUpdateWidget(covariant CategoryProductsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category.id != widget.category.id ||
        oldWidget.category.title != widget.category.title) {
      final numericId = int.tryParse(widget.category.id.trim());
      _controller.setScope(
        categoryId: numericId,
        clearCategoryId: numericId == null,
        useLocalFallback: numericId == null,
        localScopeFilter: _localFilter,
      );
    }
  }

  ProductListingController _createController() {
    final numericId = int.tryParse(widget.category.id.trim());
    return ProductListingController(
      initialQuery: ProductQueryParams(
        categoryId: numericId,
        page: 1,
        perPage: 20,
      ),
      useLocalFallback: numericId == null,
      localScopeFilter: _localFilter,
    );
  }

  List<Product> _localFilter(List<Product> all) {
    final catTitle = widget.category.title.toLowerCase().trim();
    if (catTitle.isEmpty) return all;
    return all.where((p) {
      final pCat = p.category.toLowerCase().trim();
      return pCat.isNotEmpty &&
          (pCat == catTitle ||
              pCat.contains(catTitle) ||
              catTitle.contains(pCat));
    }).toList();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 280) {
      _controller.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? const Color(0xFF10151C) : const Color(0xFFF7F9FB);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.category.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              widget.category.count,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: AppController.instance,
            builder: (context, _) {
              final totalCount = AppController.instance.cartItemCount;
              return IconButton(
                key: _cartKey,
                tooltip: 'Cart',
                icon: Badge(
                  isLabelVisible: totalCount > 0,
                  label: Text('$totalCount'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () => showCartBottomSheet(context, widget.brandColor),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: widget.brandColor,
        onRefresh: _controller.refresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppResponsive.padding(context, defaultHorizontal: 12.0)
              .copyWith(top: 10, bottom: 120),
          children: [
            CatalogSearchAndFilterBar(
              controller: _controller,
              brandColor: widget.brandColor,
              searchHint: 'Search in ${widget.category.title}...',
              showCategoryFilter: false,
            ),
            const SizedBox(height: 12),
            CatalogListingBody(
              controller: _controller,
              brandColor: widget.brandColor,
              cartKey: _cartKey,
              showCategoryFilter: false,
              emptyTitle: 'No products in ${widget.category.title} yet',
              emptySubtitle:
                  'Check back soon or adjust your search and filters.',
            ),
          ],
        ),
      ),
    );
  }
}
