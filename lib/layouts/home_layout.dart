import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Compatibility helper computing responsive padding for home tab views.
///
/// Forwards to [AppResponsive.padding] to maintain backward compatibility.
EdgeInsets getHomeResponsivePadding(BuildContext context, {double vertical = 16.0}) {
  return AppResponsive.padding(context, vertical: vertical);
}

/// Independent Home Page Layout.
///
/// Features:
/// - Floating and snapping [SliverAppBar] with centered Layatanahi brand icon.
///   Scrolling down smoothly moves both the logo and tab buttons to hide them.
///   Scrolling in reverse immediately floats and snaps them directly back into view.
/// - Top TabBar with full-width underline indicator ([TabBarIndicatorSize.tab]).
/// - Animated Clip Mask Icon: Selected tab's icon animates in and out with a smooth
///   horizontal clip mask reveal alongside the tab name.
/// - Horizontal swipe gesture smoothly switches between the 4 tabs via [TabBarView].
/// - Integrated [FloatingCartButton] that hides when scrolling down and reveals when scrolling up.
class HomeLayout extends StatefulWidget {
  final Color brandColor;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSearchTap;

  const HomeLayout({
    super.key,
    this.brandColor = Colors.cyan,
    this.onProfileTap,
    this.onSearchTap,
  });

  @override
  State<HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends State<HomeLayout> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const _tabDefs = [
    (title: 'Products', icon: Icons.inventory_2_outlined),
    (title: 'Categories', icon: Icons.grid_view_outlined),
    (title: 'Businesses', icon: Icons.storefront_outlined),
    (title: 'Brands', icon: Icons.verified_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabDefs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getLocalizedTabTitle(String title, AppLocalizations? l10n) {
    switch (title) {
      case 'Products':
        return l10n?.tabProducts ?? title;
      case 'Categories':
        return l10n?.tabCategories ?? title;
      case 'Businesses':
        return l10n?.tabBusinesses ?? title;
      case 'Brands':
        return l10n?.tabBrands ?? title;
      default:
        return title;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape = AppResponsive.isLandscape(context);
    final unselectedColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ScrollToHideListener(
        onVisibilityChanged: (_) {},
        child: NestedScrollView(
          floatHeaderSlivers: true,
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return [
              SliverAppBar(
                floating: true,
                snap: true,
                pinned: false,
                centerTitle: true,
                automaticallyImplyLeading: false,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                elevation: innerBoxIsScrolled ? 1 : 0,
                // In landscape mode, app logo and profile are on navigation rail, search is hidden
                toolbarHeight: isLandscape ? 0 : kToolbarHeight,
                leading: isLandscape
                    ? null
                    : Padding(
                        padding: const EdgeInsetsDirectional.only(start: 12.0),
                        child: Center(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: widget.onProfileTap ??
                                () {
                                  Navigator.of(context).push(
                                    RtlSlideRoute(
                                      page: ProfileLayout(brandColor: widget.brandColor),
                                    ),
                                  );
                                },
                            child: ListenableBuilder(
                              listenable: AppController.instance,
                              builder: (context, _) {
                                final isGuest = AppController.instance.isGuest;
                                final user = AppController.instance.userProfile;
                                return UserAvatar(
                                  imageBytes: !isGuest ? user.avatarBytes : null,
                                  name: !isGuest ? user.fullName : null,
                                  radius: 17,
                                  brandColor: widget.brandColor,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                title: isLandscape
                    ? null
                    : CircleAvatar(
                        radius: 18,
                        backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                        child: Icon(Icons.all_inclusive_rounded, color: widget.brandColor, size: 22),
                      ),
                actions: isLandscape
                    ? null
                    : [
                        IconButton(
                          tooltip: l10n?.navDiscover ?? 'Search',
                          icon: Icon(
                            Icons.search_rounded,
                            color: isDark ? Colors.white : const Color(0xFF1B232D),
                            size: 24,
                          ),
                          onPressed: widget.onSearchTap,
                        ),
                        const SizedBox(width: 4),
                      ],
                // Top tabs for: Products, Categories, Businesses, Brands
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(50.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      border: Border(
                        bottom: BorderSide(
                          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
                          width: 1.0,
                        ),
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: AppResponsive.defaultMaxContentWidth),
                        child: AnimatedBuilder(
                          animation: _tabController.animation ?? _tabController,
                          builder: (context, _) {
                            final activeIndex = (_tabController.animation?.value.round() ?? _tabController.index)
                                .clamp(0, _tabDefs.length - 1);

                            return TabBar(
                              controller: _tabController,
                              labelColor: widget.brandColor,
                              unselectedLabelColor: unselectedColor,
                              indicatorColor: widget.brandColor,
                              indicatorWeight: 3.0,
                              // Full-width bar under the selected tab for better UX
                              indicatorSize: TabBarIndicatorSize.tab,
                              dividerColor: Colors.transparent,
                              labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                              labelStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              unselectedLabelStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              tabs: List.generate(_tabDefs.length, (index) {
                                final item = _tabDefs[index];
                                final isSelected = activeIndex == index;

                                return Tab(
                                  height: 44.0,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Animated Clip Mask Icon Reveal
                                      ClipRect(
                                        child: AnimatedAlign(
                                          duration: const Duration(milliseconds: 250),
                                          curve: Curves.easeInOutCubic,
                                          alignment: Alignment.centerLeft,
                                          widthFactor: isSelected ? 1.0 : 0.0,
                                          child: AnimatedOpacity(
                                            duration: const Duration(milliseconds: 200),
                                            opacity: isSelected ? 1.0 : 0.0,
                                            curve: Curves.easeIn,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(item.icon, size: 14, color: widget.brandColor),
                                                const SizedBox(width: 4),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          _getLocalizedTabTitle(item.title, l10n),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ];
          },
          // Horizontal swipe switches between the 4 tabs smoothly
          body: TabBarView(
            controller: _tabController,
            physics: const ClampingScrollPhysics(),
            children: [
              _ProductsTabView(
                key: const PageStorageKey('home_products_tab'),
                brandColor: widget.brandColor,
              ),
              _CategoriesTabView(
                key: const PageStorageKey('home_categories_tab'),
                brandColor: widget.brandColor,
              ),
              _BusinessesTabView(
                key: const PageStorageKey('home_businesses_tab'),
                brandColor: widget.brandColor,
              ),
              _BrandsTabView(
                key: const PageStorageKey('home_brands_tab'),
                brandColor: widget.brandColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Products Tab View
// ---------------------------------------------------------------------------
class _ProductsTabView extends StatelessWidget {
  final Color brandColor;

  const _ProductsTabView({super.key, required this.brandColor});

  static const _sampleProducts = [
    Product(
      id: 'p1',
      name: 'Sony WH-1000XM5 Wireless Headphones',
      model: 'WH-1000XM5 / Black',
      sellerBusiness: 'Sony Official Store',
      brand: 'Sony',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100&q=80',
      price: '24,500 AFN',
      oldPrice: '28,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500&q=80',
      fallbackIcon: Icons.headphones_rounded,
    ),
    Product(
      id: 'p2',
      name: 'Nike Air Zoom Pegasus 40 Running Shoes',
      model: 'DV3853-100 / Size 42',
      sellerBusiness: 'Nike Global Athletics',
      brand: 'Nike',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100&q=80',
      price: '9,200 AFN',
      oldPrice: '10,500 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500&q=80',
      fallbackIcon: Icons.directions_run_rounded,
    ),
    Product(
      id: 'p3',
      name: 'Keychron Q1 Pro Wireless Mechanical Keyboard',
      model: 'Q1P-M1 / Carbon Black',
      sellerBusiness: 'Keychron Flagship',
      brand: 'Keychron',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=100&q=80',
      price: '14,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=500&q=80',
      fallbackIcon: Icons.keyboard_rounded,
    ),
    Product(
      id: 'p4',
      name: 'Apple Watch Series 9 GPS + Cellular 45mm',
      model: 'MR993LL/A / Midnight',
      sellerBusiness: 'iStore Authorized Reseller',
      brand: 'Apple',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100&q=80',
      price: '28,500 AFN',
      oldPrice: '31,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&q=80',
      fallbackIcon: Icons.watch_rounded,
    ),
    Product(
      id: 'p5',
      name: 'Logitech MX Master 3S Ergonomic Mouse',
      model: '910-006557 / Graphite',
      sellerBusiness: 'TechDepot Electronics',
      brand: 'Logitech',
      price: '7,100 AFN',
      fallbackIcon: Icons.mouse_rounded,
    ),
    Product(
      id: 'p6',
      name: 'Fujifilm X-T5 Mirrorless Digital Camera',
      model: '16782345 / Silver Edition',
      sellerBusiness: 'CamCenter Pro Imaging',
      brand: 'Fujifilm',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=100&q=80',
      price: '120,000 AFN',
      oldPrice: '128,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=500&q=80',
      fallbackIcon: Icons.photo_camera_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: AppResponsive.padding(context, defaultHorizontal: 10.0),
      children: [
        // Welcome banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [brandColor, brandColor.withValues(alpha: 0.75)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: brandColor.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.featuredProducts ?? 'Featured Products',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n?.discoverTabsSubtitle ??
                    'Swipe left or right across tabs to discover Categories, Businesses, and Brands.',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        SectionHeader(
          title: l10n?.trendingItems ?? 'Trending Items',
          actionText: l10n?.viewAll ?? 'View All',
          onAction: () {},
          brandColor: brandColor,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 8),

        LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = AppResponsive.isLandscape(context);
            final isTablet = AppResponsive.isTablet(context);

            // Responsive column configuration:
            // - Mobile Portrait: 2 columns
            // - Mobile Landscape: 3 columns
            // - Tablet Portrait: 2 columns
            // - Tablet Landscape: 3 columns
            final int crossAxisCount = switch ((isTablet, isLandscape)) {
              (true, true)   => 3,
              (true, false)  => 2,
              (false, true)  => 3,
              (false, false) => 2,
            };

            const spacing = 8.0;
            final totalSpacing = spacing * (crossAxisCount - 1);
            final itemWidth = (constraints.maxWidth - totalSpacing) / crossAxisCount;
            final itemHeight = itemWidth + 160.0;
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
                  itemCount: _sampleProducts.length,
                  itemBuilder: (context, index) {
                    final product = _sampleProducts[index];
                    final isInCart = AppController.instance.isInCart(product.id);
                    return ProductCard(
                      product: product,
                      brandColor: brandColor,
                      isInCart: isInCart,
                      onViewProduct: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProductDetailPage(
                              product: product,
                              brandColor: brandColor,
                            ),
                          ),
                        );
                      },
                      onAddToCart: (btnCtx) {
                        final inCart = AppController.instance.isInCart(product.id);
                        if (!inCart) {
                          // Force show the cart button and bottom nav immediately,
                          // and add product to cart so FAB is active on screen for the animation.
                          AppController.instance.forceShowCart();
                          AppController.instance.addProductToCart(product);
                          flyProductToCart(
                            context: btnCtx,
                            product: product,
                            brandColor: brandColor,
                          );
                        } else {
                          AppController.instance.removeProductFromCart(product.id);
                        }
                      },
                    );
                  },
                );
              },
            );
          },
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Categories Tab View
// ---------------------------------------------------------------------------
class _CategoriesTabView extends StatelessWidget {
  final Color brandColor;

  const _CategoriesTabView({super.key, required this.brandColor});

  @override
  Widget build(BuildContext context) {
    final categories = CategoryItem.sampleCategories;
    final isLandscape = AppResponsive.isLandscape(context);
    final isTablet = AppResponsive.isTablet(context);

    // Responsive column configuration:
    // - Mobile Portrait: 2 columns
    // - Mobile Landscape: 3 columns
    // - Tablet Portrait: 3 columns
    // - Tablet Landscape: 4 columns
    final int crossAxisCount = switch ((isTablet, isLandscape)) {
      (true, true)   => 4,
      (true, false)  => 3,
      (false, true)  => 3,
      (false, false) => 2,
    };

    return GridView.builder(
      padding: AppResponsive.padding(context, defaultHorizontal: 12.0)
          .copyWith(bottom: 120),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 3 / 4, // 4:3 portrait shape
      ),
      itemBuilder: (context, index) {
        final cat = categories[index];
        return CategoryCard(
          category: cat,
          brandColor: brandColor,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CategoryProductsPage(
                  category: cat,
                  brandColor: brandColor,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Businesses Tab View
// ---------------------------------------------------------------------------
class _BusinessesTabView extends StatelessWidget {
  final Color brandColor;

  const _BusinessesTabView({super.key, required this.brandColor});

  static const _businesses = [
    (
      name: 'Kabul Tech Hub',
      category: 'Electronics & Computing',
      rating: '4.9 ★ (1.2k)',
      location: 'Kabul, Shar-e-Naw',
      icon: Icons.computer_rounded,
    ),
    (
      name: 'Pamir Silk & Textiles',
      category: 'Traditional & Modern Apparel',
      rating: '4.8 ★ (850)',
      location: 'Herat, City Center',
      icon: Icons.texture_rounded,
    ),
    (
      name: 'Hindukush Organic Goods',
      category: 'Fresh Groceries & Dry Fruits',
      rating: '5.0 ★ (2.4k)',
      location: 'Mazar-i-Sharif',
      icon: Icons.eco_rounded,
    ),
    (
      name: 'Ariana Home Furnishings',
      category: 'Handcrafted Carpets & Decor',
      rating: '4.7 ★ (620)',
      location: 'Kabul, Wazir Akbar Khan',
      icon: Icons.home_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView.separated(
      padding: AppResponsive.padding(context).copyWith(bottom: 100),
      itemCount: _businesses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final b = _businesses[index];
        return AppEntityTile(
          onTap: () {},
          brandColor: brandColor,
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: brandColor.withValues(alpha: 0.15),
            child: Icon(b.icon, color: brandColor, size: 26),
          ),
          title: b.name,
          isVerified: true,
          subtitle: b.category,
          meta: '${b.rating}  •  ${b.location}',
          trailing: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: brandColor.withValues(alpha: 0.15),
              foregroundColor: brandColor,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onPressed: () {},
            child: Text(
              l10n?.visit ?? 'Visit',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Brands Tab View
// ---------------------------------------------------------------------------
class _BrandsTabView extends StatelessWidget {
  final Color brandColor;

  const _BrandsTabView({super.key, required this.brandColor});

  static const _brands = [
    (name: 'Apple', tag: 'Consumer Electronics', followers: '12.4M followers', icon: Icons.apple_rounded),
    (name: 'Samsung', tag: 'Smart Devices & Screens', followers: '9.8M followers', icon: Icons.smartphone_rounded),
    (name: 'Nike', tag: 'Athletic Wear & Footwear', followers: '15.1M followers', icon: Icons.sports_soccer_rounded),
    (name: 'Sony', tag: 'Audio & Entertainment', followers: '8.2M followers', icon: Icons.videogame_asset_rounded),
    (name: 'Adidas', tag: 'Sportswear & Originals', followers: '7.9M followers', icon: Icons.sports_tennis_rounded),
    (name: 'Dell Technologies', tag: 'Computing & Hardware', followers: '4.5M followers', icon: Icons.laptop_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView.separated(
      padding: AppResponsive.padding(context).copyWith(bottom: 100),
      itemCount: _brands.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final brand = _brands[index];
        return AppEntityTile(
          onTap: () {},
          brandColor: brandColor,
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: brandColor.withValues(alpha: 0.15),
            child: Icon(brand.icon, color: brandColor, size: 26),
          ),
          title: brand.name,
          isVerified: true,
          subtitle: brand.tag,
          meta: brand.followers,
          trailing: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: brandColor,
              side: BorderSide(color: brandColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            onPressed: () {},
            child: Text(
              l10n?.follow ?? 'Follow',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }
}
