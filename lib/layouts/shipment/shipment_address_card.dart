import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';

/// Empty-state card displayed on `ShipmentInfoPage` when no addresses exist.
class ShipmentEmptyState extends StatelessWidget {
  /// Optional error or sign-in message explaining why the list is empty.
  final String? loadError;

  /// Accent color for the Add Address button.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Callback invoked when tapping Add Address.
  final VoidCallback onAddAddress;

  /// Creates a [ShipmentEmptyState].
  const ShipmentEmptyState({
    super.key,
    required this.loadError,
    required this.brandColor,
    required this.isDark,
    required this.onAddAddress,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.45,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_off_outlined,
                    size: 56,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    loadError ?? 'No saved shipment addresses',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add your home or office address to enable fast branch delivery.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onAddAddress,
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: const Text('Add Address'),
                    style: FilledButton.styleFrom(backgroundColor: brandColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Card rendering a saved [ShipmentAddress] with city badge, map indicator,
/// edit/delete icons, delivery instructions, and default toggle.
class ShipmentAddressCard extends StatelessWidget {
  /// Saved delivery address displayed by this card.
  final ShipmentAddress address;

  /// Accent color for badges and default highlight border.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Whether to stretch vertically inside a fixed-height grid cell.
  final bool expandHeight;

  /// Callback invoked when tapping Edit.
  final VoidCallback onEdit;

  /// Callback invoked when tapping Delete.
  final VoidCallback onDelete;

  /// Callback invoked when tapping Set as Default.
  final VoidCallback onSetDefault;

  /// Creates a [ShipmentAddressCard].
  const ShipmentAddressCard({
    super.key,
    required this.address,
    required this.brandColor,
    required this.isDark,
    this.expandHeight = true,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDefault,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final cardBorder = address.isDefault
        ? brandColor.withValues(alpha: 0.5)
        : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade200);
    final displayCity = address.city.isNotEmpty ? address.city : 'City';

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorder, width: address.isDefault ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: expandHeight ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: brandColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_city_rounded,
                          size: 13,
                          color: brandColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            displayCity,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: brandColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (address.isDefault) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'DEFAULT',
                      style: TextStyle(
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
                if (address.hasCoordinates) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: 'Pinned on Google Maps',
                    child: Icon(
                      Icons.pin_drop_outlined,
                      size: 15,
                      color: brandColor,
                    ),
                  ),
                ],
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  tooltip: 'Edit Address',
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: Colors.redAccent,
                  ),
                  tooltip: 'Delete Address',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (address.recipientName.isNotEmpty) ...[
              Text(
                address.recipientName,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(
              address.streetAddress.isNotEmpty
                  ? address.streetAddress
                  : 'Address #${address.id}',
              style: TextStyle(
                fontWeight: address.recipientName.isEmpty
                    ? FontWeight.bold
                    : FontWeight.normal,
                fontSize: address.recipientName.isEmpty ? 14 : 12,
                color: address.recipientName.isEmpty
                    ? (isDark ? Colors.white : const Color(0xFF1E293B))
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (address.deliveryNotes != null &&
                address.deliveryNotes!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.notes_rounded,
                    size: 13,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      address.deliveryNotes!,
                      style: TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            if (expandHeight)
              const Spacer()
            else if (!address.isDefault)
              const SizedBox(height: 4),
            if (!address.isDefault)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: onSetDefault,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    'Set as Default',
                    style: TextStyle(
                      color: brandColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
