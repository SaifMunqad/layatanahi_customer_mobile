import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/services/customer_catalog_repository.dart';

/// Result returned by [showCatalogFilterBottomSheet] when the user applies
/// updated sort/filter choices.
class CatalogFilterSelection {
  /// Selected sort option.
  final ProductSortOption sort;

  /// Selected category ID (when category filtering is enabled).
  final int? categoryId;

  /// Selected brand ID.
  final int? brandId;

  /// Optional minimum price in AFN.
  final double? minPrice;

  /// Optional maximum price in AFN.
  final double? maxPrice;

  /// Whether to restrict results to in-stock items only.
  final bool? available;

  /// Creates a [CatalogFilterSelection].
  const CatalogFilterSelection({
    required this.sort,
    this.categoryId,
    this.brandId,
    this.minPrice,
    this.maxPrice,
    this.available,
  });
}

/// Opens a bottom sheet letting the user configure sort order, brand,
/// optional category, price range (AFN), and stock availability.
Future<CatalogFilterSelection?> showCatalogFilterBottomSheet({
  required BuildContext context,
  required ProductQueryParams currentQuery,
  required Color brandColor,
  bool showCategoryFilter = true,
}) {
  return showModalBottomSheet<CatalogFilterSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CatalogFilterBottomSheet(
      currentQuery: currentQuery,
      brandColor: brandColor,
      showCategoryFilter: showCategoryFilter,
    ),
  );
}

class _CatalogFilterBottomSheet extends StatefulWidget {
  final ProductQueryParams currentQuery;
  final Color brandColor;
  final bool showCategoryFilter;

  const _CatalogFilterBottomSheet({
    required this.currentQuery,
    required this.brandColor,
    required this.showCategoryFilter,
  });

  @override
  State<_CatalogFilterBottomSheet> createState() =>
      _CatalogFilterBottomSheetState();
}

class _CatalogFilterBottomSheetState extends State<_CatalogFilterBottomSheet> {
  late ProductSortOption _sort;
  int? _categoryId;
  int? _brandId;
  bool _inStockOnly = false;
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;

  FilterOptionsData _options = const FilterOptionsData();
  bool _loadingOptions = true;

  @override
  void initState() {
    super.initState();
    _sort = widget.currentQuery.sort;
    _categoryId = widget.currentQuery.categoryId;
    _brandId = widget.currentQuery.brandId;
    _inStockOnly = widget.currentQuery.available == true;
    _minCtrl = TextEditingController(
      text: widget.currentQuery.minPrice != null
          ? widget.currentQuery.minPrice!.round().toString()
          : '',
    );
    _maxCtrl = TextEditingController(
      text: widget.currentQuery.maxPrice != null
          ? widget.currentQuery.maxPrice!.round().toString()
          : '',
    );
    _loadFilterOptions();
  }

  Future<void> _loadFilterOptions() async {
    final data = await CustomerCatalogRepository.instance.fetchFilterOptions();
    if (!mounted) return;
    setState(() {
      _options = data;
      _loadingOptions = false;
    });
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  void _resetAll() {
    setState(() {
      _sort = ProductSortOption.latest;
      if (widget.showCategoryFilter) {
        _categoryId = null;
      }
      _brandId = null;
      _inStockOnly = false;
      _minCtrl.clear();
      _maxCtrl.clear();
    });
  }

  void _apply() {
    final minVal = double.tryParse(_minCtrl.text.trim().replaceAll(',', ''));
    final maxVal = double.tryParse(_maxCtrl.text.trim().replaceAll(',', ''));
    Navigator.of(context).pop(
      CatalogFilterSelection(
        sort: _sort,
        categoryId: widget.showCategoryFilter
            ? _categoryId
            : widget.currentQuery.categoryId,
        brandId: _brandId,
        minPrice: minVal != null && minVal >= 0 ? minVal : null,
        maxPrice: maxVal != null && maxVal > 0 ? maxVal : null,
        available: _inStockOnly ? true : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF171E27) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Filter & Sort',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _resetAll,
                  child: Text(
                    'Reset',
                    style: TextStyle(color: widget.brandColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Sort By',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildChoiceChip(
                  label: 'Latest',
                  selected: _sort == ProductSortOption.latest,
                  onTap: () => setState(() => _sort = ProductSortOption.latest),
                ),
                _buildChoiceChip(
                  label: 'Price: Low to High',
                  selected: _sort == ProductSortOption.priceAsc,
                  onTap: () =>
                      setState(() => _sort = ProductSortOption.priceAsc),
                ),
                _buildChoiceChip(
                  label: 'Price: High to Low',
                  selected: _sort == ProductSortOption.priceDesc,
                  onTap: () =>
                      setState(() => _sort = ProductSortOption.priceDesc),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Price Range (AFN)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Min Price',
                      hintText: 'e.g. 500',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Max Price',
                      hintText: 'e.g. 50000',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'In stock only',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              activeTrackColor: widget.brandColor,
              value: _inStockOnly,
              onChanged: (val) => setState(() => _inStockOnly = val),
            ),
            if (_loadingOptions)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else ...[
              if (widget.showCategoryFilter && _options.categories.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Category',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildChoiceChip(
                      label: 'All Categories',
                      selected: _categoryId == null,
                      onTap: () => setState(() => _categoryId = null),
                    ),
                    ..._options.categories.take(20).map(
                      (cat) => _buildChoiceChip(
                        label: cat.name,
                        selected: _categoryId == cat.id,
                        onTap: () => setState(() => _categoryId = cat.id),
                      ),
                    ),
                  ],
                ),
              ],
              if (_options.brands.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text(
                  'Brand',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildChoiceChip(
                      label: 'All Brands',
                      selected: _brandId == null,
                      onTap: () => setState(() => _brandId = null),
                    ),
                    ..._options.brands.take(20).map(
                      (brand) => _buildChoiceChip(
                        label: brand.name,
                        selected: _brandId == brand.id,
                        onTap: () => setState(() => _brandId = brand.id),
                      ),
                    ),
                  ],
                ),
              ],
            ],
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: borderColor)),
              ),
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: widget.brandColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _apply,
                  child: const Text(
                    'Apply Filters',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: selected,
      selectedColor: widget.brandColor.withValues(alpha: 0.18),
      checkmarkColor: widget.brandColor,
      onSelected: (_) => onTap(),
    );
  }
}
