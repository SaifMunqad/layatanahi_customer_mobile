import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/business/business_detail_sections.dart';
import 'package:layatanahi_mobile/layouts/business/business_shared_widgets.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/product_listing_controller.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/catalog_listing_widgets.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Full business storefront page displaying profile metadata, contact channels,
/// physical branches, a branch selector, and live paginated products from
/// `GET /api/v1/customer/products`.
class BusinessDetailPage extends StatefulWidget {
  /// Business item to inspect.
  final BusinessItem business;

  /// Optional branch pre-selected when opening the storefront directly for a
  /// branch.
  final BusinessBranch? initialBranch;

  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [BusinessDetailPage].
  const BusinessDetailPage({
    super.key,
    required this.business,
    this.initialBranch,
    this.brandColor = Colors.cyan,
  });

  @override
  State<BusinessDetailPage> createState() => _BusinessDetailPageState();
}

class _BusinessDetailPageState extends State<BusinessDetailPage> {
  final GlobalKey _cartKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  late BusinessItem _business;
  late ProductListingController _controller;
  String? _selectedBranchId;

  @override
  void initState() {
    super.initState();
    _business = widget.business;
    final initialBranchId = widget.initialBranch?.id.trim();
    _selectedBranchId =
        initialBranchId != null && initialBranchId.isNotEmpty
            ? initialBranchId
            : null;
    _controller = _createController();
    _scrollController.addListener(_onScroll);
    _controller.loadInitial();
    _loadBusinessDetails();
  }

  @override
  void didUpdateWidget(covariant BusinessDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.business.id != widget.business.id ||
        oldWidget.business.name != widget.business.name ||
        oldWidget.initialBranch?.id != widget.initialBranch?.id) {
      _business = widget.business;
      final initialBranchId = widget.initialBranch?.id.trim();
      _selectedBranchId =
          initialBranchId != null && initialBranchId.isNotEmpty
              ? initialBranchId
              : null;
      _applyCurrentScope(reload: true);
      _loadBusinessDetails();
    }
  }

  ProductListingController _createController() {
    final scope = _resolveScopeParams();
    return ProductListingController(
      initialQuery: ProductQueryParams(
        businessId: scope.businessId,
        businessBranchId: scope.businessBranchId,
        page: 1,
        perPage: 20,
      ),
      useLocalFallback: scope.useLocalFallback,
      localScopeFilter: _localFilter,
    );
  }

  ({int? businessId, int? businessBranchId, bool useLocalFallback})
  _resolveScopeParams() {
    final numericBizId = int.tryParse(_business.id.trim());
    final selectedId = _selectedBranchId?.trim();
    final numericBranchId =
        selectedId != null && selectedId.isNotEmpty
            ? int.tryParse(selectedId)
            : null;

    if (numericBranchId != null) {
      return (
        businessId: null,
        businessBranchId: numericBranchId,
        useLocalFallback: false,
      );
    }

    if (numericBizId != null) {
      return (
        businessId: numericBizId,
        businessBranchId: null,
        useLocalFallback: false,
      );
    }

    return (
      businessId: null,
      businessBranchId: null,
      useLocalFallback: true,
    );
  }

  List<Product> _localFilter(List<Product> all) {
    final bName = _business.name.toLowerCase().trim();
    final selectedBranch = _selectedBranch;

    return all.where((p) {
      if (selectedBranch != null &&
          p.branchName != null &&
          p.branchName!.trim().isNotEmpty) {
        return p.branchName!.toLowerCase().trim() ==
            selectedBranch.name.toLowerCase().trim();
      }
      if (_business.id.isNotEmpty &&
          p.businessId != null &&
          p.businessId == _business.id) {
        return true;
      }
      final seller = p.sellerBusiness.toLowerCase().trim();
      return seller.isNotEmpty &&
          bName.isNotEmpty &&
          (seller == bName || seller.contains(bName) || bName.contains(seller));
    }).toList();
  }

  BusinessBranch? get _selectedBranch {
    final id = _selectedBranchId;
    if (id == null || id.isEmpty) return null;
    for (final br in _effectiveBranches) {
      if (br.id == id) return br;
    }
    return null;
  }

  Future<void> _loadBusinessDetails() async {
    final updated = await AppDataManager.instance.fetchBusinessDetail(_business);
    if (!mounted) return;
    final idChanged = updated.id != _business.id;
    setState(() => _business = updated);
    if (idChanged) {
      _applyCurrentScope(reload: true);
    }
  }

  void _selectBranch(String? branchId) {
    if (_selectedBranchId == branchId) return;
    setState(() => _selectedBranchId = branchId);
    _applyCurrentScope(reload: true);
  }

  void _applyCurrentScope({required bool reload}) {
    if (!reload) return;
    final scope = _resolveScopeParams();
    _controller.setScope(
      businessId: scope.businessId,
      clearBusinessId: scope.businessId == null,
      businessBranchId: scope.businessBranchId,
      clearBusinessBranchId: scope.businessBranchId == null,
      useLocalFallback: scope.useLocalFallback,
      localScopeFilter: _localFilter,
    );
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

  List<BusinessBranch> get _effectiveBranches {
    if (_business.branches.isNotEmpty) {
      return _business.branches;
    }
    return [
      BusinessBranch(
        id: _business.id.isNotEmpty
            ? 'fallback_${_business.id}'
            : 'fallback_main',
        name: '${_business.name} - Main Branch',
        address: '${_business.address}, ${_business.city}',
        phone: _business.phone,
        whatsapp: _business.whatsapp.isNotEmpty ? _business.whatsapp : null,
        workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
        city: _business.city,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final scaffoldBg =
        isDark ? const Color(0xFF10151C) : const Color(0xFFF7F9FB);
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    final branches = _effectiveBranches;
    final selectableBranches = branches
        .where((b) => b.id.isNotEmpty && !b.id.startsWith('fallback_'))
        .toList();

    final effectivePhone = [
      _business.phone,
      ...branches.map((b) => b.phone),
    ].map((e) => e.trim()).firstWhere((e) => e.isNotEmpty, orElse: () => '');
    final effectiveWhatsapp = [
      _business.whatsapp,
      _business.phone,
      ...branches.map((b) => b.whatsapp ?? ''),
      ...branches.map((b) => b.phone),
    ].map((e) => e.trim()).firstWhere((e) => e.isNotEmpty, orElse: () => '');

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
          ),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _business.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
          padding: AppResponsive.padding(context, defaultHorizontal: 16.0)
              .copyWith(bottom: 120),
          children: [
            BusinessProfileHeaderCard(
              business: _business,
              brandColor: widget.brandColor,
              cardBg: cardBg,
              borderColor: borderColor,
            ),
            const SizedBox(height: 14),
            SectionHeader(
              title: l10n?.contactInformation ?? 'Contact & Information',
              isCategoryDivider: true,
              brandColor: widget.brandColor,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: BusinessContactButton(
                    icon: Icons.language_rounded,
                    label: l10n?.website ?? 'Website',
                    sublabel: _business.website,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    onTap: () => ExternalLauncherService.openWebsite(
                      context,
                      _business.website,
                      title: _business.name,
                      brandColor: widget.brandColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BusinessContactButton(
                    icon: Icons.phone_outlined,
                    label: l10n?.phone ?? 'Phone',
                    sublabel: effectivePhone,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    onTap: () => ExternalLauncherService.makePhoneCall(
                      context,
                      effectivePhone,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BusinessContactButton(
                    icon: Icons.chat_outlined,
                    label: l10n?.whatsapp ?? 'WhatsApp',
                    sublabel: effectiveWhatsapp,
                    brandColor: const Color(0xFF25D366),
                    isDark: isDark,
                    onTap: () => ExternalLauncherService.openWhatsApp(
                      context,
                      effectiveWhatsapp,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: l10n?.branchLocations ?? 'Branches & Locations',
              isCategoryDivider: true,
              brandColor: widget.brandColor,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            ),
            const SizedBox(height: 6),
            ...branches.map((branch) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: BusinessBranchCard(
                  branch: branch,
                  business: _business,
                  brandColor: widget.brandColor,
                  onTap: () {
                    Navigator.of(context).push(
                      RtlSlideRoute(
                        page: BusinessBranchPage(
                          business: _business,
                          branch: branch,
                          brandColor: widget.brandColor,
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 20),
            SectionHeader(
              title: l10n?.activeStockProducts ?? 'Active Stock Products',
              isCategoryDivider: true,
              brandColor: widget.brandColor,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            ),
            if (selectableBranches.isNotEmpty) ...[
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      key: const ValueKey('branch_selector_all'),
                      label: const Text(
                        'All Branches',
                        style: TextStyle(fontSize: 12),
                      ),
                      selected: _selectedBranchId == null,
                      selectedColor: widget.brandColor.withValues(alpha: 0.18),
                      checkmarkColor: widget.brandColor,
                      onSelected: (_) => _selectBranch(null),
                    ),
                    ...selectableBranches.map((branch) {
                      final isSelected = _selectedBranchId == branch.id;
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        child: ChoiceChip(
                          key: ValueKey('branch_selector_${branch.id}'),
                          label: Text(
                            branch.name,
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: isSelected,
                          selectedColor:
                              widget.brandColor.withValues(alpha: 0.18),
                          checkmarkColor: widget.brandColor,
                          onSelected: (_) => _selectBranch(branch.id),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            CatalogSearchAndFilterBar(
              controller: _controller,
              brandColor: widget.brandColor,
              searchHint: 'Search in ${_business.name}...',
              showCategoryFilter: true,
            ),
            const SizedBox(height: 12),
            CatalogListingBody(
              controller: _controller,
              brandColor: widget.brandColor,
              cartKey: _cartKey,
              showCategoryFilter: true,
              emptyTitle: l10n?.noProductsForBusiness ??
                  'No products currently available for this business',
              emptySubtitle:
                  'Try switching branches or adjusting your search and filters.',
            ),
          ],
        ),
      ),
    );
  }
}
