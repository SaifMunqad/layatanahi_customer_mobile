import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// Helper to compute responsive horizontal padding in landscape mode
/// so content stays centered up to 1200px while the scrollable area fills 100% width.
EdgeInsets getHomeResponsivePadding(BuildContext context, {double vertical = 16.0}) {
  final screenWidth = MediaQuery.of(context).size.width;
  final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
  final hPadding = (isLandscape && screenWidth > 1200) ? (screenWidth - 1200) / 2 : 16.0;
  return EdgeInsets.symmetric(horizontal: hPadding, vertical: vertical);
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
class HomeLayout extends StatefulWidget {
  final Color brandColor;

  const HomeLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends State<HomeLayout> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _isFabVisible = true;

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final unselectedColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final cartCount = AppController.instance.cartItemCount;
        final cartBgColor = isDark ? Colors.white : const Color(0xFF1B232D);
        final cartFgColor = isDark ? Colors.black : Colors.white;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          // Fixed bottom-end Cart button that hides when scrolling down and reveals when scrolling up
          floatingActionButton: cartCount > 0
              ? AnimatedSlide(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  offset: _isFabVisible ? Offset.zero : const Offset(0, 2.0),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _isFabVisible ? 1.0 : 0.0,
                    child: FloatingActionButton(
                      backgroundColor: cartBgColor,
                      foregroundColor: cartFgColor,
                      elevation: 4,
                      shape: const CircleBorder(),
                      tooltip: 'Cart ($cartCount)',
                      onPressed: () => showCartBottomSheet(context, widget.brandColor),
                      child: Badge(
                        label: Text(
                          '$cartCount',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                        backgroundColor: widget.brandColor,
                        textColor: Colors.white,
                        child: Icon(Icons.shopping_cart_rounded, size: 24, color: cartFgColor),
                      ),
                    ),
                  ),
                )
              : null,
          body: NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.axis == Axis.vertical) {
                if (notification.direction == ScrollDirection.reverse) {
                  // Scrolling down: hide cart button
                  if (_isFabVisible) {
                    setState(() => _isFabVisible = false);
                  }
                  // In portrait mode, also hide the bottom navigation bar
                  if (!isLandscape) {
                    AppController.instance.setBottomNavVisible(false);
                  }
                } else if (notification.direction == ScrollDirection.forward) {
                  // Reverse scrolling up: reveal cart button
                  if (!_isFabVisible) {
                    setState(() => _isFabVisible = true);
                  }
                  // In portrait mode, also reveal bottom navigation bar
                  if (!isLandscape) {
                    AppController.instance.setBottomNavVisible(true);
                  }
                }
              }
              return false;
            },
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
                    // In landscape mode, app logo is already on top of the navigation rail, so hide it here
                    toolbarHeight: isLandscape ? 0 : kToolbarHeight,
                    title: isLandscape
                        ? null
                        : CircleAvatar(
                            radius: 18,
                            backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                            child: Icon(Icons.hub_rounded, color: widget.brandColor, size: 22),
                          ),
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
                            constraints: const BoxConstraints(maxWidth: 1200),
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
                                          Text(
                                            item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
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
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Products Tab View
// ---------------------------------------------------------------------------
class _ProductsTabView extends StatelessWidget {
  final Color brandColor;

  const _ProductsTabView({super.key, required this.brandColor});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: getHomeResponsivePadding(context),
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
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Featured Products',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Swipe left or right across tabs to discover Categories, Businesses, and Brands.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Trending Items',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {},
              child: Text('View All', style: TextStyle(color: brandColor)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        _ProductItemTile(
          title: 'Smart Wireless Noise-Cancelling Headphones',
          category: 'Electronics • Audio',
          price: '\$149.99',
          rating: '4.8 (320 reviews)',
          icon: Icons.headphones_rounded,
          brandColor: brandColor,
          isDark: isDark,
        ),
        const SizedBox(height: 10),
        _ProductItemTile(
          title: 'Ultra-lightweight Running Shoes Pro',
          category: 'Footwear • Sports',
          price: '\$89.50',
          rating: '4.9 (512 reviews)',
          icon: Icons.directions_run_rounded,
          brandColor: brandColor,
          isDark: isDark,
        ),
        const SizedBox(height: 10),
        _ProductItemTile(
          title: 'Mechanical Ergonomic Keyboard RGB',
          category: 'Computers & Accessories',
          price: '\$119.00',
          rating: '4.7 (194 reviews)',
          icon: Icons.keyboard_rounded,
          brandColor: brandColor,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _ProductItemTile extends StatelessWidget {
  final String title;
  final String category;
  final String price;
  final String rating;
  final IconData icon;
  final Color brandColor;
  final bool isDark;

  const _ProductItemTile({
    required this.title,
    required this.category,
    required this.price,
    required this.rating,
    required this.icon,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: brandColor.withValues(alpha: 0.15),
                child: Icon(icon, color: brandColor, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          price,
                          style: TextStyle(
                            color: brandColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          rating,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(Icons.add_shopping_cart_rounded, size: 18, color: brandColor),
                          tooltip: 'Add to Cart',
                          onPressed: () {
                            AppController.instance.addToCart(1);
                            AppToast.success('Added to cart! Total: ${AppController.instance.cartItemCount}');
                          },
                        ),
                      ],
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
// 2. Categories Tab View
// ---------------------------------------------------------------------------
class _CategoriesTabView extends StatelessWidget {
  final Color brandColor;

  const _CategoriesTabView({super.key, required this.brandColor});

  static const _categories = [
    (title: 'Electronics', count: '1,240 items', icon: Icons.devices_rounded),
    (title: 'Fashion & Apparel', count: '3,890 items', icon: Icons.checkroom_rounded),
    (title: 'Home & Living', count: '980 items', icon: Icons.chair_rounded),
    (title: 'Beauty & Health', count: '1,560 items', icon: Icons.spa_rounded),
    (title: 'Sports & Fitness', count: '820 items', icon: Icons.fitness_center_rounded),
    (title: 'Food & Groceries', count: '2,110 items', icon: Icons.shopping_basket_rounded),
    (title: 'Automotive', count: '450 items', icon: Icons.directions_car_rounded),
    (title: 'Books & Stationery', count: '760 items', icon: Icons.menu_book_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GridView.builder(
      padding: getHomeResponsivePadding(context),
      itemCount: _categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        final cat = _categories[index];
        return Material(
          color: isDark ? const Color(0xFF1B232D) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    child: Icon(cat.icon, color: brandColor, size: 22),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    cat.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cat.count,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.separated(
      padding: getHomeResponsivePadding(context),
      itemCount: _businesses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final b = _businesses[index];
        return Material(
          color: isDark ? const Color(0xFF1B232D) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    child: Icon(b.icon, color: brandColor, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              b.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.verified_rounded, size: 15, color: brandColor),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          b.category,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              b.rating,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber.shade700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(Icons.location_on_outlined, size: 13, color: Colors.grey.shade500),
                            const SizedBox(width: 2),
                            Text(
                              b.location,
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandColor.withValues(alpha: 0.15),
                      foregroundColor: brandColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onPressed: () {},
                    child: const Text('Visit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.separated(
      padding: getHomeResponsivePadding(context),
      itemCount: _brands.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final brand = _brands[index];
        return Material(
          color: isDark ? const Color(0xFF1B232D) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    child: Icon(brand.icon, color: brandColor, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              brand.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.verified_rounded, size: 16, color: brandColor),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          brand.tag,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          brand.followers,
                          style: TextStyle(fontSize: 11, color: brandColor, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: brandColor,
                      side: BorderSide(color: brandColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    onPressed: () {},
                    child: const Text('Follow', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
