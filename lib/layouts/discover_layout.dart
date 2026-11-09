import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';

/// Independent Discover Page Layout.
///
/// Provides topic discovery, visual category chips, content search,
/// and quick access to cart.
class DiscoverLayout extends StatefulWidget {
  final Color brandColor;

  final FocusNode? searchFocusNode;

  const DiscoverLayout({
    super.key,
    this.brandColor = Colors.cyan,
    this.searchFocusNode,
  });

  @override
  State<DiscoverLayout> createState() => _DiscoverLayoutState();
}

class _DiscoverLayoutState extends State<DiscoverLayout> {
  String _selectedCategory = 'Trending';

  final List<String> _categories = const [
    'Trending',
    'Technology',
    'Design',
    'Business',
    'Community',
    'Lifestyle',
  ];

  String _getCategoryName(String key, AppLocalizations? l10n) {
    switch (key) {
      case 'Trending':
        return l10n?.topicTrending ?? 'Trending';
      case 'Technology':
        return l10n?.topicTechnology ?? 'Technology';
      case 'Design':
        return l10n?.topicDesign ?? 'Design';
      case 'Business':
        return l10n?.topicBusiness ?? 'Business';
      case 'Community':
        return l10n?.topicCommunity ?? 'Community';
      case 'Lifestyle':
        return l10n?.topicLifestyle ?? 'Lifestyle';
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ScrollToHideListener(
        onVisibilityChanged: (_) {},
        child: SafeArea(
          child: ListView(
            padding: AppResponsive.padding(context, vertical: 20.0, defaultHorizontal: 20.0),
            children: [
              Text(
                l10n?.discoverTitle ?? 'Discover',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: widget.brandColor,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n?.discoverSubtitle ??
                    'Explore trending products, topics, and verified stores',
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),

              // Search Bar
              SearchBar(
                focusNode: widget.searchFocusNode,
                hintText: l10n?.searchDiscoverHint ??
                    'Search products, businesses or brands...',
                leading: Icon(Icons.search, color: widget.brandColor),
                elevation: const WidgetStatePropertyAll(1),
                backgroundColor: WidgetStatePropertyAll(
                  isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
                ),
              ),
              const SizedBox(height: 20),

              // Category Chips Header
              SectionHeader(
                title: l10n?.popularTopics ?? 'Popular Topics',
                padding: const EdgeInsets.only(bottom: 12),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  return ChoiceChip(
                    label: Text(_getCategoryName(category, l10n)),
                    selected: isSelected,
                    selectedColor: widget.brandColor.withValues(alpha: 0.18),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? widget.brandColor
                          : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? widget.brandColor
                          : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCategory = category);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // Discover Featured Cards using AppEntityTile
              AppEntityTile(
                badge: l10n?.tagFeatured ?? 'FEATURED',
                title: l10n?.topRatedTechDeals ?? 'Top Rated Tech Deals',
                subtitle: l10n?.topRatedTechDealsSubtitle ??
                    'Exclusive discounts on verified hardware & gadgets',
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                  child: Icon(Icons.bolt_rounded, color: widget.brandColor, size: 26),
                ),
                brandColor: widget.brandColor,
                trailing: Icon(
                  isRtl ? Icons.chevron_left : Icons.chevron_right,
                  color: Colors.grey,
                ),
                onTap: () {},
              ),
              const SizedBox(height: 14),
              AppEntityTile(
                badge: l10n?.tagTopStores ?? 'TOP STORES',
                title: l10n?.verifiedLocalBusinesses ?? 'Verified Local Businesses',
                subtitle: l10n?.verifiedLocalBusinessesSubtitle ??
                    'Discover top merchants and trusted suppliers in Kabul',
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                  child: Icon(Icons.storefront_rounded, color: widget.brandColor, size: 26),
                ),
                brandColor: widget.brandColor,
                trailing: Icon(
                  isRtl ? Icons.chevron_left : Icons.chevron_right,
                  color: Colors.grey,
                ),
                onTap: () {},
              ),
              const SizedBox(height: 14),
              AppEntityTile(
                badge: l10n?.tagAuthentic ?? 'AUTHENTIC',
                title: l10n?.trendingBrandCollections ?? 'Trending Brand Collections',
                subtitle: l10n?.trendingBrandCollectionsSubtitle ??
                    'Official stores and certified authentic brand outlets',
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                  child: Icon(Icons.verified_rounded, color: widget.brandColor, size: 26),
                ),
                brandColor: widget.brandColor,
                trailing: Icon(
                  isRtl ? Icons.chevron_left : Icons.chevron_right,
                  color: Colors.grey,
                ),
                onTap: () {},
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
