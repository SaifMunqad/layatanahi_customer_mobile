import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';

/// Empty cart placeholder shown when entering Checkout with no cart items.
class CheckoutEmptyCartView extends StatelessWidget {
  /// Accent color for the explore button.
  final Color brandColor;

  /// Primary text color.
  final Color textPrimary;

  /// Secondary text color.
  final Color textSecondary;

  /// Callback invoked when tapping Explore Products.
  final VoidCallback onExplore;

  /// Creates a [CheckoutEmptyCartView].
  const CheckoutEmptyCartView({
    super.key,
    required this.brandColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 72, color: textSecondary),
            const SizedBox(height: 16),
            Text(
              'Your Cart is Empty',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add items from catalog before proceeding to checkout.',
              textAlign: TextAlign.center,
              style: TextStyle(color: textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brandColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onExplore,
              child: const Text('Explore Products'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Delivery address picker section showing saved customer addresses.
class CheckoutAddressSection extends StatelessWidget {
  /// Saved shipment addresses to render.
  final List<ShipmentAddress> addresses;

  /// Currently selected address identifier.
  final String? selectedAddressId;

  /// Accent color for selection states and action links.
  final Color brandColor;

  /// Card surface color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Primary text color.
  final Color textPrimary;

  /// Secondary text color.
  final Color textSecondary;

  /// Callback invoked when choosing an address ID.
  final ValueChanged<String?> onSelectAddress;

  /// Callback invoked when tapping Add New.
  final VoidCallback onAddAddress;

  /// Creates a [CheckoutAddressSection].
  const CheckoutAddressSection({
    super.key,
    required this.addresses,
    required this.selectedAddressId,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onSelectAddress,
    required this.onAddAddress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 20, color: brandColor),
                  const SizedBox(width: 8),
                  Text(
                    'Delivery Address',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Add New',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(foregroundColor: brandColor),
                onPressed: onAddAddress,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (addresses.isEmpty)
            InkWell(
              onTap: onAddAddress,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: brandColor.withValues(alpha: 0.4)),
                  borderRadius: BorderRadius.circular(12),
                  color: brandColor.withValues(alpha: 0.05),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_location_alt_outlined, color: brandColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No address saved. Tap to add delivery address.',
                        style: TextStyle(
                          fontSize: 13,
                          color: textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            RadioGroup<String>(
              groupValue: selectedAddressId,
              onChanged: onSelectAddress,
              child: Column(
                children: addresses.map((addr) {
                  final isSelected = selectedAddressId == addr.id;
                  return InkWell(
                    onTap: () => onSelectAddress(addr.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? brandColor.withValues(alpha: 0.08)
                            : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? brandColor : borderColor,
                          width: isSelected ? 1.5 : 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Radio<String>(
                            value: addr.id,
                            activeColor: brandColor,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      addr.recipientName,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: textPrimary,
                                      ),
                                    ),
                                    if (addr.isDefault) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: brandColor.withValues(
                                            alpha: 0.15,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          'Default',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: brandColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${addr.streetAddress}, ${addr.city}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondary,
                                  ),
                                ),
                                if (addr.phoneNumber.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    addr.phoneNumber,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
