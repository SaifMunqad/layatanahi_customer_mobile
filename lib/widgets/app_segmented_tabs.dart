import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// Item descriptor for [AppSegmentedTabs].
class SegmentItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const SegmentItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// A reusable segmented pill tab-switcher component.
///
/// Used for switching modes/tabs smoothly, such as:
/// - Theme Mode (Light / System / Dark) in Settings
/// - Auth Mode (Sign In / Register) in Auth Dialog
///
/// Features:
/// - Smooth animated background selection pill with brand Cyan accent
/// - Soft shadow glow on active tab
/// - Supports both icon + text and text-only segments
/// - Full light / dark mode support with rounded anti-alias clipping
class AppSegmentedTabs<T> extends StatelessWidget {
  final List<SegmentItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final Color brandColor;

  const AppSegmentedTabs({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.brandColor = Colors.cyan,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B232D) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.value == selectedValue;

          return Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onSelected(item.value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? brandColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: brandColor.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.icon != null) ...[
                        Icon(
                          item.icon,
                          size: 18,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.label,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Preview for AppSegmentedTabs
// ---------------------------------------------------------------------------
@Preview(name: 'Segmented Tabs Preview')
Widget previewAppSegmentedTabs() {
  return MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.cyan, useMaterial3: true),
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: AppSegmentedTabs<String>(
            items: const [
              SegmentItem(value: 'signin', label: 'Sign In'),
              SegmentItem(value: 'register', label: 'Register'),
            ],
            selectedValue: 'signin',
            onSelected: (_) {},
          ),
        ),
      ),
    ),
  );
}
