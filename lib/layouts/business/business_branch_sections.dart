import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/business_logo_avatar.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';

/// Header card showing branch identity, open status pill, and copyable address.
class BranchHeaderCard extends StatelessWidget {
  /// Parent business item.
  final BusinessItem business;

  /// Specific branch being viewed.
  final BusinessBranch branch;

  /// Primary brand accent color.
  final Color brandColor;

  /// Card background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Callback to copy the branch street address.
  final VoidCallback onCopyAddress;

  /// Creates a [BranchHeaderCard].
  const BranchHeaderCard({
    super.key,
    required this.business,
    required this.branch,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
    required this.onCopyAddress,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      color: cardBg,
      borderColor: borderColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BusinessLogoAvatar(
                business: business,
                brandColor: brandColor,
                radius: 26,
                iconSize: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      branch.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          business.name,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                        if (business.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            color: Colors.green,
                            size: 15,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      branch.isOpenNow
                          ? (l10n?.openNow ?? 'Open Now')
                          : (l10n?.closed ?? 'Closed'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF222B38) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on_outlined, size: 18, color: brandColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    branch.address,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color:
                          isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n?.copyAddress ?? 'Copy Address',
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: onCopyAddress,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card summarizing branch operating hours and Friday emergency availability.
class BranchWorkingHoursCard extends StatelessWidget {
  /// Branch whose hours are shown.
  final BusinessBranch branch;

  /// Primary brand accent color.
  final Color brandColor;

  /// Card background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Creates a [BranchWorkingHoursCard].
  const BranchWorkingHoursCard({
    super.key,
    required this.branch,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      color: cardBg,
      borderColor: borderColor,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule_outlined, size: 18, color: brandColor),
              const SizedBox(width: 8),
              Text(
                l10n?.workingHours ?? 'Working Hours',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            branch.workingHours,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Friday: Closed / Available for emergency service',
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card listing verified amenities and services offered by a [BusinessBranch].
class BranchServicesCard extends StatelessWidget {
  /// Branch whose services are listed.
  final BusinessBranch branch;

  /// Primary brand accent color.
  final Color brandColor;

  /// Card background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Creates a [BranchServicesCard].
  const BranchServicesCard({
    super.key,
    required this.branch,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      color: cardBg,
      borderColor: borderColor,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded, size: 18, color: Colors.green),
              const SizedBox(width: 8),
              Text(
                l10n?.servicesAndAmenities ?? 'Services & Amenities',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: branch.services.map((service) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: brandColor.withValues(alpha: 0.20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 14,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      service,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
