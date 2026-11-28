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
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// Full business view page displaying business profile, contact channels,
/// physical branches, and active stock products.
class BusinessDetailPage extends StatefulWidget {
  /// Business item to inspect.
  final BusinessItem business;

  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [BusinessDetailPage].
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
    if (!mounted) {
      return;
    }
    setState(() => _business = updated);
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

    final activeProducts = AppDataManager.instance.products.where((p) {
      final seller = p.sellerBusiness.toLowerCase().trim();
      final bName = _business.name.toLowerCase().trim();
      return seller == bName ||
          seller.contains(bName) ||
          bName.contains(seller);
    }).toList();

    final branches = _effectiveBranches;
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
      body: ListView(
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
                    color:
                        isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ),
            )
          else
            BusinessProductGrid(
              products: activeProducts,
              brandColor: widget.brandColor,
              cartKey: _cartKey,
            ),
        ],
      ),
    );
  }
}
