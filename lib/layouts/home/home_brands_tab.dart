import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/layouts/brand_products_page.dart';
import 'package:layatanahi_mobile/layouts/home/home_tab_pagination.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Brands tab grid displayed inside `HomeLayout`.
class HomeBrandsTabView extends StatefulWidget {
  /// Accent color passed to brand cards and refresh indicators.
  final Color brandColor;

  /// Top padding reserved for the collapsible portrait toolbar.
  final double extraTopPadding;

  /// Registers the tab's [ScrollController] with the parent layout.
  final void Function(ScrollController) onControllerCreated;

  /// Unregisters the tab's [ScrollController] on disposal.
  final void Function(ScrollController) onControllerDisposed;

  /// Creates a [HomeBrandsTabView].
  const HomeBrandsTabView({
    super.key,
    required this.brandColor,
    required this.extraTopPadding,
    required this.onControllerCreated,
    required this.onControllerDisposed,
  });

  @override
  State<HomeBrandsTabView> createState() => _HomeBrandsTabViewState();
}

class _HomeBrandsTabViewState extends State<HomeBrandsTabView>
    with
        AutomaticKeepAliveClientMixin,
        HomePaginatedTabScrollMixin<HomeBrandsTabView> {
  @override
  bool get wantKeepAlive => true;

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
                  final itemWidth =
                      (constraints.maxWidth -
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
            HomePaginationLoadingOverlay(
              isLoadingMore: tabState.isLoadingMore,
              brandColor: widget.brandColor,
            ),
          ],
        );
      },
    );
  }
}
