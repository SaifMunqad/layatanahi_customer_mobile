import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/home/home_tab_pagination.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Categories tab grid displayed inside `HomeLayout`.
class HomeCategoriesTabView extends StatefulWidget {
  /// Spacing between category cards in the Home categories grid.
  static const double gridSpacing = 12.0;

  /// Default horizontal padding around the Home categories grid.
  static const double gridDefaultHorizontalPadding = 12.0;

  /// Returns the column count used by the Home categories grid for [context].
  static int crossAxisCountFor(BuildContext context) {
    final isLandscape = AppResponsive.isLandscape(context);
    final isTablet = AppResponsive.isTablet(context);
    return switch ((isTablet, isLandscape)) {
      (true, true) => 4,
      (true, false) => 3,
      (false, true) => 3,
      (false, false) => 2,
    };
  }

  /// Computes the rendered [Size] of a single [CategoryCard] inside the Home
  /// categories grid for a given viewport [availableWidth].
  static Size cardSizeForWidth(
    BuildContext context, {
    required double availableWidth,
  }) {
    final crossAxisCount = crossAxisCountFor(context);
    final horizontalPadding = AppResponsive.horizontalPadding(
      context,
      defaultPadding: gridDefaultHorizontalPadding,
    );
    final gridWidth = (availableWidth -
            horizontalPadding * 2 -
            gridSpacing * (crossAxisCount - 1))
        .clamp(0.0, double.infinity);
    final width = gridWidth / crossAxisCount;
    return Size(width, width * 4 / 3);
  }

  /// Accent color passed to category cards and refresh indicators.
  final Color brandColor;

  /// Top padding reserved for the collapsible portrait toolbar.
  final double extraTopPadding;

  /// Registers the tab's [ScrollController] with the parent layout.
  final void Function(ScrollController) onControllerCreated;

  /// Unregisters the tab's [ScrollController] on disposal.
  final void Function(ScrollController) onControllerDisposed;

  /// Creates a [HomeCategoriesTabView].
  const HomeCategoriesTabView({
    super.key,
    required this.brandColor,
    required this.extraTopPadding,
    required this.onControllerCreated,
    required this.onControllerDisposed,
  });

  @override
  State<HomeCategoriesTabView> createState() => _HomeCategoriesTabViewState();
}

class _HomeCategoriesTabViewState extends State<HomeCategoriesTabView>
    with
        AutomaticKeepAliveClientMixin,
        HomePaginatedTabScrollMixin<HomeCategoriesTabView> {
  @override
  bool get wantKeepAlive => true;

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
        final crossAxisCount =
            HomeCategoriesTabView.crossAxisCountFor(context);

        final basePadding = AppResponsive.padding(
          context,
          defaultHorizontal: HomeCategoriesTabView.gridDefaultHorizontalPadding,
        );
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
                mainAxisSpacing: HomeCategoriesTabView.gridSpacing,
                crossAxisSpacing: HomeCategoriesTabView.gridSpacing,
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
                    mainAxisSpacing: HomeCategoriesTabView.gridSpacing,
                    crossAxisSpacing: HomeCategoriesTabView.gridSpacing,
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
