import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/business/business_branch_sections.dart';
import 'package:layatanahi_mobile/layouts/business/business_shared_widgets.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// Full view page for a specific [BusinessBranch].
///
/// Displays parent affiliation, real-time open status, direct contact
/// channels, working hours, amenities, and branch stock products.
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

    final branchProducts = AppDataManager.instance.products.where((p) {
      final seller = p.sellerBusiness.toLowerCase().trim();
      final bName = widget.business.name.toLowerCase().trim();
      return seller == bName ||
          seller.contains(bName) ||
          bName.contains(seller);
    }).toList();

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
      body: ListView(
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
          if (branchProducts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0),
              child: Center(
                child: Text(
                  l10n?.noProductsForBranch ??
                      'No products currently available at this branch',
                  style: TextStyle(
                    color:
                        isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                  ),
                ),
              ),
            )
          else
            BusinessProductGrid(
              products: branchProducts,
              brandColor: widget.brandColor,
              cartKey: _cartKey,
              spacing: 10.0,
            ),
        ],
      ),
    );
  }
}
