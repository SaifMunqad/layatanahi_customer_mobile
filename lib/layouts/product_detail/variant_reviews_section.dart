import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';

/// Customer review list displayed on [VariantDetails] pages.
class VariantReviewsSection extends StatelessWidget {
  /// Loaded variant details payload.
  final VariantDetails details;

  /// Whether dark mode is active.
  final bool isDark;

  /// Creates a [VariantReviewsSection].
  const VariantReviewsSection({
    super.key,
    required this.details,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Customer Reviews',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              '${details.reviews.totalReviews} reviews',
              style: TextStyle(fontSize: 12, color: subtextColor),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...details.reviews.reviews.take(5).map((review) {
          final author =
              review['author_name']?.toString() ??
              review['user_name']?.toString() ??
              'Customer';
          final comment =
              review['review']?.toString() ??
              review['comment']?.toString() ??
              '';
          final rating = review['rating'] is num
              ? (review['rating'] as num).toInt()
              : 5;
          final date = review['created_at']?.toString() ?? '';
          final formattedDate = date.trim().isNotEmpty
              ? AppDateFormatter.formatDateTime(
                  date,
                  locale: Localizations.maybeLocaleOf(context),
                  includeTime: false,
                )
              : 'Recent';

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        formattedDate,
                        style: TextStyle(fontSize: 10.5, color: subtextColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(
                      5,
                      (index) => Icon(
                        index < rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 14,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                  if (comment.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      comment,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: subtextColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
