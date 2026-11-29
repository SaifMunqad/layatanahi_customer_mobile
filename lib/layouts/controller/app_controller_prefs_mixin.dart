part of '../app_controller.dart';

/// Notification preference and delivery address state for [AppController].
mixin _AppControllerPrefsMixin on _AppControllerBase {
  NotificationPreferences _notificationPreferences =
      const NotificationPreferences();
  final List<ShipmentAddress> _shipmentAddresses = [];
  Future<void>? _lastAddressPersistFuture;

  @override
  void _resetPrefsState() {
    _notificationPreferences = const NotificationPreferences();
  }

  @override
  void _clearAddressesState() => _shipmentAddresses.clear();

  /// Clears only in-memory shipment addresses in tests simulating cold restart.
  @visibleForTesting
  void clearShipmentAddressesMemoryForTesting() {
    _shipmentAddresses.clear();
  }

  void _persistShipmentAddresses() {
    if (!_isLoggedIn || !AppCacheStore.instance.isInitialized) {
      return;
    }
    final locale = _cacheLocaleCode;
    final userId = cacheUserId;
    final payload = _shipmentAddresses.map((a) => a.toCacheJson()).toList();
    final prev = _lastAddressPersistFuture ?? Future<void>.value();
    final future = prev.catchError((_) {}).then((_) {
      return AppCacheStore.instance.write(
        scope: CacheScope.user,
        key: AppCacheStore.keyAddresses,
        locale: locale,
        userId: userId,
        data: payload,
      );
    });
    _lastAddressPersistFuture = future;
    unawaited(future);
  }

  /// Loads cached shipment addresses for the signed-in user from [AppCacheStore].
  @override
  Future<void> loadCachedShipmentAddresses() async {
    if (_lastAddressPersistFuture != null) {
      await _lastAddressPersistFuture;
    }
    if (!_isLoggedIn || !AppCacheStore.instance.isInitialized) {
      return;
    }
    try {
      final result = await AppCacheStore.instance.read(
        scope: CacheScope.user,
        key: AppCacheStore.keyAddresses,
        locale: _cacheLocaleCode,
        userId: cacheUserId,
        policy: CachePolicy.userData,
      );
      if (result == null ||
          result.envelope.data is! List ||
          !_isLoggedIn) {
        return;
      }
      final loaded = (result.envelope.data as List)
          .whereType<Map>()
          .map((m) => ShipmentAddress.fromMap(Map<String, dynamic>.from(m)))
          .toList();
      _shipmentAddresses
        ..clear()
        ..addAll(loaded);
      notifyListeners();
    } catch (_) {}
  }

  /// Active customer [NotificationPreferences].
  NotificationPreferences get notificationPreferences =>
      _notificationPreferences;

  /// Replaces the full [NotificationPreferences] configuration.
  void updateNotificationPreferences(NotificationPreferences prefs) {
    _notificationPreferences = prefs;
    notifyListeners();
  }

  /// Toggles master notification delivery.
  void setMasterNotification(bool enabled) {
    if (_notificationPreferences.masterEnabled == enabled) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      masterEnabled: enabled,
    );
    notifyListeners();
  }

  /// Toggles notification sound playback.
  void setNotificationSound(bool enabled) {
    if (_notificationPreferences.soundEnabled == enabled) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      soundEnabled: enabled,
    );
    notifyListeners();
  }

  /// Updates the active notification sound [tone].
  void setNotificationSoundTone(String tone) {
    if (_notificationPreferences.soundTone == tone) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      soundTone: tone,
    );
    notifyListeners();
  }

  /// Toggles vibration on notification arrival.
  void setNotificationVibrate(bool enabled) {
    if (_notificationPreferences.vibrateEnabled == enabled) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      vibrateEnabled: enabled,
    );
    notifyListeners();
  }

  /// Updates the notification vibration [pattern].
  void setNotificationVibrationPattern(String pattern) {
    if (_notificationPreferences.vibrationPattern == pattern) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      vibrationPattern: pattern,
    );
    notifyListeners();
  }

  /// Toggles floating heads-up notification banners.
  void setNotificationBanners(bool enabled) {
    if (_notificationPreferences.bannersEnabled == enabled) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      bannersEnabled: enabled,
    );
    notifyListeners();
  }

  /// Updates the floating banner presentation [style].
  void setNotificationBannerStyle(String style) {
    if (_notificationPreferences.bannerStyle == style) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      bannerStyle: style,
    );
    notifyListeners();
  }

  /// Updates lock-screen notification content [visibility].
  void setNotificationLockScreen(String visibility) {
    if (_notificationPreferences.lockScreenVisibility == visibility) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      lockScreenVisibility: visibility,
    );
    notifyListeners();
  }

  /// Toggles unread notification count badges.
  void setNotificationBadges(bool enabled) {
    if (_notificationPreferences.badgesEnabled == enabled) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      badgesEnabled: enabled,
    );
    notifyListeners();
  }

  /// Enables or disables notifications for an individual [category].
  void setCategoryNotification(String category, bool enabled) {
    switch (category) {
      case 'orderUpdates':
        _notificationPreferences = _notificationPreferences.copyWith(
          orderUpdates: enabled,
        );
        break;
      case 'promotions':
        _notificationPreferences = _notificationPreferences.copyWith(
          promotions: enabled,
        );
        break;
      case 'securityAlerts':
        _notificationPreferences = _notificationPreferences.copyWith(
          securityAlerts: enabled,
        );
        break;
      case 'platformUpdates':
        _notificationPreferences = _notificationPreferences.copyWith(
          platformUpdates: enabled,
        );
        break;
      case 'chatMessages':
        _notificationPreferences = _notificationPreferences.copyWith(
          chatMessages: enabled,
        );
        break;
    }
    notifyListeners();
  }

  /// Toggles scheduled quiet hours.
  void setQuietHoursEnabled(bool enabled) {
    if (_notificationPreferences.quietHoursEnabled == enabled) {
      return;
    }
    _notificationPreferences = _notificationPreferences.copyWith(
      quietHoursEnabled: enabled,
    );
    notifyListeners();
  }

  /// Updates the quiet hours [start] and [end] time window.
  void setQuietHoursRange(TimeOfDay start, TimeOfDay end) {
    _notificationPreferences = _notificationPreferences.copyWith(
      quietHoursStart: start,
      quietHoursEnd: end,
    );
    notifyListeners();
  }

  /// Restores notification preferences to factory defaults.
  void resetNotificationPreferencesToDefault() {
    _notificationPreferences = const NotificationPreferences();
    notifyListeners();
  }

  /// Unmodifiable snapshot of saved customer delivery addresses.
  List<ShipmentAddress> get shipmentAddresses =>
      List.unmodifiable(_shipmentAddresses);

  /// Replaces the entire list of delivery addresses with [addresses].
  void replaceShipmentAddresses(List<ShipmentAddress> addresses) {
    _shipmentAddresses
      ..clear()
      ..addAll(addresses);
    _persistShipmentAddresses();
    notifyListeners();
  }

  /// Adds [address], clearing `isDefault` on previous defaults when needed.
  void addShipmentAddress(ShipmentAddress address) {
    if (address.isDefault) {
      for (var i = 0; i < _shipmentAddresses.length; i++) {
        if (_shipmentAddresses[i].isDefault) {
          _shipmentAddresses[i] = _shipmentAddresses[i].copyWith(
            isDefault: false,
          );
        }
      }
    }
    _shipmentAddresses.add(address);
    _persistShipmentAddresses();
    notifyListeners();
  }

  /// Updates an existing saved [address] matching its identifier.
  void updateShipmentAddress(ShipmentAddress address) {
    final index = _shipmentAddresses.indexWhere((a) => a.id == address.id);
    if (index == -1) {
      return;
    }
    if (address.isDefault) {
      for (var i = 0; i < _shipmentAddresses.length; i++) {
        if (_shipmentAddresses[i].isDefault && i != index) {
          _shipmentAddresses[i] = _shipmentAddresses[i].copyWith(
            isDefault: false,
          );
        }
      }
    }
    _shipmentAddresses[index] = address;
    _persistShipmentAddresses();
    notifyListeners();
  }

  /// Deletes the saved delivery address matching [id].
  void deleteShipmentAddress(String id) {
    final removed = _shipmentAddresses.indexWhere((a) => a.id == id);
    if (removed != -1) {
      _shipmentAddresses.removeAt(removed);
      _persistShipmentAddresses();
      notifyListeners();
    }
  }

  /// Marks the address matching [id] as the sole default address.
  void setDefaultShipmentAddress(String id) {
    for (var i = 0; i < _shipmentAddresses.length; i++) {
      final a = _shipmentAddresses[i];
      if (a.id == id && !a.isDefault) {
        _shipmentAddresses[i] = a.copyWith(isDefault: true);
      } else if (a.id != id && a.isDefault) {
        _shipmentAddresses[i] = a.copyWith(isDefault: false);
      }
    }
    _persistShipmentAddresses();
    notifyListeners();
  }
}
