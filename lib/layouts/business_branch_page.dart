import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/business/business_branch_sections.dart';
import 'package:layatanahi_mobile/layouts/business/business_shared_widgets.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/product_listing_controller.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/catalog_listing_widgets.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Full view page for a specific [BusinessBranch], loading branch products
/// via `GET /api/v1/customer/products?business_branch_id={branchId}`.
class BusinessBranchPage extends StatefulWidget {
  /// Parent business profile.
  final BusinessItem business;

  /// Selected branch details.
  final BusinessBranch branch;

  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [BusinessBranchPage].
  const BusinessBranchPage({
    super.key,
    required this.business,
    required this.branch,
    this.brandColor = Colors.cyan,
  });

  @override
  State<BusinessBranchPage> createState() => _BusinessBranchPageState();
}

class _BusinessBranchPageState extends State<BusinessBranchPage> {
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
  void didUpdateWidget(covariant BusinessBranchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.branch.id != widget.branch.id ||
        oldWidget.business.id != widget.business.id) {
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
    final numericBranchId = int.tryParse(widget.branch.id.trim());
    if (numericBranchId != null) {
      return (
        businessId: null,
        businessBranchId: numericBranchId,
        useLocalFallback: false,
      );
    }
    final numericBizId = int.tryParse(widget.business.id.trim());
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
    final branchName = widget.branch.name.toLowerCase().trim();
    final bName = widget.business.name.toLowerCase().trim();
    return all.where((p) {
      if (p.branchName != null && p.branchName!.trim().isNotEmpty) {
        return p.branchName!.toLowerCase().trim() == branchName;
      }
      if (widget.business.id.isNotEmpty &&
          p.businessId != null &&
          p.businessId == widget.business.id) {
        return true;
      }
      final seller = p.sellerBusiness.toLowerCase().trim();
      return seller.isNotEmpty &&
          bName.isNotEmpty &&
          (seller == bName || seller.contains(bName) || bName.contains(seller));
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

  void _copyAddress(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Clipboard.setData(ClipboardData(text: widget.branch.address));
    AppToast.info(l10n?.addressCopied ?? 'Address copied to clipboard');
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

    final effectivePhone = [
      widget.branch.phone,
      widget.business.phone,
    ].map((e) => e.trim()).firstWhere((e) => e.isNotEmpty, orElse: () => '');

    final effectiveWhatsapp = [
      widget.branch.whatsapp ?? '',
      widget.business.whatsapp,
      widget.branch.phone,
      widget.business.phone,
    ].map((e) => e.trim()).firstWhere((e) => e.isNotEmpty, orElse: () => '');

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.branch.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.business.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
          padding: AppResponsive.padding(context, defaultHorizontal: 14.0)
              .copyWith(bottom: 120),
          children: [
            BranchHeaderCard(
              business: widget.business,
              branch: widget.branch,
              brandColor: widget.brandColor,
              cardBg: cardBg,
              borderColor: borderColor,
              onCopyAddress: () => _copyAddress(context),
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
                    icon: Icons.phone_outlined,
                    label: l10n?.callPhone ?? 'Call Phone',
                    sublabel: effectivePhone,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    large: true,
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
                    label: l10n?.chatWhatsApp ?? 'WhatsApp Chat',
                    sublabel: effectiveWhatsapp,
                    brandColor: const Color(0xFF25D366),
                    isDark: isDark,
                    large: true,
                    onTap: () => ExternalLauncherService.openWhatsApp(
                      context,
                      effectiveWhatsapp,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BusinessContactButton(
                    icon: Icons.language_rounded,
                    label: l10n?.website ?? 'Website',
                    sublabel: widget.business.website,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    large: true,
                    onTap: () => ExternalLauncherService.openWebsite(
                      context,
                      widget.business.website,
                      title: widget.business.name,
                      brandColor: widget.brandColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            BranchWorkingHoursCard(
              branch: widget.branch,
              brandColor: widget.brandColor,
              cardBg: cardBg,
              borderColor: borderColor,
            ),
            const SizedBox(height: 14),
            BranchServicesCard(
              branch: widget.branch,
              brandColor: widget.brandColor,
              cardBg: cardBg,
              borderColor: borderColor,
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: l10n?.branchProducts ?? 'Branch Products',
              isCategoryDivider: true,
              brandColor: widget.brandColor,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            ),
            const SizedBox(height: 10),
            CatalogSearchAndFilterBar(
              controller: _controller,
              brandColor: widget.brandColor,
              searchHint: 'Search in ${widget.branch.name}...',
              showCategoryFilter: true,
            ),
            const SizedBox(height: 12),
            CatalogListingBody(
              controller: _controller,
              brandColor: widget.brandColor,
              cartKey: _cartKey,
              showCategoryFilter: true,
              spacing: 10.0,
              emptyTitle: l10n?.noProductsForBranch ??
                  'No products currently available at this branch',
              emptySubtitle:
                  'Check back soon or adjust your search and filters.',
            ),
          ],
        ),
      ),
    );
  }
}
