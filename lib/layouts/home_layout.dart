import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/home/connection_failed_banner.dart';
import 'package:layatanahi_mobile/layouts/home/home_brands_tab.dart';
import 'package:layatanahi_mobile/layouts/home/home_businesses_tab.dart';
import 'package:layatanahi_mobile/layouts/home/home_categories_tab.dart';
import 'package:layatanahi_mobile/layouts/home/home_header_collapse.dart';
import 'package:layatanahi_mobile/layouts/home/home_header_widgets.dart';
import 'package:layatanahi_mobile/layouts/home/home_products_tab.dart';
import 'package:layatanahi_mobile/layouts/home/home_tab_pagination.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

export 'package:layatanahi_mobile/layouts/home/connection_failed_banner.dart';

/// Compatibility helper computing responsive padding for home tab views.
///
/// Forwards to [AppResponsive.padding] to maintain backward compatibility.
EdgeInsets getHomeResponsivePadding(
  BuildContext context, {
  double vertical = 16.0,
}) {
  return AppResponsive.padding(context, vertical: vertical);
}

/// Independent Home Page Layout.
///
/// Features:
/// - Top bar with profile avatar, centered Layatanahi brand icon, and search.
/// - In phone portrait mode, scrolling down smoothly collapses the top toolbar
///   while keeping the [TabBar] pinned; on tablet and landscape screens it stays fixed.
/// - Four independent tabs (Products, Categories, Businesses, Brands), each with
///   its own [ScrollController], pull-to-refresh, and infinite scroll pagination.
/// - Integrated [FloatingCartButton] visibility updates via [ScrollToHideListener].
class HomeLayout extends StatefulWidget {
  /// Key assigned to the Home top toolbar widget.
  static const Key topBarKey = ValueKey('home_top_app_bar');

  /// Key assigned to the Home pinned tab bar widget.
  static const Key tabBarKey = ValueKey('home_tab_bar');

  /// Accent color applied across tabs, indicators, and badges.
  final Color brandColor;

  /// Optional callback invoked when tapping the user avatar.
  final VoidCallback? onProfileTap;

  /// Optional callback invoked when tapping the search action icon.
  final VoidCallback? onSearchTap;

  /// Creates a [HomeLayout].
  const HomeLayout({
    super.key,
    this.brandColor = Colors.cyan,
    this.onProfileTap,
    this.onSearchTap,
  });

  @override
  State<HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends State<HomeLayout> with TickerProviderStateMixin {
  static const Duration _tabTransitionDuration = Duration(milliseconds: 140);

  late final TabController _tabController;
  late final HomeHeaderCollapseController _collapseController;
  int _lastObservedTab = 0;

  static const _tabDefs = [
    (title: 'Products', icon: Icons.inventory_2_outlined),
    (title: 'Categories', icon: Icons.grid_view_outlined),
    (title: 'Businesses', icon: Icons.storefront_outlined),
    (title: 'Brands', icon: Icons.verified_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabDefs.length,
      vsync: this,
      animationDuration: _tabTransitionDuration,
    );
    _collapseController = HomeHeaderCollapseController(this);
    _tabController.addListener(_onTabControllerChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final hydration = AppController.instance.startupHydrationFuture;
      if (hydration != null) {
        try {
          await hydration.timeout(const Duration(seconds: 2));
        } catch (_) {}
      }
      if (!mounted) return;
      final dm = AppDataManager.instance;
      if (!dm.hasAttemptedSync && !dm.isLoading) {
        unawaited(dm.syncFromBackend());
      } else {
        _ensureTabLoaded(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabControllerChanged);
    _tabController.dispose();
    _collapseController.dispose();
    super.dispose();
  }

  void _ensureTabLoaded(int tabIndex) {
    final dm = AppDataManager.instance;
    switch (tabIndex) {
      case 0:
        if (!dm.productsState.hasAttemptedSync && !dm.productsState.isLoading) {
          unawaited(dm.refreshProducts());
        }
      case 1:
        if (!dm.categoriesState.hasAttemptedSync &&
            !dm.categoriesState.isLoading) {
          unawaited(dm.refreshCategories());
        }
      case 2:
        if (!dm.businessesState.hasAttemptedSync &&
            !dm.businessesState.isLoading) {
          unawaited(dm.refreshBusinesses());
        }
      case 3:
        if (!dm.brandsState.hasAttemptedSync && !dm.brandsState.isLoading) {
          unawaited(dm.refreshBrands());
        }
    }
  }

  void _onTabControllerChanged() {
    final nextTab = _tabController.index;
    if (nextTab == _lastObservedTab) return;
    _lastObservedTab = nextTab;
    final isCollapsible =
        !AppResponsive.isLandscape(context) && !AppResponsive.isTablet(context);
    _collapseController.syncForTab(nextTab, isCollapsible: isCollapsible);
    _ensureTabLoaded(nextTab);
  }

  Widget _wrapTabListener(
    int tabIndex,
    bool isCollapsibleHeader,
    Widget child,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) =>
          _collapseController.handleScrollNotification(
            tabIndex: tabIndex,
            activeTabIndex: _tabController.index,
            notification: notification,
            isCollapsible: isCollapsibleHeader,
          ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final isLandscape = AppResponsive.isLandscape(context);
    final isTablet = AppResponsive.isTablet(context);
    final showTopBar = !isLandscape;
    final isCollapsibleHeader = !isLandscape && !isTablet;

    if (!isCollapsibleHeader &&
        _collapseController.collapseOffset.value != 0.0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _collapseController.collapseOffset.value = 0.0;
      });
    }

    final double contentTopOffset = showTopBar
        ? (isCollapsibleHeader
              ? HomeTabBar.barHeight
              : kToolbarHeight + HomeTabBar.barHeight)
        : HomeTabBar.barHeight;
    final double extraTopPadding = isCollapsibleHeader ? kToolbarHeight : 0.0;

    final topBarWidget = showTopBar
        ? HomeTopAppBar(
            brandColor: widget.brandColor,
            scaffoldBg: scaffoldBg,
            tabController: _tabController,
            barKey: HomeLayout.topBarKey,
            onProfileTap: widget.onProfileTap,
            onSearchTap: widget.onSearchTap,
          )
        : const SizedBox.shrink();

    final tabBarWidget = HomeTabBar(
      tabController: _tabController,
      brandColor: widget.brandColor,
      scaffoldBg: scaffoldBg,
      barKey: HomeLayout.tabBarKey,
      tabDefs: _tabDefs,
      onActiveTabTapped: _collapseController.scrollTabToTop,
    );

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        bottom: false,
        child: ScrollToHideListener(
          onVisibilityChanged: (_) {},
          child: Stack(
            children: [
              Positioned.fill(
                top: contentTopOffset,
                child: TabBarView(
                  controller: _tabController,
                  physics: const HomeFastTabPageScrollPhysics(),
                  children: [
                    _wrapTabListener(
                      0,
                      isCollapsibleHeader,
                      HomeProductsTabView(
                        key: const PageStorageKey('home_products_tab'),
                        brandColor: widget.brandColor,
                        extraTopPadding: extraTopPadding,
                        onControllerCreated: (c) =>
                            _collapseController.registerScrollController(0, c),
                        onControllerDisposed: (c) => _collapseController
                            .unregisterScrollController(0, c),
                      ),
                    ),
                    _wrapTabListener(
                      1,
                      isCollapsibleHeader,
                      HomeCategoriesTabView(
                        key: const PageStorageKey('home_categories_tab'),
                        brandColor: widget.brandColor,
                        extraTopPadding: extraTopPadding,
                        onControllerCreated: (c) =>
                            _collapseController.registerScrollController(1, c),
                        onControllerDisposed: (c) => _collapseController
                            .unregisterScrollController(1, c),
                      ),
                    ),
                    _wrapTabListener(
                      2,
                      isCollapsibleHeader,
                      HomeBusinessesTabView(
                        key: const PageStorageKey('home_businesses_tab'),
                        brandColor: widget.brandColor,
                        extraTopPadding: extraTopPadding,
                        onControllerCreated: (c) =>
                            _collapseController.registerScrollController(2, c),
                        onControllerDisposed: (c) => _collapseController
                            .unregisterScrollController(2, c),
                      ),
                    ),
                    _wrapTabListener(
                      3,
                      isCollapsibleHeader,
                      HomeBrandsTabView(
                        key: const PageStorageKey('home_brands_tab'),
                        brandColor: widget.brandColor,
                        extraTopPadding: extraTopPadding,
                        onControllerCreated: (c) =>
                            _collapseController.registerScrollController(3, c),
                        onControllerDisposed: (c) => _collapseController
                            .unregisterScrollController(3, c),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ColoredBox(
                      color: scaffoldBg,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (showTopBar && isCollapsibleHeader)
                            ValueListenableBuilder<double>(
                              valueListenable:
                                  _collapseController.collapseOffset,
                              child: topBarWidget,
                              builder: (context, collapse, child) {
                                final factor =
                                    ((kToolbarHeight - collapse) /
                                            kToolbarHeight)
                                        .clamp(0.0, 1.0);
                                return ClipRect(
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    heightFactor: factor,
                                    child: child,
                                  ),
                                );
                              },
                            )
                          else if (showTopBar)
                            topBarWidget,
                          tabBarWidget,
                        ],
                      ),
                    ),
                    ConnectionFailedBanner(brandColor: widget.brandColor),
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
