import 'dart:async';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/brand_products_page.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/layatanahi_logo.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Compatibility helper computing responsive padding for home tab views.
///
/// Forwards to [AppResponsive.padding] to maintain backward compatibility.
EdgeInsets getHomeResponsivePadding(BuildContext context, {double vertical = 16.0}) {
  return AppResponsive.padding(context, vertical: vertical);
}

/// Independent Home Page Layout.
///
/// Features:
/// - Pinned [SliverAppBar] with centered Layatanahi brand icon.
/// - Top TabBar with full-width underline indicator ([TabBarIndicatorSize.tab]).
/// - Animated Clip Mask Icon: Selected tab's icon animates in and out with a smooth
///   horizontal clip mask reveal alongside the tab name.
/// - Horizontal swipe gesture smoothly switches between the 4 tabs via [TabBarView].
/// - Each tab view has its own independent [ScrollController] and [Scrollbar],
///   ensuring that scrolling in one tab does not move or affect another tab's scroll position.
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
          floatHeaderSlivers: false,
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return [
              SliverAppBar(
                floating: false,
                snap: false,
                pinned: true,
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
                                    StartSlideRoute(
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
                    : LayatanahiLogo(
                        size: 34,
                        color: isDark ? Colors.white : widget.brandColor,
                      ),
                actions: isLandscape
                    ? null
                    : [
                        ListenableBuilder(
                          listenable: AppDataManager.instance,
                          builder: (context, _) {
                            final dm = AppDataManager.instance;
                            if (dm.isLoading) {
                              return Padding(
                                padding: const EdgeInsetsDirectional.only(end: 4.0),
                                child: Center(
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      valueColor: AlwaysStoppedAnimation<Color>(widget.brandColor),
                                    ),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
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
          body: Column(
            children: [
              // Discreet auto-hiding connection failed banner (hides after 5 seconds)
              ConnectionFailedBanner(brandColor: widget.brandColor),
              Expanded(
                child: TabBarView(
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
class _ProductsTabView extends StatefulWidget {
  final Color brandColor;

  const _ProductsTabView({super.key, required this.brandColor});

  @override
  State<_ProductsTabView> createState() => _ProductsTabViewState();
}

class _ProductsTabViewState extends State<_ProductsTabView> with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
      listenable: Listenable.merge([AppController.instance, AppDataManager.instance]),
      builder: (context, _) {
        final dataManager = AppDataManager.instance;
        final products = dataManager.products;
        final isLoading = dataManager.isLoading && products.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        // Responsive column configuration:
        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true)   => 3,
          (true, false)  => 2,
          (false, true)  => 3,
          (false, false) => 2,
        };

        const spacing = 8.0;

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: AppResponsive.padding(context, defaultHorizontal: 10.0),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: 0.65,
              ),
              itemCount: 6,
              itemBuilder: (context, index) => const ProductCardSkeleton(),
            ),
          );
        }

        if (products.isEmpty) {
          return NetworkErrorView(
            title: 'No Products Available',
            message: dataManager.syncError != null
                ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                : 'No products were returned from the server.',
            onRetry: () => dataManager.syncFromBackend(),
            onRefresh: dataManager.syncFromBackend,
            brandColor: widget.brandColor,
          );
        }

        return RefreshIndicator(
          onRefresh: dataManager.syncFromBackend,
          color: widget.brandColor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final totalSpacing = spacing * (crossAxisCount - 1);
              final itemWidth = (constraints.maxWidth - totalSpacing) / crossAxisCount;
              final itemHeight = itemWidth + 196.0;
              final childAspectRatio = itemWidth / itemHeight;

              return Scrollbar(
                controller: _scrollController,
                child: GridView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: AppResponsive.padding(context, defaultHorizontal: 10.0)
                      .copyWith(bottom: 120),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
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
                        final inCart = AppController.instance.isInCart(product.id);
                        if (!inCart) {
                          AppController.instance.forceShowCart();
                          AppController.instance.addProductToCart(product);
                          flyProductToCart(
                            context: btnCtx,
                            product: product,
                            brandColor: widget.brandColor,
                          );
                        } else {
                          AppController.instance.removeProductFromCart(product.id);
                        }
                      },
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Categories Tab View
// ---------------------------------------------------------------------------
class _CategoriesTabView extends StatefulWidget {
  final Color brandColor;

  const _CategoriesTabView({super.key, required this.brandColor});

  @override
  State<_CategoriesTabView> createState() => _CategoriesTabViewState();
}

class _CategoriesTabViewState extends State<_CategoriesTabView> with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
      listenable: AppDataManager.instance,
      builder: (context, _) {
        final dataManager = AppDataManager.instance;
        final categories = dataManager.categories;
        final isLoading = dataManager.isLoading && categories.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true)   => 4,
          (true, false)  => 3,
          (false, true)  => 3,
          (false, false) => 2,
        };

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: AppResponsive.padding(context, defaultHorizontal: 12.0),
              itemCount: 6,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 3 / 4,
              ),
              itemBuilder: (context, index) => const CategoryCardSkeleton(),
            ),
          );
        }

        if (categories.isEmpty) {
          return NetworkErrorView(
            title: 'No Categories Available',
            message: dataManager.syncError != null
                ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                : 'No categories were returned from the server.',
            onRetry: () => dataManager.syncFromBackend(),
            onRefresh: dataManager.syncFromBackend,
            brandColor: widget.brandColor,
          );
        }

        return RefreshIndicator(
          onRefresh: dataManager.syncFromBackend,
          color: widget.brandColor,
          child: Scrollbar(
            controller: _scrollController,
            child: GridView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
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
                  brandColor: widget.brandColor,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CategoryProductsPage(
                          category: cat,
                          brandColor: widget.brandColor,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Businesses Tab View
// ---------------------------------------------------------------------------
class _BusinessesTabView extends StatefulWidget {
  final Color brandColor;

  const _BusinessesTabView({super.key, required this.brandColor});

  @override
  State<_BusinessesTabView> createState() => _BusinessesTabViewState();
}

class _BusinessesTabViewState extends State<_BusinessesTabView> with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
      listenable: AppDataManager.instance,
      builder: (context, _) {
        final dataManager = AppDataManager.instance;
        final businesses = dataManager.businesses;
        final isLoading = dataManager.isLoading && businesses.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true) => 4, // tablet landscape
          (true, false) => 3, // tablet portrait
          (false, true) => 3, // phone landscape
          (false, false) => 2, // phone portrait
        };

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: AppResponsive.padding(context),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: 6,
              itemBuilder: (context, index) => const BusinessCardSkeleton(),
            ),
          );
        }

        if (businesses.isEmpty) {
          return NetworkErrorView(
            title: 'No Businesses Available',
            message: dataManager.syncError != null
                ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                : 'No businesses were returned from the server.',
            onRetry: () => dataManager.syncFromBackend(),
            onRefresh: dataManager.syncFromBackend,
            brandColor: widget.brandColor,
          );
        }

        return RefreshIndicator(
          onRefresh: dataManager.syncFromBackend,
          color: widget.brandColor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final padding = AppResponsive.padding(context);
              final totalSpacing = (crossAxisCount - 1) * 12.0;
              final itemWidth = (constraints.maxWidth - padding.horizontal - totalSpacing) / crossAxisCount;
              final childAspectRatio = (itemWidth / 222.0).clamp(0.60, 1.15);

              return Scrollbar(
                controller: _scrollController,
                child: GridView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: padding.copyWith(bottom: 120),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemCount: businesses.length,
                  itemBuilder: (context, index) {
                    final business = businesses[index];
                    return BusinessCard(
                      business: business,
                      brandColor: widget.brandColor,
                      onView: () {
                        Navigator.of(context).push(
                          RtlSlideRoute(
                            page: BusinessDetailPage(
                              business: business,
                              brandColor: widget.brandColor,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Brands Tab View
// ---------------------------------------------------------------------------
class _BrandsTabView extends StatefulWidget {
  final Color brandColor;

  const _BrandsTabView({super.key, required this.brandColor});

  @override
  State<_BrandsTabView> createState() => _BrandsTabViewState();
}

class _BrandsTabViewState extends State<_BrandsTabView> with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
      listenable: AppDataManager.instance,
      builder: (context, _) {
        final dataManager = AppDataManager.instance;
        final brands = dataManager.brands;
        final isLoading = dataManager.isLoading && brands.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true) => 4, // tablet landscape
          (true, false) => 3, // tablet portrait
          (false, true) => 3, // phone landscape
          (false, false) => 2, // phone portrait
        };

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: AppResponsive.padding(context),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: 6,
              itemBuilder: (context, index) => const BusinessCardSkeleton(),
            ),
          );
        }

        if (brands.isEmpty) {
          return NetworkErrorView(
            title: 'No Brands Available',
            message: dataManager.syncError != null
                ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                : 'No brands were returned from the server.',
            onRetry: () => dataManager.syncFromBackend(),
            onRefresh: dataManager.syncFromBackend,
            brandColor: widget.brandColor,
          );
        }

        return RefreshIndicator(
          onRefresh: dataManager.syncFromBackend,
          color: widget.brandColor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final padding = AppResponsive.padding(context);
              final totalSpacing = (crossAxisCount - 1) * 12.0;
              final itemWidth = (constraints.maxWidth - padding.horizontal - totalSpacing) / crossAxisCount;
              final childAspectRatio = (itemWidth / 185.0).clamp(0.65, 1.25);

              return Scrollbar(
                controller: _scrollController,
                child: GridView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: padding.copyWith(bottom: 120),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemCount: brands.length,
                  itemBuilder: (context, index) {
                    final brand = brands[index];
                    return BrandCard(
                      brand: brand,
                      brandColor: widget.brandColor,
                      onTap: () {
                        Navigator.of(context).push(
                          RtlSlideRoute(
                            page: BrandProductsPage(
                              brand: brand,
                              brandColor: widget.brandColor,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Auto-hiding connection banner displayed at top of [HomeLayout].
///
/// Features:
/// - Displays 'Connection failed' when the device cannot reach the backend server.
/// - Automatically hides after 5 seconds.
/// - Users can swipe/pull down ('drag and drop from top') on any feed to reload and retry.
class ConnectionFailedBanner extends StatefulWidget {
  final Color brandColor;

  const ConnectionFailedBanner({super.key, required this.brandColor});

  @override
  State<ConnectionFailedBanner> createState() => _ConnectionFailedBannerState();
}

class _ConnectionFailedBannerState extends State<ConnectionFailedBanner> {
  Timer? _hideTimer;
  bool _isVisible = false;
  String? _lastReportedError;

  @override
  void initState() {
    super.initState();
    AppDataManager.instance.addListener(_checkState);
    _checkState();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    AppDataManager.instance.removeListener(_checkState);
    super.dispose();
  }

  void _checkState() {
    final dm = AppDataManager.instance;
    if (!dm.isLoading && dm.syncError != null) {
      if (dm.syncError != _lastReportedError) {
        _lastReportedError = dm.syncError;
        _show();
      }
    } else if (dm.syncError == null) {
      _lastReportedError = null;
      if (_isVisible && mounted) {
        setState(() {
          _isVisible = false;
        });
      }
    }
  }

  void _show() {
    _hideTimer?.cancel();
    if (mounted) {
      setState(() {
        _isVisible = true;
      });
    }

    // Automatically hide after 5 seconds
    _hideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isVisible = false;
        });
      }
    });
  }

  String _getLocalizedTitle(Locale locale) {
    if (locale.languageCode == 'fa') return 'اتصال ناموفق بود';
    if (locale.languageCode == 'ps') return 'اریکه ونشوه';
    return 'Connection failed';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = Localizations.localeOf(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: const ValueKey('connection_failed_banner'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: isDark
            ? Colors.red.shade900.withValues(alpha: 0.25)
            : Colors.red.shade50,
        child: Row(
          children: [
            Icon(Icons.wifi_off_rounded, size: 16, color: Colors.red.shade700),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _getLocalizedTitle(locale),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.red.shade200 : Colors.red.shade900,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                _hideTimer?.cancel();
                setState(() => _isVisible = false);
              },
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
