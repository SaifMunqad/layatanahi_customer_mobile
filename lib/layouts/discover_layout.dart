import 'package:flutter/material.dart';

/// Independent Discover Page Layout.
///
/// Provides topic discovery, visual category chips, and content search.
class DiscoverLayout extends StatefulWidget {
  final Color brandColor;

  const DiscoverLayout({
    super.key,
    this.brandColor = Colors.cyan,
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final hPadding = (isLandscape && screenWidth > 1200) ? (screenWidth - 1200) / 2 : 20.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 20.0),
          children: [
            Text(
              'Discover',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: widget.brandColor,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Explore trending products, topics, and verified stores',
              style: TextStyle(
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),

            // Search Bar
            SearchBar(
              hintText: 'Search products, businesses or brands...',
              leading: Icon(Icons.search, color: widget.brandColor),
              elevation: const WidgetStatePropertyAll(1),
              backgroundColor: WidgetStatePropertyAll(
                isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 20),

            // Category Chips
            Text(
              'Popular Topics',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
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

            // Discover Featured Cards
            _DiscoverCard(
              title: 'Top Rated Tech Deals',
              subtitle: 'Exclusive discounts on verified hardware & gadgets',
              icon: Icons.bolt_rounded,
              brandColor: widget.brandColor,
              tag: 'FEATURED',
              isDark: isDark,
            ),
            const SizedBox(height: 14),
            _DiscoverCard(
              title: 'Verified Local Businesses',
              subtitle: 'Discover top merchants and trusted suppliers in Kabul',
              icon: Icons.storefront_rounded,
              brandColor: widget.brandColor,
              tag: 'TOP STORES',
              isDark: isDark,
            ),
            const SizedBox(height: 14),
            _DiscoverCard(
              title: 'Trending Brand Collections',
              subtitle: 'Official stores and certified authentic brand outlets',
              icon: Icons.verified_rounded,
              brandColor: widget.brandColor,
              tag: 'AUTHENTIC',
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color brandColor;
  final String tag;
  final bool isDark;

  const _DiscoverCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.brandColor,
    required this.tag,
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
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: brandColor.withValues(alpha: 0.15),
                child: Icon(icon, color: brandColor, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: brandColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: brandColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
