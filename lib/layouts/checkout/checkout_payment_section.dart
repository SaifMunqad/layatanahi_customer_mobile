import 'package:flutter/material.dart';

/// Payment method selector card offering COD and HesabPay options.
class CheckoutPaymentMethodSection extends StatelessWidget {
  /// Currently selected payment method ID (`1` COD, `2` HesabPay).
  final int selectedMethodId;

  /// Accent color for selected borders and icons.
  final Color brandColor;

  /// Card background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Primary text color.
  final Color textPrimary;

  /// Secondary text color.
  final Color textSecondary;

  /// Callback invoked when selecting a payment method ID.
  final ValueChanged<int> onSelectMethod;

  /// Creates a [CheckoutPaymentMethodSection].
  const CheckoutPaymentMethodSection({
    super.key,
    required this.selectedMethodId,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onSelectMethod,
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
      child: RadioGroup<int>(
        groupValue: selectedMethodId,
        onChanged: (val) {
          if (val != null) onSelectMethod(val);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.payment_outlined, size: 20, color: brandColor),
                const SizedBox(width: 8),
                Text(
                  'Payment Method',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PaymentMethodTile(
              id: 1,
              title: 'Cash on Delivery (COD)',
              subtitle: 'Pay when products arrive at your doorstep',
              icon: Icons.local_shipping_outlined,
              isSelected: selectedMethodId == 1,
              brandColor: brandColor,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              onTap: () => onSelectMethod(1),
            ),
            const SizedBox(height: 8),
            _PaymentMethodTile(
              id: 2,
              title: 'HesabPay',
              subtitle: 'Pay securely via HesabPay digital wallet',
              icon: Icons.account_balance_wallet_outlined,
              isSelected: selectedMethodId == 2,
              brandColor: brandColor,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              onTap: () => onSelectMethod(2),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final int id;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final Color brandColor;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.brandColor,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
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
            Radio<int>(value: id, activeColor: brandColor),
            Icon(icon, color: isSelected ? brandColor : textSecondary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
