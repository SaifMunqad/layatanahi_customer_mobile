import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/notifications/notification_permission_prompt.dart';
import 'package:layatanahi_mobile/services/customer_notification_i18n.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Server-synced Notification Preferences screen for the Customer app.
///
/// Calls `GET /api/v1/customer/notifications/preferences` on open, renders one
/// card per returned category with `in_app_enabled`, `push_enabled`, and
/// `email_enabled` toggles, and saves via `PUT /api/v1/customer/notifications/preferences`.
class CustomerNotificationPreferencesPage extends StatefulWidget {
  final Color brandColor;

  const CustomerNotificationPreferencesPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<CustomerNotificationPreferencesPage> createState() =>
      _CustomerNotificationPreferencesPageState();
}

class _CustomerNotificationPreferencesPageState
    extends State<CustomerNotificationPreferencesPage>
    with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasNotificationPermission = true;
  String? _errorMessage;
  List<CustomerNotificationPreferenceItem> _preferences = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshPermissionStatus());
    _loadPreferences();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshPermissionStatus());
    }
  }

  Future<void> _refreshPermissionStatus() async {
    if (!AppController.instance.isLoggedIn) return;
    final granted =
        await CustomerNotificationService.instance.hasNotificationPermission();
    if (!mounted || granted == _hasNotificationPermission) return;
    setState(() => _hasNotificationPermission = granted);
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await CustomerNotificationService.instance.fetchPreferences();
    if (!mounted) return;
    setState(() {
      _preferences = result.preferences;
      _errorMessage = result.errorMessage == null
          ? null
          : sanitizeUserErrorMessage(
              result.errorMessage,
              fallback: defaultSafeUserErrorMessage,
            );
      _isLoading = false;
    });
  }

  Future<void> _savePreferences() async {
    if (_isSaving || _preferences.isEmpty) return;
    setState(() => _isSaving = true);
    final res = await CustomerNotificationService.instance.updatePreferences(
      _preferences,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (res.isSuccess) {
      AppToast.success('Notification preferences saved.');
    } else {
      AppToast.error(res.message ?? 'Failed to save preferences.');
    }
  }

  void _updateItem(int index, CustomerNotificationPreferenceItem updated) {
    setState(() {
      _preferences[index] = updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = AppController.instance.locale;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hPadding = AppResponsive.horizontalPadding(context, defaultPadding: 16);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.notificationSettings ?? 'Notification Preferences',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!_isLoading && _preferences.isNotEmpty)
            TextButton(
              onPressed: _isSaving ? null : _savePreferences,
              child: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      'Save',
                      style: TextStyle(
                        color: widget.brandColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _preferences.isEmpty
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(hPadding),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.notifications_paused_outlined,
                          size: 56,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage ?? 'Unable to load preferences.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _loadPreferences,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: EdgeInsets.fromLTRB(hPadding, 12, hPadding, 32),
                  children: [
                    if (AppController.instance.isLoggedIn &&
                        !_hasNotificationPermission) ...[
                      NotificationPermissionBanner(
                        brandColor: widget.brandColor,
                        onPermissionUpdated: _refreshPermissionStatus,
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (_errorMessage != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    Text(
                      'Choose how you receive Layatanahi Customer alerts across channels.',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (var i = 0; i < _preferences.length; i++) ...[
                      _PreferenceCategoryCard(
                        item: _preferences[i],
                        title: (_preferences[i].label?.trim().isNotEmpty == true)
                            ? _preferences[i].label!
                            : CustomerNotificationI18n.categoryLabel(
                                _preferences[i].category,
                                locale: locale,
                              ),
                        brandColor: widget.brandColor,
                        onChanged: (updated) => _updateItem(i, updated),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _savePreferences,
                      style: FilledButton.styleFrom(
                        backgroundColor: widget.brandColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.save_outlined),
                      label: Text(_isSaving ? 'Saving...' : 'Save Preferences'),
                    ),
                  ],
                ),
    );
  }
}

class _PreferenceCategoryCard extends StatelessWidget {
  final CustomerNotificationPreferenceItem item;
  final String title;
  final Color brandColor;
  final ValueChanged<CustomerNotificationPreferenceItem> onChanged;

  const _PreferenceCategoryCard({
    required this.item,
    required this.title,
    required this.brandColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            activeTrackColor: brandColor,
            title: const Text('In-App Alerts', style: TextStyle(fontSize: 13)),
            value: item.inAppEnabled,
            onChanged: (val) => onChanged(item.copyWith(inAppEnabled: val)),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            activeTrackColor: brandColor,
            title: const Text('Push Notifications', style: TextStyle(fontSize: 13)),
            value: item.pushEnabled,
            onChanged: (val) => onChanged(item.copyWith(pushEnabled: val)),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            activeTrackColor: brandColor,
            title: const Text('Email Alerts', style: TextStyle(fontSize: 13)),
            value: item.emailEnabled,
            onChanged: (val) => onChanged(item.copyWith(emailEnabled: val)),
          ),
        ],
      ),
    );
  }
}
