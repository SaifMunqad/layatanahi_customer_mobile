import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
EdgeInsets getHomeResponsivePadding(
  BuildContext context, {
  double vertical = 16.0,
}) {
  return AppResponsive.padding(context, vertical: vertical);
}

/// Independent Home Page Layout.
///
/// Features:
/// - Top bar with profile avatar, centered Layatanahi brand icon, and search icon.
/// - In **phone portrait mode only**, scrolling down smoothly collapses the top
///   toolbar while keeping the [TabBar] pinned; scrolling up reveals it again.
///   On tablet and landscape screens, the header remains fixed.
/// - Four independent tabs (Products, Categories, Businesses, Brands), each with
///   its own [ScrollController], independent server data/request, pull-to-refresh,
///   and infinite scroll pagination.
/// - Integrated [FloatingCartButton] that hides when scrolling down and reveals when scrolling up.
class HomeLayout extends StatefulWidget {
  static const Key topBarKey = ValueKey('home_top_app_bar');
  static const Key tabBarKey = ValueKey('home_tab_bar');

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

class _HomeLayoutState extends State<HomeLayout> with TickerProviderStateMixin {
  static const double _tabBarHeight = 44.0;
  static const Duration _tabTransitionDuration = Duration(milliseconds: 140);

  late final TabController _tabController;
  late final AnimationController _collapseSnapController;
  Animation<double>? _collapseSnapAnimation;

  final ValueNotifier<double> _headerCollapseNotifier = ValueNotifier<double>(0.0);

  final Map<int, double> _tabCollapse = {0: 0.0, 1: 0.0, 2: 0.0, 3: 0.0};
  final Map<int, ScrollController> _tabControllers = {};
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
    _collapseSnapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 130),
    );

    _tabController.addListener(_onTabControllerChanged);

    // Load fresh data from server in the background only after Home is rendered
    // (waiting briefly for startup cache hydration when launched from main()).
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
      }
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabControllerChanged);
    _tabController.dispose();
    _collapseSnapController.dispose();
    _headerCollapseNotifier.dispose();
    super.dispose();
  }

  void _ensureTabLoaded(int tabIndex) {
    final dm = AppDataManager.instance;
    switch (tabIndex) {
      case 0:
        if (!dm.productsState.hasAttemptedSync && !dm.productsState.isLoading) {
          unawaited(dm.refreshProducts());
        }
        break;
      case 1:
        if (!dm.categoriesState.hasAttemptedSync &&
            !dm.categoriesState.isLoading) {
          unawaited(dm.refreshCategories());
        }
        break;
      case 2:
        if (!dm.businessesState.hasAttemptedSync &&
            !dm.businessesState.isLoading) {
          unawaited(dm.refreshBusinesses());
        }
        break;
      case 3:
        if (!dm.brandsState.hasAttemptedSync && !dm.brandsState.isLoading) {
          unawaited(dm.refreshBrands());
        }
        break;
    }
  }

  void _onTabControllerChanged() {
    final nextTab = _tabController.index;
    if (nextTab != _lastObservedTab) {
      _lastObservedTab = nextTab;
      final isLandscape = AppResponsive.isLandscape(context);
      final isTablet = AppResponsive.isTablet(context);
      final isCollapsible = !isLandscape && !isTablet;
      final target = isCollapsible ? (_tabCollapse[nextTab] ?? 0.0) : 0.0;
      _animateHeaderCollapseTo(target);
      _ensureTabLoaded(nextTab);
    }
  }

  void _registerTabScrollController(int tabIndex, ScrollController controller) {
    _tabControllers[tabIndex] = controller;
  }

  void _unregisterTabScrollController(int tabIndex, ScrollController controller) {
    if (_tabControllers[tabIndex] == controller) {
      _tabControllers.remove(tabIndex);
    }
  }

  void _animateHeaderCollapseTo(double target) {
    final clampedTarget = target.clamp(0.0, kToolbarHeight);
    if ((_headerCollapseNotifier.value - clampedTarget).abs() < 0.5) {
      _headerCollapseNotifier.value = clampedTarget;
      return;
    }
    _collapseSnapController.stop();
    _collapseSnapAnimation = Tween<double>(
      begin: _headerCollapseNotifier.value,
      end: clampedTarget,
    ).animate(
      CurvedAnimation(
        parent: _collapseSnapController,
        curve: Curves.easeOutCubic,
      ),
    )..addListener(_applySnapAnimationValue);
    _collapseSnapController.forward(from: 0.0);
  }

  void _applySnapAnimationValue() {
    final anim = _collapseSnapAnimation;
    if (anim != null) {
      _headerCollapseNotifier.value = anim.value;
    }
  }

  void _scrollTabToTop(int tabIndex) {
    _tabCollapse[tabIndex] = 0.0;
    _animateHeaderCollapseTo(0.0);
    final controller = _tabControllers[tabIndex];
    if (controller != null && controller.hasClients && controller.offset > 0) {
      controller.animateTo(
        0.0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  bool _handleTabScrollNotification(
    int tabIndex,
    ScrollNotification notification,
    bool isCollapsible,
  ) {
    if (notification.metrics.axis != Axis.vertical || notification.depth != 0) {
      return false;
    }
    if (!isCollapsible) {
      if (_headerCollapseNotifier.value != 0.0) {
        _headerCollapseNotifier.value = 0.0;
      }
      return false;
    }

    final metrics = notification.metrics;

    if (notification is ScrollUpdateNotification) {
      // Ignore bottom overscroll bounce so bouncing at the end of a list doesn't pop header open
      if (metrics.pixels > metrics.maxScrollExtent && metrics.maxScrollExtent > 0) {
        return false;
      }

      double next;
      if (metrics.pixels <= 0.0 || metrics.maxScrollExtent <= 0.0) {
        next = 0.0;
      } else {
        final delta = notification.scrollDelta ?? 0.0;
        if (delta == 0.0) return false;
        _collapseSnapController.stop();
        final current = _tabCollapse[tabIndex] ?? 0.0;
        final maxCollapse = math.min(kToolbarHeight, metrics.pixels);
        next = (current + delta).clamp(0.0, maxCollapse);
      }

      _tabCollapse[tabIndex] = next;
      if (_tabController.index == tabIndex) {
        _headerCollapseNotifier.value = next;
      }
    } else if (notification is ScrollEndNotification) {
      final current = _tabCollapse[tabIndex] ?? 0.0;
      if (current > 0.0 && current < kToolbarHeight) {
        final snapTarget =
            (metrics.pixels < kToolbarHeight || current < kToolbarHeight * 0.5)
                ? 0.0
                : kToolbarHeight;
        _tabCollapse[tabIndex] = snapTarget;
        if (_tabController.index == tabIndex) {
          _animateHeaderCollapseTo(snapTarget);
        }
      }
    }

    return false;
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

  Widget _buildTopAppBar(
    BuildContext context,
    AppLocalizations? l10n,
    bool isDark,
    Color scaffoldBg,
  ) {
    return Container(
      key: HomeLayout.topBarKey,
      height: kToolbarHeight,
      color: scaffoldBg,
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: NavigationToolbar(
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8.0),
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
        middle: LayatanahiLogo(
          size: 34,
          color: isDark ? Colors.white : widget.brandColor,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([
                _tabController,
                AppDataManager.instance.productsState,
                AppDataManager.instance.categoriesState,
                AppDataManager.instance.businessesState,
                AppDataManager.instance.brandsState,
              ]),
              builder: (context, _) {
                final dm = AppDataManager.instance;
                final activeIsLoading = switch (_tabController.index) {
                  0 => dm.productsState.isLoading,
                  1 => dm.categoriesState.isLoading,
                  2 => dm.businessesState.isLoading,
                  3 => dm.brandsState.isLoading,
                  _ => false,
                };
                if (activeIsLoading) {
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
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(
    BuildContext context,
    AppLocalizations? l10n,
    bool isDark,
    Color scaffoldBg,
  ) {
    final unselectedColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Container(
      key: HomeLayout.tabBarKey,
      height: _tabBarHeight,
      decoration: BoxDecoration(
        color: scaffoldBg,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
            width: 1.0,
          ),
        ),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppResponsive.defaultMaxContentWidth,
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: widget.brandColor,
            unselectedLabelColor: unselectedColor,
            indicatorColor: widget.brandColor,
            indicatorWeight: 3.0,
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
            onTap: (index) {
              if (!_tabController.indexIsChanging) {
                _scrollTabToTop(index);
              }
            },
            tabs: List.generate(_tabDefs.length, (index) {
              final item = _tabDefs[index];

              return Tab(
                height: 40.0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _TabIconReveal(
                      tabController: _tabController,
                      index: index,
                      icon: item.icon,
                      color: widget.brandColor,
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
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scaffoldBg = theme.scaffoldBackgroundColor;

    final isLandscape = AppResponsive.isLandscape(context);
    final isTablet = AppResponsive.isTablet(context);
    final showTopBar = !isLandscape;
    // Collapsible top bar applies ONLY in phone portrait mode
    final isCollapsibleHeader = !isLandscape && !isTablet;

    if (!isCollapsibleHeader && _headerCollapseNotifier.value != 0.0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _headerCollapseNotifier.value = 0.0;
      });
    }

    // Constant content top offset per device/orientation avoids LayoutBuilder churn while scrolling
    final double contentTopOffset = showTopBar
        ? (isCollapsibleHeader ? _tabBarHeight : kToolbarHeight + _tabBarHeight)
        : _tabBarHeight;
    final double extraTopPadding = isCollapsibleHeader ? kToolbarHeight : 0.0;

    final topBarWidget = showTopBar
        ? _buildTopAppBar(context, l10n, isDark, scaffoldBg)
        : const SizedBox.shrink();
    final tabBarWidget = _buildTabBar(context, l10n, isDark, scaffoldBg);
    final bannerWidget = ConnectionFailedBanner(brandColor: widget.brandColor);

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        bottom: false,
        child: ScrollToHideListener(
          onVisibilityChanged: (_) {},
          child: Stack(
            children: [
              // Main independent tab content
              Positioned.fill(
                top: contentTopOffset,
                child: TabBarView(
                  controller: _tabController,
                  physics: const _FastTabPageScrollPhysics(),
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: (n) =>
                          _handleTabScrollNotification(0, n, isCollapsibleHeader),
                      child: _ProductsTabView(
                        key: const PageStorageKey('home_products_tab'),
                        brandColor: widget.brandColor,
                        extraTopPadding: extraTopPadding,
                        onControllerCreated: (c) => _registerTabScrollController(0, c),
                        onControllerDisposed: (c) => _unregisterTabScrollController(0, c),
                      ),
                    ),
                    NotificationListener<ScrollNotification>(
                      onNotification: (n) =>
                          _handleTabScrollNotification(1, n, isCollapsibleHeader),
                      child: _CategoriesTabView(
                        key: const PageStorageKey('home_categories_tab'),
                        brandColor: widget.brandColor,
                        extraTopPadding: extraTopPadding,
                        onControllerCreated: (c) => _registerTabScrollController(1, c),
                        onControllerDisposed: (c) => _unregisterTabScrollController(1, c),
                      ),
                    ),
                    NotificationListener<ScrollNotification>(
                      onNotification: (n) =>
                          _handleTabScrollNotification(2, n, isCollapsibleHeader),
                      child: _BusinessesTabView(
                        key: const PageStorageKey('home_businesses_tab'),
                        brandColor: widget.brandColor,
                        extraTopPadding: extraTopPadding,
                        onControllerCreated: (c) => _registerTabScrollController(2, c),
                        onControllerDisposed: (c) => _unregisterTabScrollController(2, c),
                      ),
                    ),
                    NotificationListener<ScrollNotification>(
                      onNotification: (n) =>
                          _handleTabScrollNotification(3, n, isCollapsibleHeader),
                      child: _BrandsTabView(
                        key: const PageStorageKey('home_brands_tab'),
                        brandColor: widget.brandColor,
                        extraTopPadding: extraTopPadding,
                        onControllerCreated: (c) => _registerTabScrollController(3, c),
                        onControllerDisposed: (c) => _unregisterTabScrollController(3, c),
                      ),
                    ),
                  ],
                ),
              ),

              // Top Header (collapses smoothly on phone portrait scroll down, pinned elsewhere)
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
                              valueListenable: _headerCollapseNotifier,
                              child: topBarWidget,
                              builder: (context, collapse, child) {
                                final factor =
                                    ((kToolbarHeight - collapse) / kToolbarHeight)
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
                    bannerWidget,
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

/// Fast-settling clamping scroll physics for horizontal [TabBarView] swipes.
///
/// Reduces the spring settle tail after tab swipes so Flutter's [PageView]
/// exits its ballistic [IgnorePointer] lock quickly (~140ms) and users can
/// immediately scroll vertically (`y`) or horizontally (`x`) without delay.
class _FastTabPageScrollPhysics extends ClampingScrollPhysics {
  const _FastTabPageScrollPhysics({super.parent});

  static final SpringDescription _fastSpring =
      SpringDescription.withDampingRatio(
    mass: 0.5,
    stiffness: 900.0,
    ratio: 1.0,
  );

  @override
  _FastTabPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _FastTabPageScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => _fastSpring;

  @override
  Tolerance toleranceFor(ScrollMetrics metrics) {
    final dpr = metrics.devicePixelRatio;
    return Tolerance(
      velocity: 1.0 / (0.025 * dpr),
      distance: 2.0 / dpr,
    );
  }
}

/// Smoothly reveals the active tab icon and hides inactive tab icons directly
/// from [TabController.animation] without rebuilding [TabBar].
class _TabIconReveal extends StatelessWidget {
  final TabController tabController;
  final int index;
  final IconData icon;
  final Color color;

  const _TabIconReveal({
    required this.tabController,
    required this.index,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final animation = tabController.animation;
    final listenable = animation != null
        ? Listenable.merge([tabController, animation])
        : tabController;

    return AnimatedBuilder(
      animation: listenable,
      builder: (context, child) {
        final animVal = animation?.value ?? tabController.index.toDouble();
        double t;
        if (tabController.indexIsChanging) {
          final target = tabController.index;
          final prev = tabController.previousIndex;
          if (target == prev) {
            t = index == target ? 1.0 : 0.0;
          } else {
            final progress =
                ((animVal - prev) / (target - prev)).clamp(0.0, 1.0);
            if (index == target) {
              t = progress;
            } else if (index == prev) {
              t = 1.0 - progress;
            } else {
              t = 0.0;
            }
          }
        } else {
          t = (1.0 - (animVal - index).abs()).clamp(0.0, 1.0);
        }

        if (t <= 0.001) {
          return const SizedBox.shrink();
        }

        return ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: t,
            child: Opacity(
              opacity: t,
              child: child,
            ),
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// Mixin providing an independent [ScrollController] and infinite scroll pagination
/// trigger that stops cleanly when the server reports the last page.
mixin _PaginatedTabScrollMixin<W extends StatefulWidget> on State<W> {
  static const double _loadMoreThresholdPx = 320.0;

  late final ScrollController scrollController;

  int get tabIndex;
  void Function(ScrollController) get onRegisterController;
  void Function(ScrollController) get onUnregisterController;
  bool get canLoadMore;
  bool get isCurrentlyLoadingMore;
  Future<bool> performLoadMore();

  void initTabScrollController() {
    scrollController = ScrollController();
    scrollController.addListener(_onScrollPositionChanged);
    onRegisterController(scrollController);
  }

  void disposeTabScrollController() {
    scrollController.removeListener(_onScrollPositionChanged);
    onUnregisterController(scrollController);
    scrollController.dispose();
  }

  void _onScrollPositionChanged() {
    if (!scrollController.hasClients) return;
    if (!canLoadMore || isCurrentlyLoadingMore) return;

    final pos = scrollController.position;
    if (pos.maxScrollExtent <= 0) return;
    if (pos.pixels >= pos.maxScrollExtent - _loadMoreThresholdPx) {
      unawaited(performLoadMore());
    }
  }
}

/// Subtle bottom loading spinner displayed ONLY while fetching the next page.
/// Renders nothing when idle or on the last page.
class _PaginationLoadingOverlay extends StatelessWidget {
  final bool isLoadingMore;
  final Color brandColor;

  const _PaginationLoadingOverlay({
    required this.isLoadingMore,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLoadingMore) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 78,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (isDark ? const Color(0xFF1B232D) : Colors.white)
                  .withValues(alpha: 0.92),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(brandColor),
              ),
            ),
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
  final double extraTopPadding;
  final void Function(ScrollController) onControllerCreated;
  final void Function(ScrollController) onControllerDisposed;

  const _ProductsTabView({
    super.key,
    required this.brandColor,
    required this.extraTopPadding,
    required this.onControllerCreated,
    required this.onControllerDisposed,
  });

  @override
  State<_ProductsTabView> createState() => _ProductsTabViewState();
}

class _ProductsTabViewState extends State<_ProductsTabView>
    with AutomaticKeepAliveClientMixin, _PaginatedTabScrollMixin<_ProductsTabView> {
  @override
  bool get wantKeepAlive => true;

  @override
  int get tabIndex => 0;

  @override
  void Function(ScrollController) get onRegisterController =>
      widget.onControllerCreated;

  @override
  void Function(ScrollController) get onUnregisterController =>
      widget.onControllerDisposed;

  @override
  bool get canLoadMore => AppDataManager.instance.productsState.hasMore;

  @override
  bool get isCurrentlyLoadingMore =>
      AppDataManager.instance.productsState.isLoadingMore;

  @override
  Future<bool> performLoadMore() => AppDataManager.instance.loadMoreProducts();

  @override
  void initState() {
    super.initState();
    initTabScrollController();
  }

  @override
  void dispose() {
    disposeTabScrollController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dataManager = AppDataManager.instance;
    final tabState = dataManager.productsState;

    return ListenableBuilder(
      listenable: tabState,
      builder: (context, _) {
        final products = tabState.items;
        final isLoading = tabState.isLoading && products.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true) => 3,
          (true, false) => 2,
          (false, true) => 3,
          (false, false) => 2,
        };

        const spacing = 8.0;
        final basePadding = AppResponsive.padding(context, defaultHorizontal: 10.0);
        final gridPadding = basePadding.copyWith(
          top: basePadding.top + widget.extraTopPadding,
          bottom: 120,
        );

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: gridPadding,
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
          return Padding(
            padding: EdgeInsets.only(top: widget.extraTopPadding),
            child: NetworkErrorView(
              title: 'No Products Available',
              message: tabState.error != null
                  ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                  : 'No products were returned from the server.',
              onRetry: () => dataManager.refreshProducts(),
              onRefresh: dataManager.refreshProducts,
              brandColor: widget.brandColor,
            ),
          );
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: dataManager.refreshProducts,
              edgeOffset: widget.extraTopPadding,
              color: widget.brandColor,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final totalSpacing = spacing * (crossAxisCount - 1);
                  final itemWidth =
                      (constraints.maxWidth - totalSpacing) / crossAxisCount;
                  final itemHeight = itemWidth + 196.0;
                  final childAspectRatio = itemWidth / itemHeight;

                  return Scrollbar(
                    controller: scrollController,
                    child: GridView.builder(
                      controller: scrollController,
                      scrollCacheExtent: const ScrollCacheExtent.pixels(600.0),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: gridPadding,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return RepaintBoundary(
                          child: _CartAwareProductCard(
                            key: ValueKey('home_prod_${product.id}'),
                            product: product,
                            brandColor: widget.brandColor,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            _PaginationLoadingOverlay(
              isLoadingMore: tabState.isLoadingMore,
              brandColor: widget.brandColor,
            ),
          ],
        );
      },
    );
  }
}

/// Subscribes only to cart membership changes for a single [Product], preventing
/// full-grid rebuilds during scroll-to-hide toggles or unrelated cart updates.
class _CartAwareProductCard extends StatefulWidget {
  final Product product;
  final Color brandColor;

  const _CartAwareProductCard({
    super.key,
    required this.product,
    required this.brandColor,
  });

  @override
  State<_CartAwareProductCard> createState() => _CartAwareProductCardState();
}

class _CartAwareProductCardState extends State<_CartAwareProductCard> {
  late bool _isInCart;

  @override
  void initState() {
    super.initState();
    _isInCart = AppController.instance.isInCart(widget.product.id);
    AppController.instance.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant _CartAwareProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _isInCart = AppController.instance.isInCart(widget.product.id);
    }
  }

  @override
  void dispose() {
    AppController.instance.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    final next = AppController.instance.isInCart(widget.product.id);
    if (next != _isInCart && mounted) {
      setState(() {
        _isInCart = next;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProductCard(
      product: widget.product,
      brandColor: widget.brandColor,
      isInCart: _isInCart,
      onViewProduct: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(
              product: widget.product,
              brandColor: widget.brandColor,
            ),
          ),
        );
      },
      onAddToCart: (btnCtx) {
        final inCart = AppController.instance.isInCart(widget.product.id);
        if (!inCart) {
          AppController.instance.forceShowCart();
          AppController.instance.addProductToCart(widget.product);
          flyProductToCart(
            context: btnCtx,
            product: widget.product,
            brandColor: widget.brandColor,
          );
        } else {
          AppController.instance.removeProductFromCart(widget.product.id);
        }
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Categories Tab View
// ---------------------------------------------------------------------------
class _CategoriesTabView extends StatefulWidget {
  final Color brandColor;
  final double extraTopPadding;
  final void Function(ScrollController) onControllerCreated;
  final void Function(ScrollController) onControllerDisposed;

  const _CategoriesTabView({
    super.key,
    required this.brandColor,
    required this.extraTopPadding,
    required this.onControllerCreated,
    required this.onControllerDisposed,
  });

  @override
  State<_CategoriesTabView> createState() => _CategoriesTabViewState();
}

class _CategoriesTabViewState extends State<_CategoriesTabView>
    with
        AutomaticKeepAliveClientMixin,
        _PaginatedTabScrollMixin<_CategoriesTabView> {
  @override
  bool get wantKeepAlive => true;

  @override
  int get tabIndex => 1;

  @override
  void Function(ScrollController) get onRegisterController =>
      widget.onControllerCreated;

  @override
  void Function(ScrollController) get onUnregisterController =>
      widget.onControllerDisposed;

  @override
  bool get canLoadMore => AppDataManager.instance.categoriesState.hasMore;

  @override
  bool get isCurrentlyLoadingMore =>
      AppDataManager.instance.categoriesState.isLoadingMore;

  @override
  Future<bool> performLoadMore() =>
      AppDataManager.instance.loadMoreCategories();

  @override
  void initState() {
    super.initState();
    initTabScrollController();
  }

  @override
  void dispose() {
    disposeTabScrollController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dataManager = AppDataManager.instance;
    final tabState = dataManager.categoriesState;

    return ListenableBuilder(
      listenable: tabState,
      builder: (context, _) {
        final categories = tabState.items;
        final isLoading = tabState.isLoading && categories.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true) => 4,
          (true, false) => 3,
          (false, true) => 3,
          (false, false) => 2,
        };

        final basePadding = AppResponsive.padding(context, defaultHorizontal: 12.0);
        final gridPadding = basePadding.copyWith(
          top: basePadding.top + widget.extraTopPadding,
          bottom: 120,
        );

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: gridPadding,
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
          return Padding(
            padding: EdgeInsets.only(top: widget.extraTopPadding),
            child: NetworkErrorView(
              title: 'No Categories Available',
              message: tabState.error != null
                  ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                  : 'No categories were returned from the server.',
              onRetry: () => dataManager.refreshCategories(),
              onRefresh: dataManager.refreshCategories,
              brandColor: widget.brandColor,
            ),
          );
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: dataManager.refreshCategories,
              edgeOffset: widget.extraTopPadding,
              color: widget.brandColor,
              child: Scrollbar(
                controller: scrollController,
                child: GridView.builder(
                  controller: scrollController,
                  scrollCacheExtent: const ScrollCacheExtent.pixels(600.0),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: gridPadding,
                  itemCount: categories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 3 / 4,
                  ),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return RepaintBoundary(
                      child: CategoryCard(
                        key: ValueKey('home_cat_${cat.id}'),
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
                      ),
                    );
                  },
                ),
              ),
            ),
            _PaginationLoadingOverlay(
              isLoadingMore: tabState.isLoadingMore,
              brandColor: widget.brandColor,
            ),
          ],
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
  final double extraTopPadding;
  final void Function(ScrollController) onControllerCreated;
  final void Function(ScrollController) onControllerDisposed;

  const _BusinessesTabView({
    super.key,
    required this.brandColor,
    required this.extraTopPadding,
    required this.onControllerCreated,
    required this.onControllerDisposed,
  });

  @override
  State<_BusinessesTabView> createState() => _BusinessesTabViewState();
}

class _BusinessesTabViewState extends State<_BusinessesTabView>
    with
        AutomaticKeepAliveClientMixin,
        _PaginatedTabScrollMixin<_BusinessesTabView> {
  @override
  bool get wantKeepAlive => true;

  @override
  int get tabIndex => 2;

  @override
  void Function(ScrollController) get onRegisterController =>
      widget.onControllerCreated;

  @override
  void Function(ScrollController) get onUnregisterController =>
      widget.onControllerDisposed;

  @override
  bool get canLoadMore => AppDataManager.instance.businessesState.hasMore;

  @override
  bool get isCurrentlyLoadingMore =>
      AppDataManager.instance.businessesState.isLoadingMore;

  @override
  Future<bool> performLoadMore() =>
      AppDataManager.instance.loadMoreBusinesses();

  @override
  void initState() {
    super.initState();
    initTabScrollController();
  }

  @override
  void dispose() {
    disposeTabScrollController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dataManager = AppDataManager.instance;
    final tabState = dataManager.businessesState;

    return ListenableBuilder(
      listenable: tabState,
      builder: (context, _) {
        final businesses = tabState.items;
        final isLoading = tabState.isLoading && businesses.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true) => 4,
          (true, false) => 3,
          (false, true) => 3,
          (false, false) => 2,
        };

        final basePadding = AppResponsive.padding(context);
        final gridPadding = basePadding.copyWith(
          top: basePadding.top + widget.extraTopPadding,
          bottom: 120,
        );

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: gridPadding,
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
          return Padding(
            padding: EdgeInsets.only(top: widget.extraTopPadding),
            child: NetworkErrorView(
              title: 'No Businesses Available',
              message: tabState.error != null
                  ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                  : 'No businesses were returned from the server.',
              onRetry: () => dataManager.refreshBusinesses(),
              onRefresh: dataManager.refreshBusinesses,
              brandColor: widget.brandColor,
            ),
          );
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: dataManager.refreshBusinesses,
              edgeOffset: widget.extraTopPadding,
              color: widget.brandColor,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final totalSpacing = (crossAxisCount - 1) * 12.0;
                  final itemWidth = (constraints.maxWidth -
                          basePadding.horizontal -
                          totalSpacing) /
                      crossAxisCount;
                  final childAspectRatio = (itemWidth / 222.0).clamp(0.60, 1.15);

                  return Scrollbar(
                    controller: scrollController,
                    child: GridView.builder(
                      controller: scrollController,
                      scrollCacheExtent: const ScrollCacheExtent.pixels(600.0),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: gridPadding,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemCount: businesses.length,
                      itemBuilder: (context, index) {
                        final business = businesses[index];
                        return RepaintBoundary(
                          child: BusinessCard(
                            key: ValueKey('home_biz_${business.id}'),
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
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            _PaginationLoadingOverlay(
              isLoadingMore: tabState.isLoadingMore,
              brandColor: widget.brandColor,
            ),
          ],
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
  final double extraTopPadding;
  final void Function(ScrollController) onControllerCreated;
  final void Function(ScrollController) onControllerDisposed;

  const _BrandsTabView({
    super.key,
    required this.brandColor,
    required this.extraTopPadding,
    required this.onControllerCreated,
    required this.onControllerDisposed,
  });

  @override
  State<_BrandsTabView> createState() => _BrandsTabViewState();
}

class _BrandsTabViewState extends State<_BrandsTabView>
    with AutomaticKeepAliveClientMixin, _PaginatedTabScrollMixin<_BrandsTabView> {
  @override
  bool get wantKeepAlive => true;

  @override
  int get tabIndex => 3;

  @override
  void Function(ScrollController) get onRegisterController =>
      widget.onControllerCreated;

  @override
  void Function(ScrollController) get onUnregisterController =>
      widget.onControllerDisposed;

  @override
  bool get canLoadMore => AppDataManager.instance.brandsState.hasMore;

  @override
  bool get isCurrentlyLoadingMore =>
      AppDataManager.instance.brandsState.isLoadingMore;

  @override
  Future<bool> performLoadMore() => AppDataManager.instance.loadMoreBrands();

  @override
  void initState() {
    super.initState();
    initTabScrollController();
  }

  @override
  void dispose() {
    disposeTabScrollController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dataManager = AppDataManager.instance;
    final tabState = dataManager.brandsState;

    return ListenableBuilder(
      listenable: tabState,
      builder: (context, _) {
        final brands = tabState.items;
        final isLoading = tabState.isLoading && brands.isEmpty;
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true) => 4,
          (true, false) => 3,
          (false, true) => 3,
          (false, false) => 2,
        };

        final basePadding = AppResponsive.padding(context);
        final gridPadding = basePadding.copyWith(
          top: basePadding.top + widget.extraTopPadding,
          bottom: 120,
        );

        if (isLoading) {
          return ShimmerLoading(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: gridPadding,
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
          return Padding(
            padding: EdgeInsets.only(top: widget.extraTopPadding),
            child: NetworkErrorView(
              title: 'No Brands Available',
              message: tabState.error != null
                  ? 'Could not connect to ${ApiConfig.baseUrl}. Please check your connection or endpoint settings.'
                  : 'No brands were returned from the server.',
              onRetry: () => dataManager.refreshBrands(),
              onRefresh: dataManager.refreshBrands,
              brandColor: widget.brandColor,
            ),
          );
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: dataManager.refreshBrands,
              edgeOffset: widget.extraTopPadding,
              color: widget.brandColor,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final totalSpacing = (crossAxisCount - 1) * 12.0;
                  final itemWidth = (constraints.maxWidth -
                          basePadding.horizontal -
                          totalSpacing) /
                      crossAxisCount;
                  final childAspectRatio = (itemWidth / 185.0).clamp(0.65, 1.25);

                  return Scrollbar(
                    controller: scrollController,
                    child: GridView.builder(
                      controller: scrollController,
                      scrollCacheExtent: const ScrollCacheExtent.pixels(600.0),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: gridPadding,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemCount: brands.length,
                      itemBuilder: (context, index) {
                        final brand = brands[index];
                        return RepaintBoundary(
                          child: BrandCard(
                            key: ValueKey('home_brand_${brand.id}'),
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
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            _PaginationLoadingOverlay(
              isLoadingMore: tabState.isLoadingMore,
              brandColor: widget.brandColor,
            ),
          ],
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
