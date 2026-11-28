import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Customer review section displaying skeleton placeholders, live reviews, or empty state.
class ProductReviewsSection extends StatelessWidget {
  /// Total review count shown in the header.
  final int reviewsCount;

  /// Live review maps returned by the backend.
  final List<Map<String, dynamic>> liveReviews;

  /// Whether live product details are still being fetched.
  final bool isLoadingLiveDetails;

  /// Whether dark mode is active.
  final bool isDark;

  /// Card background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Secondary text color.
  final Color subtextColor;

  /// Creates a [ProductReviewsSection].
  const ProductReviewsSection({
    super.key,
    required this.reviewsCount,
    required this.liveReviews,
    required this.isLoadingLiveDetails,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.subtextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Customer Reviews',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1B232D),
              ),
            ),
            Text(
              '$reviewsCount reviews',
              style: TextStyle(fontSize: 12, color: subtextColor),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (isLoadingLiveDetails && liveReviews.isEmpty)
          ShimmerLoading(
            child: Column(
              children: List.generate(
                2,
                (_) => Container(
                  margin: const EdgeInsets.only(bottom: 8.0),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SkeletonBox(width: 110, height: 14),
                          SkeletonBox(width: 60, height: 12),
                        ],
                      ),
                      SizedBox(height: 8),
                      SkeletonBox(width: 80, height: 12),
                      SizedBox(height: 8),
                      SkeletonBox(width: double.infinity, height: 12),
                      SizedBox(height: 4),
                      SkeletonBox(width: 200, height: 12),
                    ],
                  ),
                ),
              ),
            ),
          )
        else if (liveReviews.isNotEmpty)
          ...liveReviews.map((rev) {
            final author = rev['author_name']?.toString() ?? 'Customer';
            final comment =
                rev['review']?.toString() ?? rev['comment']?.toString() ?? '';
            final dateStr = rev['created_at']?.toString() ?? '';
            final formattedDate = dateStr.trim().isNotEmpty
                ? AppDateFormatter.formatDateTime(
                    dateStr,
                    locale: Localizations.maybeLocaleOf(context),
                    includeTime: false,
                  )
                : 'Recent';

            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: _ProductReviewCard(
                author: author,
                date: formattedDate,
                comment: comment,
                isDark: isDark,
                borderColor: borderColor,
                cardBg: cardBg,
              ),
            );
          })
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.rate_review_outlined,
                    size: 40,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No customer reviews yet for this product',
                    style: TextStyle(fontSize: 13, color: subtextColor),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ProductReviewCard extends StatelessWidget {
  final String author;
  final String date;
  final String comment;
  final bool isDark;
  final Color borderColor;
  final Color cardBg;

  const _ProductReviewCard({
    required this.author,
    required this.date,
    required this.comment,
    required this.isDark,
    required this.borderColor,
    required this.cardBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: isDark
                    ? const Color(0xFF2C394A)
                    : Colors.grey.shade200,
                child: Text(
                  author.isNotEmpty ? author[0].toUpperCase() : 'U',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B232D),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          size: 11,
                          color: Colors.green,
                        ),
                        SizedBox(width: 3),
                        Text(
                          'Verified Buyer',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                date,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
