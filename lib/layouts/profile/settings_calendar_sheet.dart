import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Shows a modal bottom sheet allowing the user to pick the calendar system
/// (Gregorian, Solar Hijri, or Lunar Hijri) with live formatted previews.
void showCalendarPickerSheet(
  BuildContext context, {
  required Locale currentLocale,
  required Color brandColor,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final now = DateTime.now();

  showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      color: brandColor,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        currentLocale.languageCode == 'fa'
                            ? 'انتخاب تقویم'
                            : (currentLocale.languageCode == 'ps'
                                ? 'د کلیز ټاکنه'
                                : 'Select Calendar System'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  currentLocale.languageCode == 'fa'
                      ? 'تاریخ‌ها، سفارش‌ها و نشست‌ها طبق تقویم مورد نظر شما نمایش داده می‌شوند.'
                      : (currentLocale.languageCode == 'ps'
                          ? 'نیټې، سپارښتنې او ناستې به ستاسو د خوښې کلیز سره سم وښودل شي.'
                          : 'Dates, orders, and sessions will be formatted according to your preferred calendar.'),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 16),
                ...AppCalendarType.values.map((type) {
                  final isSelected =
                      AppController.instance.calendarType == type;
                  final preview = AppDateFormatter.getCalendarPreview(
                    type,
                    now,
                    currentLocale,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        AppController.instance.setCalendarType(type);
                        Navigator.of(ctx).pop();
                        AppToast.info(
                          currentLocale.languageCode == 'fa'
                              ? 'تقویم به ${type.label(currentLocale)} تنظیم شد.'
                              : (currentLocale.languageCode == 'ps'
                                  ? 'کلیز ${type.label(currentLocale)} ته وټاکل شو.'
                                  : 'Calendar set to ${type.label(currentLocale)}.'),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? brandColor.withValues(alpha: 0.12)
                              : (isDark
                                  ? const Color(0xFF1E293B)
                                  : Colors.grey.shade50),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? brandColor
                                : (isDark
                                    ? const Color(0xFF334155)
                                    : Colors.grey.shade300),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: isSelected
                                  ? brandColor
                                  : (isDark
                                      ? Colors.grey.shade600
                                      : Colors.grey.shade400),
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    type.label(currentLocale),
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w600,
                                      fontSize: 14,
                                      color: isSelected ? brandColor : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    type.subtitle(currentLocale),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: isDark
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: brandColor.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Preview: $preview',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: brandColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.verified_rounded,
                                color: Colors.green,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      );
    },
  );
}
