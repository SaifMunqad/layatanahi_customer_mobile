import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/map_location_picker_page.dart';
import 'package:layatanahi_mobile/layouts/shipment/shipment_api_helpers.dart';
import 'package:layatanahi_mobile/layouts/shipment/shipment_map_pin_tile.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Opens a modal bottom sheet for creating or editing a [ShipmentAddress].
Future<void> showShipmentAddressFormSheet(
  BuildContext context, {
  ShipmentAddress? existing,
  required List<Map<String, dynamic>> cities,
  required Color brandColor,
  required Future<void> Function() onSaved,
}) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isEditing = existing != null;

  final addressController = TextEditingController(
    text: existing?.streetAddress ?? '',
  );
  final notesController = TextEditingController(
    text: existing?.deliveryNotes ?? '',
  );

  var selectedCityId = existing?.customerCityId;
  if (selectedCityId == null ||
      !cities.any(
        (city) => int.tryParse(city['id']?.toString() ?? '') == selectedCityId,
      )) {
    selectedCityId = int.tryParse(cities.first['id']?.toString() ?? '');
  }

  var isDefault = existing?.isDefault ?? false;
  var selectedLatitude = (existing != null && existing.hasCoordinates)
      ? existing.latitude
      : null;
  var selectedLongitude = (existing != null && existing.hasCoordinates)
      ? existing.longitude
      : null;
  var isSaving = false;

  final formKey = GlobalKey<FormState>();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? const Color(0xFF1B232D) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (modalContext, setModalState) {
          final bottomInset = MediaQuery.of(modalContext).viewInsets.bottom;
          final selectedCity = cities.firstWhere(
            (c) => int.tryParse(c['id']?.toString() ?? '') == selectedCityId,
            orElse: () => {},
          );
          final selectedCityName = selectedCity.isNotEmpty
              ? shipmentCityDisplayName(selectedCity)
              : null;
          final selectedCityCode = selectedCity['code']?.toString();
          final hasCoords =
              selectedLatitude != null && selectedLongitude != null;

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
                          color: isDark
                              ? Colors.grey.shade700
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isEditing
                          ? 'Edit Shipment Address'
                          : 'Add New Shipment Address',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: selectedCityId,
                      decoration: InputDecoration(
                        labelText: 'City *',
                        prefixIcon: const Icon(Icons.location_city_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: cities
                          .map((city) {
                            final id = int.tryParse(
                              city['id']?.toString() ?? '',
                            );
                            final cityName = shipmentCityDisplayName(city);
                            if (id == null || cityName.isEmpty) return null;
                            return DropdownMenuItem(
                              value: id,
                              child: Text(cityName),
                            );
                          })
                          .whereType<DropdownMenuItem<int>>()
                          .toList(),
                      onChanged: (value) =>
                          setModalState(() => selectedCityId = value),
                      validator: (value) =>
                          value == null ? 'Select a city' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: addressController,
                      maxLength: 255,
                      decoration: InputDecoration(
                        labelText: 'Street Address & District *',
                        hintText: 'e.g., Street 4, Kart-e-Char, District 3',
                        helperText:
                            'Primary street address, district, neighborhood, or building name',
                        prefixIcon: const Icon(Icons.home_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Enter delivery address';
                        }
                        if (val.trim().length > 255) {
                          return 'Address cannot exceed 255 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesController,
                      maxLines: 2,
                      maxLength: 500,
                      decoration: InputDecoration(
                        labelText: 'Delivery Instructions (Optional)',
                        hintText: 'e.g., Gate is black, call when arriving',
                        helperText:
                            'Special delivery notes or landmarks (max 500 characters)',
                        prefixIcon: const Icon(Icons.notes_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (val) {
                        if (val != null && val.trim().length > 500) {
                          return 'Instructions cannot exceed 500 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    ShipmentMapPinTile(
                      brandColor: brandColor,
                      isDark: isDark,
                      hasCoords: hasCoords,
                      onClear: () => setModalState(() {
                        selectedLatitude = null;
                        selectedLongitude = null;
                      }),
                      onPickOnMap: () async {
                        final picked = await MapLocationPickerPage.open(
                          modalContext,
                          initialLatitude: selectedLatitude,
                          initialLongitude: selectedLongitude,
                          cityName: selectedCityName,
                          cityCode: selectedCityCode,
                          brandColor: brandColor,
                        );
                        if (picked != null) {
                          setModalState(() {
                            selectedLatitude = picked.latitude;
                            selectedLongitude = picked.longitude;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Set as default delivery address',
                        style: TextStyle(fontSize: 14),
                      ),
                      value: isDefault,
                      activeThumbColor: brandColor,
                      onChanged: (val) => setModalState(() => isDefault = val),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                if (!(formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                final payload = buildShipmentAddressPayload(
                                  existing: existing,
                                  selectedCityId: selectedCityId,
                                  addressOne: addressController.text.trim(),
                                  instructions: notesController.text.trim(),
                                  latitude: selectedLatitude,
                                  longitude: selectedLongitude,
                                  isDefault: isDefault,
                                );
                                if (isEditing && payload.isEmpty) {
                                  if (ctx.mounted) Navigator.of(ctx).pop();
                                  return;
                                }

                                setModalState(() => isSaving = true);
                                final response = isEditing
                                    ? await ApiService.instance.put(
                                        '$shipmentInfoEndpoint/${existing.id}',
                                        body: payload,
                                      )
                                    : await ApiService.instance.post(
                                        shipmentInfoEndpoint,
                                        body: payload,
                                      );
                                if (!modalContext.mounted) return;
                                setModalState(() => isSaving = false);
                                if (!response.isSuccess) {
                                  AppToast.error(
                                    response.message ??
                                        'Could not save shipment address.',
                                  );
                                  return;
                                }
                                if (!ctx.mounted) return;
                                Navigator.of(ctx).pop();
                                AppToast.success(
                                  response.message ??
                                      'Shipping address saved successfully.',
                                );
                                await onSaved();
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: brandColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
