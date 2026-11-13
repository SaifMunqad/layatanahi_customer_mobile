import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Full business view page displaying:
/// - Business Profile & Description
/// - Online & Contact Channels (Website, Phone, WhatsApp)
/// - List of Branches with physical addresses & hours
/// - Active Stock Products available from this seller
class BusinessDetailPage extends StatefulWidget {
  final BusinessItem business;
  final Color brandColor;

  const BusinessDetailPage({
    super.key,
    required this.business,
    this.brandColor = Colors.cyan,
  });

  @override
  State<BusinessDetailPage> createState() => _BusinessDetailPageState();
}

class _BusinessDetailPageState extends State<BusinessDetailPage> {
  final GlobalKey _cartKey = GlobalKey();
  late BusinessItem _business;

  @override
  void initState() {
    super.initState();
    _business = widget.business;
    _loadBusinessDetails();
  }

  @override
  void didUpdateWidget(covariant BusinessDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.business.id != widget.business.id ||
        oldWidget.business.name != widget.business.name) {
      _business = widget.business;
      _loadBusinessDetails();
    }
  }

  Future<void> _loadBusinessDetails() async {
    final updated = await AppDataManager.instance.fetchBusinessDetail(_business);
    if (!mounted) return;
    setState(() {
      _business = updated;
    });
  }

  List<BusinessBranch> get _effectiveBranches {
    if (_business.branches.isNotEmpty) {
      return _business.branches;
    }
    return [
      BusinessBranch(
        id: _business.id.isNotEmpty ? 'fallback_${_business.id}' : 'fallback_main',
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
    final scaffoldBg = isDark ? const Color(0xFF10151C) : const Color(0xFFF7F9FB);

    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    // Filter products sold by this business (strictly live server products)
    final activeProducts = AppDataManager.instance.products.where((p) {
      final seller = p.sellerBusiness.toLowerCase().trim();
      final bName = _business.name.toLowerCase().trim();
      return seller == bName || seller.contains(bName) || bName.contains(seller);
    }).toList();

    final branches = _effectiveBranches;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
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
      body: ListView(
        padding: AppResponsive.padding(context, defaultHorizontal: 16.0)
            .copyWith(bottom: 120),
        children: [
          // -------------------------------------------------------------
          // 1. Business Profile Header Card
          // -------------------------------------------------------------
          AppCard(
            color: cardBg,
            borderColor: borderColor,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                      child: Icon(
                        _business.icon,
                        color: widget.brandColor,
                        size: 34,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _business.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (_business.isVerified) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: widget.brandColor,
                                  size: 18,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: widget.brandColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _business.category,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: widget.brandColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${_business.address}, ${_business.city}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _business.description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // -------------------------------------------------------------
          // 2. Contact & Online Presence Channels
          // -------------------------------------------------------------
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
                child: _ContactActionCard(
                  icon: Icons.language_rounded,
                  label: l10n?.website ?? 'Website',
                  value: _business.website,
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
                child: _ContactActionCard(
                  icon: Icons.phone_outlined,
                  label: l10n?.phone ?? 'Phone',
                  value: _business.phone,
                  brandColor: widget.brandColor,
                  isDark: isDark,
                  onTap: () => ExternalLauncherService.makePhoneCall(
                    context,
                    _business.phone,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ContactActionCard(
                  icon: Icons.chat_outlined,
                  label: l10n?.whatsapp ?? 'WhatsApp',
                  value: _business.whatsapp,
                  brandColor: const Color(0xFF25D366),
                  isDark: isDark,
                  onTap: () => ExternalLauncherService.openWhatsApp(
                    context,
                    _business.whatsapp,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // -------------------------------------------------------------
          // 3. List of Branches with Physical Addresses
          // -------------------------------------------------------------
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

          // -------------------------------------------------------------
          // 4. Active Stock Products
          // -------------------------------------------------------------
          SectionHeader(
            title: l10n?.activeStockProducts ?? 'Active Stock Products',
            isCategoryDivider: true,
            brandColor: widget.brandColor,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          ),
          const SizedBox(height: 8),

          if (activeProducts.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Text(
                  l10n?.noProductsForBusiness ??
                      'No products currently available for this business',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape = AppResponsive.isLandscape(context);
                final isTablet = AppResponsive.isTablet(context);

                final int crossAxisCount = switch ((isTablet, isLandscape)) {
                  (true, true)   => 4,
                  (true, false)  => 3,
                  (false, true)  => 3,
                  (false, false) => 2,
                };

                const spacing = 8.0;
                final totalSpacing = spacing * (crossAxisCount - 1);
                final itemWidth =
                    (constraints.maxWidth - totalSpacing) / crossAxisCount;
                final itemHeight = itemWidth + 196.0;
                final childAspectRatio = itemWidth / itemHeight;

                return ListenableBuilder(
                  listenable: AppController.instance,
                  builder: (context, _) {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemCount: activeProducts.length,
                      itemBuilder: (context, index) {
                        final product = activeProducts[index];
                        final isInCart =
                            AppController.instance.isInCart(product.id);

                        return ProductCard(
                          product: product,
                          brandColor: widget.brandColor,
                          isInCart: isInCart,
                          onViewProduct: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProductDetailPage(
                                  product: product,
                                  brandColor: widget.brandColor,
                                ),
                              ),
                            );
                          },
                          onAddToCart: (btnCtx) {
                            final inCart =
                                AppController.instance.isInCart(product.id);
                            if (!inCart) {
                              AppController.instance.addProductToCart(product);
                              flyProductToCart(
                                context: btnCtx,
                                product: product,
                                brandColor: widget.brandColor,
                                targetKey: _cartKey,
                              );
                            } else {
                              AppController.instance
                                  .removeProductFromCart(product.id);
                            }
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ContactActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;

  const _ContactActionCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: brandColor.withValues(alpha: 0.12),
                child: Icon(icon, color: brandColor, size: 16),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
