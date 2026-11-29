import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/home/home_tab_pagination.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/layatanahi_logo.dart';

/// Top toolbar displayed on the Home screen in portrait mode.
class HomeTopAppBar extends StatelessWidget {
  /// Accent color for the avatar ring and loading spinner.
  final Color brandColor;

  /// Background surface color matching the parent scaffold.
  final Color scaffoldBg;

  /// Active tab controller used to reflect the current tab's loading state.
  final TabController tabController;

  /// Key applied to the toolbar container for widget-test verification.
  final Key barKey;

  /// Optional override invoked when tapping the user avatar.
  final VoidCallback? onProfileTap;

  /// Optional callback invoked when tapping the search action button.
  final VoidCallback? onSearchTap;

  /// Creates a [HomeTopAppBar].
  const HomeTopAppBar({
    super.key,
    required this.brandColor,
    required this.scaffoldBg,
    required this.tabController,
    required this.barKey,
    this.onProfileTap,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      key: barKey,
      height: kToolbarHeight,
      color: scaffoldBg,
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: NavigationToolbar(
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8.0),
          child: Center(
            widthFactor: 1.0,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap:
                  onProfileTap ??
                  () {
                    Navigator.of(context).push(
                      StartSlideRoute(
                        page: ProfileLayout(brandColor: brandColor),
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
                    imageUrl: !isGuest ? user.avatarUrl : null,
                    name: !isGuest ? user.fullName : null,
                    radius: 17,
                    brandColor: brandColor,
                  );
                },
              ),
            ),
          ),
        ),
        middle: LayatanahiLogo(
          size: 34,
          color: isDark ? Colors.white : brandColor,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([
                tabController,
                AppDataManager.instance.productsState,
                AppDataManager.instance.categoriesState,
                AppDataManager.instance.businessesState,
                AppDataManager.instance.brandsState,
              ]),
              builder: (context, _) {
                final dm = AppDataManager.instance;
                final activeIsLoading = switch (tabController.index) {
                  0 => dm.productsState.isLoading,
                  1 => dm.categoriesState.isLoading,
                  2 => dm.businessesState.isLoading,
                  3 => dm.brandsState.isLoading,
                  _ => false,
                };
                if (!activeIsLoading) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4.0),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(brandColor),
                      ),
                    ),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: l10n?.navDiscover ?? 'Search',
              icon: Icon(
                Icons.search_rounded,
                color: isDark ? Colors.white : const Color(0xFF1B232D),
                size: 24,
              ),
              onPressed: onSearchTap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pinned Home [TabBar] container with responsive max-width constraints.
class HomeTabBar extends StatelessWidget {
  /// Tab bar height matching the outer layout offset.
  static const double barHeight = 44.0;

  /// Controller synchronizing tab selection and indicator position.
  final TabController tabController;

  /// Accent color for the active tab label, icon, and indicator.
  final Color brandColor;

  /// Background color matching the parent scaffold.
  final Color scaffoldBg;

  /// Key applied to the tab bar container for widget-test verification.
  final Key barKey;

  /// Tab title/icon pairs in display order.
  final List<({String title, IconData icon})> tabDefs;

  /// Callback invoked when the user taps an already-selected tab to scroll top.
  final ValueChanged<int> onActiveTabTapped;

  /// Creates a [HomeTabBar].
  const HomeTabBar({
    super.key,
    required this.tabController,
    required this.brandColor,
    required this.scaffoldBg,
    required this.barKey,
    required this.tabDefs,
    required this.onActiveTabTapped,
  });

  String _localizedTitle(String title, AppLocalizations? l10n) {
    return switch (title) {
      'Products' => l10n?.tabProducts ?? title,
      'Categories' => l10n?.tabCategories ?? title,
      'Businesses' => l10n?.tabBusinesses ?? title,
      'Brands' => l10n?.tabBrands ?? title,
      _ => title,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Container(
      key: barKey,
      height: barHeight,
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
            controller: tabController,
            labelColor: brandColor,
            unselectedLabelColor: unselectedColor,
            indicatorColor: brandColor,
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
              if (!tabController.indexIsChanging) {
                onActiveTabTapped(index);
              }
            },
            tabs: List.generate(tabDefs.length, (index) {
              final item = tabDefs[index];
              return Tab(
                height: 40.0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    HomeTabIconReveal(
                      tabController: tabController,
                      index: index,
                      icon: item.icon,
                      color: brandColor,
                    ),
                    Flexible(
                      child: Text(
                        _localizedTitle(item.title, l10n),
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
}
