import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/home/home_tab_pagination.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Businesses tab grid displayed inside `HomeLayout`.
class HomeBusinessesTabView extends StatefulWidget {
  /// Accent color passed to business cards and refresh indicators.
  final Color brandColor;

  /// Top padding reserved for the collapsible portrait toolbar.
  final double extraTopPadding;

  /// Registers the tab's [ScrollController] with the parent layout.
  final void Function(ScrollController) onControllerCreated;

  /// Unregisters the tab's [ScrollController] on disposal.
  final void Function(ScrollController) onControllerDisposed;

  /// Creates a [HomeBusinessesTabView].
  const HomeBusinessesTabView({
    super.key,
    required this.brandColor,
    required this.extraTopPadding,
    required this.onControllerCreated,
    required this.onControllerDisposed,
  });

  @override
  State<HomeBusinessesTabView> createState() => _HomeBusinessesTabViewState();
}

class _HomeBusinessesTabViewState extends State<HomeBusinessesTabView>
    with
        AutomaticKeepAliveClientMixin,
        HomePaginatedTabScrollMixin<HomeBusinessesTabView> {
  @override
  bool get wantKeepAlive => true;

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
                  final itemWidth =
                      (constraints.maxWidth -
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
