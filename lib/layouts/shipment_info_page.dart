import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Dedicated Shipment / Delivery Info page layout.
///
/// Features:
/// - Displays saved shipment addresses with recipient name, phone, district & street.
/// - Allows adding new delivery addresses with full validation & label choices.
/// - Allows deleting existing addresses with a clear confirmation dialog.
/// - Allows setting an address as the default shipping location.
/// - Fully responsive across mobile phones, tablets, and wide landscape viewports.
class ShipmentInfoPage extends StatefulWidget {
  final Color brandColor;

  const ShipmentInfoPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<ShipmentInfoPage> createState() => _ShipmentInfoPageState();
}

class _ShipmentInfoPageState extends State<ShipmentInfoPage> {
  void _openAddressForm([ShipmentAddress? existing]) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = existing != null;

    final nameController = TextEditingController(text: existing?.recipientName ?? '');
    final phoneController = TextEditingController(text: existing?.phoneNumber ?? '');
    final cityController = TextEditingController(text: existing?.city ?? 'Kabul');
    final districtController = TextEditingController(text: existing?.district ?? '');
    final streetController = TextEditingController(text: existing?.streetAddress ?? '');
    final notesController = TextEditingController(text: existing?.deliveryNotes ?? '');
    String selectedLabel = existing?.label ?? 'Home';
    bool isDefault = existing?.isDefault ?? false;

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isEditing ? 'Edit Shipment Address' : 'Add New Shipment Address',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      // Recipient Name
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'Recipient Full Name *',
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Enter recipient name' : null,
                      ),
                      const SizedBox(height: 12),

                      // Phone Number
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Contact Phone Number *',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Enter contact phone' : null,
                      ),
                      const SizedBox(height: 12),

                      // City and District Row
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: cityController,
                              decoration: InputDecoration(
                                labelText: 'City *',
                                prefixIcon: const Icon(Icons.location_city_rounded),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              validator: (val) =>
                                  val == null || val.trim().isEmpty ? 'Enter city' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: districtController,
                              decoration: InputDecoration(
                                labelText: 'District / Area *',
                                prefixIcon: const Icon(Icons.map_outlined),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              validator: (val) =>
                                  val == null || val.trim().isEmpty ? 'Enter district' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Street Address
                      TextFormField(
                        controller: streetController,
                        decoration: InputDecoration(
                          labelText: 'Street Address & House / Building *',
                          prefixIcon: const Icon(Icons.home_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Enter street address' : null,
                      ),
                      const SizedBox(height: 12),

                      // Delivery Instructions
                      TextFormField(
                        controller: notesController,
                        decoration: InputDecoration(
                          labelText: 'Delivery Instructions (Optional)',
                          prefixIcon: const Icon(Icons.notes_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Address Label Choice Chips (Home, Office, Other)
                      Row(
                        children: ['Home', 'Office', 'Other'].map((label) {
                          final isSelected = selectedLabel == label;
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8.0),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: isSelected,
                              showCheckmark: false,
                              shape: const StadiumBorder(),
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
                              onSelected: (_) => setModalState(() => selectedLabel = label),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),

                      // Default Address Switch
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Set as default delivery address', style: TextStyle(fontSize: 14)),
                        value: isDefault,
                        activeThumbColor: widget.brandColor,
                        onChanged: (val) => setModalState(() => isDefault = val),
                      ),
                      const SizedBox(height: 16),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            if (formKey.currentState?.validate() ?? false) {
                              final newAddress = ShipmentAddress(
                                id: existing?.id ?? 'addr-${DateTime.now().millisecondsSinceEpoch}',
                                recipientName: nameController.text.trim(),
                                phoneNumber: phoneController.text.trim(),
                                city: cityController.text.trim(),
                                district: districtController.text.trim(),
                                streetAddress: streetController.text.trim(),
                                deliveryNotes: notesController.text.trim().isNotEmpty
                                    ? notesController.text.trim()
                                    : null,
                                label: selectedLabel,
                                isDefault: isDefault,
                              );

                              if (isEditing) {
                                AppController.instance.updateShipmentAddress(newAddress);
                                AppToast.success('Address updated successfully');
                              } else {
                                AppController.instance.addShipmentAddress(newAddress);
                                AppToast.success('New address added');
                              }

                              Navigator.of(ctx).pop();
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: widget.brandColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            isEditing ? 'Save Changes' : 'Add Address',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteAddress(ShipmentAddress address) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Delete Address'),
          content: Text(
            'Are you sure you want to delete the delivery address for "${address.recipientName}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                AppController.instance.deleteShipmentAddress(address.id);
                Navigator.of(ctx).pop();
                AppToast.info('Address removed');
              },
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final addresses = AppController.instance.shipmentAddresses;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
              tooltip: l10n?.back ?? 'Back',
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              l10n?.shipmentInfo ?? 'Shipment Info',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            centerTitle: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.add_location_alt_outlined),
                tooltip: 'Add Address',
                onPressed: () => _openAddressForm(),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Page Header
                AppPageHeader(
                  title: l10n?.shipmentInfo ?? 'Shipment Info',
                  subtitle: 'Manage your verified delivery locations, recipient contacts & defaults',
                  brandColor: widget.brandColor,
                  padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 8.0),
                  actions: [
                    TextButton.icon(
                      onPressed: () => _openAddressForm(),
                      icon: Icon(Icons.add_rounded, size: 18, color: widget.brandColor),
                      label: Text(
                        'Add',
                        style: TextStyle(
                          color: widget.brandColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),

                // Address list / Responsive Grid
                Expanded(
                  child: addresses.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.location_off_outlined, size: 56, color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                const Text(
                                  'No saved shipment addresses',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Add your home or office address to enable fast branch delivery.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: () => _openAddressForm(),
                                  icon: const Icon(Icons.add_location_alt_outlined),
                                  label: const Text('Add Address'),
                                  style: FilledButton.styleFrom(backgroundColor: widget.brandColor),
                                ),
                              ],
                            ),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final isTablet = AppResponsive.isTablet(context);
                            final isLandscape = AppResponsive.isLandscape(context);
                            final useTwoColumns = isTablet || (isLandscape && constraints.maxWidth > 700);

                            if (useTwoColumns) {
                              return GridView.builder(
                                padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 20.0),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  mainAxisExtent: 270,
                                ),
                                itemCount: addresses.length,
                                itemBuilder: (context, index) {
                                  return _AddressCard(
                                    address: addresses[index],
                                    brandColor: widget.brandColor,
                                    isDark: isDark,
                                    onEdit: () => _openAddressForm(addresses[index]),
                                    onDelete: () => _confirmDeleteAddress(addresses[index]),
                                    onSetDefault: () =>
                                        AppController.instance.setDefaultShipmentAddress(addresses[index].id),
                                  );
                                },
                              );
                            }

                            return ListView.separated(
                              padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 20.0),
                              itemCount: addresses.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                return _AddressCard(
                                  address: addresses[index],
                                  brandColor: widget.brandColor,
                                  isDark: isDark,
                                  onEdit: () => _openAddressForm(addresses[index]),
                                  onDelete: () => _confirmDeleteAddress(addresses[index]),
                                  onSetDefault: () =>
                                      AppController.instance.setDefaultShipmentAddress(addresses[index].id),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AddressCard extends StatelessWidget {
  final ShipmentAddress address;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  const _AddressCard({
    required this.address,
    required this.brandColor,
    required this.isDark,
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

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorder, width: address.isDefault ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Label badge + Default badge + Delete button
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: brandColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        address.label == 'Office'
                            ? Icons.business_rounded
                            : Icons.home_rounded,
                        size: 13,
                        color: brandColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        address.label,
                        style: TextStyle(
                          color: brandColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (address.isDefault) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  tooltip: 'Edit Address',
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                  tooltip: 'Delete Address',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Recipient & Phone
            Text(
              address.recipientName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              address.phoneNumber,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 6),

            // Street & District
            Text(
              '${address.streetAddress}, ${address.district}, ${address.city}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (address.deliveryNotes != null) ...[
              const SizedBox(height: 4),
              Text(
                'Note: ${address.deliveryNotes!}',
                style: TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),

            // Action row if not default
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
