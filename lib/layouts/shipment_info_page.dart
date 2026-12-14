import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/shipment/shipment_address_card.dart';
import 'package:layatanahi_mobile/layouts/shipment/shipment_address_form_sheet.dart';
import 'package:layatanahi_mobile/layouts/shipment/shipment_api_helpers.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Dedicated Shipment / Delivery Info page layout.
///
/// Integrates directly with the server API (no local city or address storage):
/// - `GET /v1/customer/cities` (public, localized via active API locale)
/// - `GET /v1/customer/shipment-info`
/// - `POST /v1/customer/shipment-info`
/// - `PUT /v1/customer/shipment-info/{id}`
/// - `PATCH /v1/customer/shipment-info/{id}/default`
/// - `DELETE /v1/customer/shipment-info/{id}`
class ShipmentInfoPage extends StatefulWidget {
  /// Accent color applied across buttons, borders, and badges.
  final Color brandColor;

  /// Creates a [ShipmentInfoPage].
  const ShipmentInfoPage({super.key, this.brandColor = Colors.cyan});

  @override
  State<ShipmentInfoPage> createState() => _ShipmentInfoPageState();
}

class _ShipmentInfoPageState extends State<ShipmentInfoPage> {
  List<Map<String, dynamic>> _cities = [];
  bool _isLoading = true;
  String? _loadError;
  String? _citiesLoadError;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _loadCities();
    await _loadShipmentInfo();
  }

  Future<void> _loadCities() async {
    final result = await fetchShipmentCities();
    _cities = result.cities;
    _citiesLoadError = result.error;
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
    final error = await fetchCustomerShipmentAddresses(_cities);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _loadError = error;
    });
  }

  Future<void> _openAddressForm([ShipmentAddress? existing]) async {
    if (!AppController.instance.isLoggedIn) {
      AppToast.error('Sign in to manage shipment addresses.');
      return;
    }
    if (_cities.isEmpty) await _loadCities();
    if (!mounted) return;
    if (_cities.isEmpty) {
      AppToast.error(
        _citiesLoadError ??
            'Could not load available cities. Please try again.',
      );
      return;
    }
    await showShipmentAddressFormSheet(
      context,
      existing: existing,
      cities: _cities,
      brandColor: widget.brandColor,
      onSaved: _loadShipmentInfo,
    );
  }

  void _confirmDeleteAddress(ShipmentAddress address) {
    final addressDesc = address.streetAddress.isNotEmpty
        ? address.streetAddress
        : (address.city.isNotEmpty ? address.city : 'this delivery address');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                '$shipmentInfoEndpoint/${address.id}',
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
      ),
    );
  }

  Future<void> _setDefault(ShipmentAddress address) async {
    var response = await ApiService.instance.patch(
      '$shipmentInfoEndpoint/${address.id}/default',
    );
    if (!response.isSuccess &&
        (response.statusCode == 404 || response.statusCode == 405)) {
      response = await ApiService.instance.put(
        '$shipmentInfoEndpoint/${address.id}',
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
              if (!AppResponsive.isMobilePortrait(context))
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh addresses',
                  onPressed: _isLoading ? null : _initData,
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
                AppPageHeader(
                  title: l10n?.shipmentInfo ?? 'Shipment Info',
                  subtitle:
                      'Manage your verified delivery locations, map pins & defaults',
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
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _initData,
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : addresses.isEmpty
                        ? ShipmentEmptyState(
                            loadError: _loadError,
                            brandColor: widget.brandColor,
                            isDark: isDark,
                            onAddAddress: () => _openAddressForm(),
                          )
                        : _buildAddressesBody(context, addresses, isDark),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddressesBody(
    BuildContext context,
    List<ShipmentAddress> addresses,
    bool isDark,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns =
            AppResponsive.isTablet(context) ||
            (AppResponsive.isLandscape(context) && constraints.maxWidth > 700);

        if (useTwoColumns) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppResponsive.padding(
              context,
              vertical: 12.0,
              defaultHorizontal: 20.0,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              mainAxisExtent: 205,
            ),
            itemCount: addresses.length,
            itemBuilder: (context, index) => ShipmentAddressCard(
              address: addresses[index],
              brandColor: widget.brandColor,
              isDark: isDark,
              onEdit: () => _openAddressForm(addresses[index]),
              onDelete: () => _confirmDeleteAddress(addresses[index]),
              onSetDefault: () => _setDefault(addresses[index]),
            ),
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
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => ShipmentAddressCard(
            address: addresses[index],
            brandColor: widget.brandColor,
            isDark: isDark,
            expandHeight: false,
            onEdit: () => _openAddressForm(addresses[index]),
            onDelete: () => _confirmDeleteAddress(addresses[index]),
            onSetDefault: () => _setDefault(addresses[index]),
          ),
        );
      },
    );
  }
}
