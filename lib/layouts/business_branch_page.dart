import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Full view page for a specific [BusinessBranch].
///
/// Displays:
/// - Parent Business affiliation and Branch Header
/// - Real-time "Open Now" / operating status
/// - Direct Contact Channels (Call, WhatsApp, Website overlay browser)
/// - Working hours & schedule breakdown
/// - Services & Amenities (Pickup, Warranty, Support, Payment)
/// - Branch Active Stock Products in a responsive grid with cart integration
class BusinessBranchPage extends StatefulWidget {
  final BusinessItem business;
  final BusinessBranch branch;
  final Color brandColor;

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
    final scaffoldBg = isDark ? const Color(0xFF10151C) : const Color(0xFFF7F9FB);

    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    // Filter products available for this business & branch
    final branchProducts = Product.sampleProducts.where((p) {
      final seller = p.sellerBusiness.toLowerCase().trim();
      final bName = widget.business.name.toLowerCase().trim();
      if (seller == bName || seller.contains(bName) || bName.contains(seller)) {
        return true;
      }
      final pCat = p.category.toLowerCase().trim();
      final bCat = widget.business.category.toLowerCase().trim();
      return bCat.contains(pCat) || pCat.contains(bCat);
    }).toList();

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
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
          // -------------------------------------------------------------
          // 1. Branch Header & Status Card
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
                      radius: 26,
                      backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                      child: Icon(
                        widget.business.icon,
                        color: widget.brandColor,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.branch.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Text(
                                widget.business.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ),
                              if (widget.business.isVerified) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.verified_rounded,
                                  color: widget.brandColor,
                                  size: 15,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Open status pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.branch.isOpenNow
                                ? (l10n?.openNow ?? 'Open Now')
                                : (l10n?.closed ?? 'Closed'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Street Address & Copy
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF222B38) : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: widget.brandColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.branch.address,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n?.copyAddress ?? 'Copy Address',
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => _copyAddress(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // -------------------------------------------------------------
          // 2. Direct Contact Channels (Call, WhatsApp, Website)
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
              // Direct Call Phone
              Expanded(
                child: _BranchContactButton(
                  icon: Icons.phone_outlined,
                  label: l10n?.callPhone ?? 'Call Phone',
                  sublabel: widget.branch.phone,
                  brandColor: widget.brandColor,
                  isDark: isDark,
                  onTap: () => ExternalLauncherService.makePhoneCall(
                    context,
                    widget.branch.phone,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Direct WhatsApp
              Expanded(
                child: _BranchContactButton(
                  icon: Icons.chat_outlined,
                  label: l10n?.chatWhatsApp ?? 'WhatsApp Chat',
                  sublabel: widget.branch.whatsapp ?? widget.business.whatsapp,
                  brandColor: const Color(0xFF25D366),
                  isDark: isDark,
                  onTap: () => ExternalLauncherService.openWhatsApp(
                    context,
                    widget.branch.whatsapp ?? widget.business.whatsapp,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // In-app Overlay Browser for Website
              Expanded(
                child: _BranchContactButton(
                  icon: Icons.language_rounded,
                  label: l10n?.website ?? 'Website',
                  sublabel: widget.business.website,
                  brandColor: widget.brandColor,
                  isDark: isDark,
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

          // -------------------------------------------------------------
          // 3. Operating Hours & Schedule
          // -------------------------------------------------------------
          AppCard(
            color: cardBg,
            borderColor: borderColor,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule_outlined, size: 18, color: widget.brandColor),
                    const SizedBox(width: 8),
                    Text(
                      l10n?.workingHours ?? 'Working Hours',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  widget.branch.workingHours,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Friday: Closed / Available for emergency service',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // -------------------------------------------------------------
          // 4. Services & Amenities
          // -------------------------------------------------------------
          AppCard(
            color: cardBg,
            borderColor: borderColor,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified_outlined, size: 18, color: widget.brandColor),
                    const SizedBox(width: 8),
                    Text(
                      l10n?.servicesAndAmenities ?? 'Services & Amenities',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.branch.services.map((service) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: widget.brandColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: widget.brandColor.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 14,
                            color: widget.brandColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            service,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // -------------------------------------------------------------
          // 5. Branch In-Stock Products
          // -------------------------------------------------------------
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
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape = AppResponsive.isLandscape(context);
                final isTablet = AppResponsive.isTablet(context);

                // 2 cards for phone portrait, 3 for landscape, 3 for tablet portrait, 4 for tablet landscape
                final int crossAxisCount = switch ((isTablet, isLandscape)) {
                  (true, true) => 4,
                  (true, false) => 3,
                  (false, true) => 3,
                  (false, false) => 2,
                };

                const spacing = 10.0;
                final totalSpacing = spacing * (crossAxisCount - 1);
                final itemWidth = (constraints.maxWidth - totalSpacing) / crossAxisCount;
                final itemHeight = itemWidth + 165.0;
                final childAspectRatio = itemWidth / itemHeight;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemCount: branchProducts.length,
                  itemBuilder: (context, index) {
                    final product = branchProducts[index];
                    final isInCart = AppController.instance.isInCart(product.id);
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
                        if (!isInCart) {
                          AppController.instance.addProductToCart(product);
                          flyProductToCart(
                            context: btnCtx,
                            product: product,
                            brandColor: widget.brandColor,
                            targetKey: _cartKey,
                          );
                        } else {
                          AppController.instance.removeProductFromCart(product.id);
                        }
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

class _BranchContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;

  const _BranchContactButton({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: brandColor.withValues(alpha: 0.14),
                child: Icon(icon, color: brandColor, size: 18),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sublabel,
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
