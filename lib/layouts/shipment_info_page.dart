import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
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

  const ShipmentInfoPage({super.key, this.brandColor = Colors.cyan});

  @override
  State<ShipmentInfoPage> createState() => _ShipmentInfoPageState();
}

class _ShipmentInfoPageState extends State<ShipmentInfoPage> {
  static const _shipmentEndpoint = '/v1/customer/shipment-info';
  List<Map<String, dynamic>> _cities = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _loadCities();
    await _loadShipmentInfo();
  }

  Future<void> _loadShipmentInfo() async {
    if (!AppController.instance.isLoggedIn) {
      AppController.instance.replaceShipmentAddresses([]);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = 'Sign in to view your shipment addresses.';
        });
      }
      return;
    }
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    final response = await ApiService.instance.get(_shipmentEndpoint);
    if (!mounted) return;
    if (!response.isSuccess) {
      AppLogService.instance.logError(
        'Could not load shipment addresses: ${response.message}',
        tag: 'ShipmentInfo',
        extra: {'endpoint': _shipmentEndpoint, 'status': response.statusCode},
      );
      AppController.instance.replaceShipmentAddresses([]);
      setState(() {
        _isLoading = false;
        _loadError = response.message ?? 'Could not load shipment addresses.';
      });
      return;
    }
    List? rawList;
    if (response.data is List) {
      rawList = response.data as List;
    } else if (response.data is Map) {
      final mapData = response.data as Map;
      if (mapData['data'] is List) {
        rawList = mapData['data'] as List;
      } else if (mapData['data'] is Map && mapData['data']['data'] is List) {
        rawList = mapData['data']['data'] as List;
      } else if (mapData['shipment_info'] is List) {
        rawList = mapData['shipment_info'] as List;
      } else if (mapData['addresses'] is List) {
        rawList = mapData['addresses'] as List;
      }
    }
    final addresses = (rawList != null)
        ? rawList
              .whereType<Map>()
              .map(
                (item) =>
                    ShipmentAddress.fromApi(Map<String, dynamic>.from(item)),
              )
              .map((addr) {
                if (addr.city.isEmpty || addr.city.contains('-')) {
                  final matchedCity = _cities.firstWhere(
                    (c) =>
                        int.tryParse(c['id']?.toString() ?? '') ==
                        addr.customerCityId,
                    orElse: () => {},
                  );
                  final resolvedName = matchedCity['name']?.toString() ??
                      matchedCity['title']?.toString();
                  if (resolvedName != null && resolvedName.isNotEmpty) {
                    return addr.copyWith(city: resolvedName);
                  }
                }
                return addr;
              })
              .toList()
        : <ShipmentAddress>[];
    AppController.instance.replaceShipmentAddresses(addresses);
    setState(() {
      _isLoading = false;
      _loadError = null;
    });
  }

  Future<void> _loadCities() async {
    final response = await ApiService.instance.get('/v1/customer/cities');
    final responseData = response.data;
    List? rawList;
    if (responseData is List) {
      rawList = responseData;
    } else if (responseData is Map) {
      final d = responseData['data'];
      if (d is List) {
        rawList = d;
      } else if (responseData['cities'] is List) {
        rawList = responseData['cities'] as List;
      }
    }
    if (response.isSuccess && rawList is List) {
      _cities = rawList
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (_cities.isEmpty) {
      _cities = [
        {'id': 1, 'name': 'Kabul'},
        {'id': 2, 'name': 'Herat'},
        {'id': 3, 'name': 'Mazar-i-Sharif'},
        {'id': 4, 'name': 'Kandahar'},
        {'id': 5, 'name': 'Jalalabad'},
        {'id': 6, 'name': 'Kunduz'},
      ];
    }
  }

  void _openAddressForm([ShipmentAddress? existing]) async {
    if (!AppController.instance.isLoggedIn) {
      AppToast.error('Sign in to manage shipment addresses.');
      return;
    }
    if (_cities.isEmpty) {
      await _loadCities();
    }
    if (!mounted) return;
    if (_cities.isEmpty) {
      AppToast.error('Could not load available cities. Please try again.');
      return;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = existing != null;

    final addressController = TextEditingController(
      text: existing?.streetAddress ?? '',
    );
    final notesController = TextEditingController(
      text: existing?.deliveryNotes ?? '',
    );
    int? selectedCityId = existing?.customerCityId;
    if (selectedCityId == null ||
        !_cities.any(
          (city) =>
              int.tryParse(city['id']?.toString() ?? '') == selectedCityId,
        )) {
      selectedCityId = _cities.isNotEmpty
          ? (int.tryParse(_cities.first['id']?.toString() ?? '') ?? 1)
          : null;
    }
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

                      // City Dropdown
                      DropdownButtonFormField<int>(
                        initialValue: selectedCityId,
                        decoration: InputDecoration(
                          labelText: 'City *',
                          prefixIcon: const Icon(Icons.location_city_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _cities
                            .map((city) {
                              final id = int.tryParse(
                                city['id']?.toString() ?? '',
                              );
                              final cityName =
                                  city['name']?.toString() ??
                                  city['title']?.toString() ??
                                  city['name_en']?.toString() ??
                                  '';
                              if (id == null) return null;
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

                      // Street Address & District (address_one)
                      TextFormField(
                        controller: addressController,
                        maxLength: 255,
                        decoration: InputDecoration(
                          labelText: 'Street Address & District *',
                          hintText: 'e.g., Street 4, Kart-e-Char, District 3',
                          helperText: 'Primary street address, district, neighborhood, or building name',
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

                      // Delivery Instructions (delivery_instructions)
                      TextFormField(
                        controller: notesController,
                        maxLines: 2,
                        maxLength: 500,
                        decoration: InputDecoration(
                          labelText: 'Delivery Instructions (Optional)',
                          hintText: 'e.g., Gate is black, call when arriving',
                          helperText: 'Special delivery notes or landmarks (max 500 characters)',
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
                      const SizedBox(height: 14),

                      // Default Address Switch
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Set as default delivery address',
                          style: TextStyle(fontSize: 14),
                        ),
                        value: isDefault,
                        activeThumbColor: widget.brandColor,
                        onChanged: (val) =>
                            setModalState(() => isDefault = val),
                      ),
                      const SizedBox(height: 16),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _isSaving
                              ? null
                              : () async {
                                  if (formKey.currentState?.validate() ??
                                      false) {
                                    setModalState(() => _isSaving = true);
                                    final addressOne = addressController.text.trim();
                                    final instructions = notesController.text.trim();

                                    final payload = <String, dynamic>{
                                      'customer_city_id': ?selectedCityId,
                                      'address_one': addressOne,
                                      if (instructions.isNotEmpty)
                                        'delivery_instructions': instructions
                                      else if (isEditing)
                                        'delivery_instructions': null,
                                      'is_default': isDefault,
                                    };

                                    final response = isEditing
                                        ? await ApiService.instance.put(
                                            '$_shipmentEndpoint/${existing.id}',
                                            body: payload,
                                          )
                                        : await ApiService.instance.post(
                                            _shipmentEndpoint,
                                            body: payload,
                                          );
                                    if (!mounted) return;
                                    setModalState(() => _isSaving = false);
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
                                    await _loadShipmentInfo();
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: widget.brandColor,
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

  void _confirmDeleteAddress(ShipmentAddress address) {
    final addressDesc = address.streetAddress.isNotEmpty
        ? address.streetAddress
        : (address.city.isNotEmpty ? address.city : 'this delivery address');

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete Address'),
          content: Text(
            'Are you sure you want to delete delivery address "$addressDesc"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final response = await ApiService.instance.delete(
                  '$_shipmentEndpoint/${address.id}',
                );
                if (!ctx.mounted) return;
                if (!response.isSuccess) {
                  AppToast.error(
                    response.message ?? 'Could not delete shipment address.',
                  );
                  return;
                }
                Navigator.of(ctx).pop();
                AppToast.info(response.message ?? 'Address removed');
                await _loadShipmentInfo();
              },
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _setDefault(ShipmentAddress address) async {
    var response = await ApiService.instance.post(
      '$_shipmentEndpoint/${address.id}/default',
    );
    if (!response.isSuccess && (response.statusCode == 404 || response.statusCode == 405)) {
      response = await ApiService.instance.put(
        '$_shipmentEndpoint/${address.id}',
        body: {'is_default': true},
      );
    }
    if (!mounted) return;
    if (!response.isSuccess) {
      AppToast.error(response.message ?? 'Could not set the default address.');
      return;
    }
    AppToast.success(response.message ?? 'Default address updated.');
    await _loadShipmentInfo();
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
              icon: Icon(
                isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
              ),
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
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh addresses',
                onPressed: _isLoading ? null : _loadShipmentInfo,
              ),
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
                  subtitle:
                      'Manage your verified delivery locations, recipient contacts & defaults',
                  brandColor: widget.brandColor,
                  padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 8.0),
                  actions: [
                    TextButton.icon(
                      onPressed: () => _openAddressForm(),
                      icon: Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: widget.brandColor,
                      ),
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
                  child: RefreshIndicator(
                    onRefresh: _loadShipmentInfo,
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : addresses.isEmpty
                        ? ListView(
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
                                          _loadError ?? 'No saved shipment addresses',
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
                                          onPressed: () => _openAddressForm(),
                                          icon: const Icon(
                                            Icons.add_location_alt_outlined,
                                          ),
                                          label: const Text('Add Address'),
                                          style: FilledButton.styleFrom(
                                            backgroundColor: widget.brandColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final isTablet = AppResponsive.isTablet(context);
                              final isLandscape = AppResponsive.isLandscape(
                                context,
                              );
                              final useTwoColumns =
                                  isTablet ||
                                  (isLandscape && constraints.maxWidth > 700);

                              if (useTwoColumns) {
                                return GridView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: AppResponsive.padding(
                                    context,
                                    vertical: 12.0,
                                    defaultHorizontal: 20.0,
                                  ),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 14,
                                        mainAxisSpacing: 14,
                                        mainAxisExtent: 195,
                                      ),
                                  itemCount: addresses.length,
                                  itemBuilder: (context, index) {
                                    return _AddressCard(
                                      address: addresses[index],
                                      brandColor: widget.brandColor,
                                      isDark: isDark,
                                      onEdit: () =>
                                          _openAddressForm(addresses[index]),
                                      onDelete: () =>
                                          _confirmDeleteAddress(addresses[index]),
                                      onSetDefault: () =>
                                          _setDefault(addresses[index]),
                                    );
                                  },
                                );
                              }

                              return ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: AppResponsive.padding(
                                  context,
                                  vertical: 12.0,
                                  defaultHorizontal: 20.0,
                                ),
                                itemCount: addresses.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  return _AddressCard(
                                    address: addresses[index],
                                    brandColor: widget.brandColor,
                                    isDark: isDark,
                                    onEdit: () =>
                                        _openAddressForm(addresses[index]),
                                    onDelete: () =>
                                        _confirmDeleteAddress(addresses[index]),
                                    onSetDefault: () =>
                                        _setDefault(addresses[index]),
                                  );
                                },
                              );
                            },
                          ),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: City badge + Default badge + Edit / Delete buttons
            Row(
              children: [
                Container(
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
                      Text(
                        displayCity,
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

            // Recipient if present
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

            // Street & Location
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
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const Spacer(),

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
