import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// Service to resolve the physical or simulated device model name.
class DeviceInfoService {
  DeviceInfoService._();
  static final DeviceInfoService instance = DeviceInfoService._();

  final DeviceInfoPlugin _plugin = DeviceInfoPlugin();
  String? _cachedModelName;

  /// Returns device model name (e.g. 'Pixel 9 Pro', 'Galaxy S24', 'iPhone 15 Pro')
  Future<String> getDeviceModelName() async {
    if (_cachedModelName != null && _cachedModelName!.isNotEmpty) {
      return _cachedModelName!;
    }

    try {
      if (kIsWeb) {
        final webInfo = await _plugin.webBrowserInfo;
        final name = webInfo.browserName.name;
        _cachedModelName = name.isNotEmpty ? name : 'Web Browser';
        return _cachedModelName!;
      }

      if (Platform.isAndroid) {
        final androidInfo = await _plugin.androidInfo;
        final model = androidInfo.model.trim();
        final manufacturer = androidInfo.manufacturer.trim();
        if (model.toLowerCase().startsWith(manufacturer.toLowerCase())) {
          _cachedModelName = model;
        } else if (manufacturer.isNotEmpty && model.isNotEmpty) {
          _cachedModelName = '$manufacturer $model';
        } else {
          _cachedModelName = model.isNotEmpty ? model : 'Android Device';
        }
        return _cachedModelName!;
      }

      if (Platform.isIOS) {
        final iosInfo = await _plugin.iosInfo;
        final name = iosInfo.name.trim();
        final model = iosInfo.model.trim();
        _cachedModelName = name.isNotEmpty ? name : (model.isNotEmpty ? model : 'iOS Device');
        return _cachedModelName!;
      }

      if (Platform.isLinux) {
        final linuxInfo = await _plugin.linuxInfo;
        final name = linuxInfo.prettyName.trim();
        _cachedModelName = name.isNotEmpty ? name : 'Linux Device';
        return _cachedModelName!;
      }

      if (Platform.isMacOS) {
        final macInfo = await _plugin.macOsInfo;
        final model = macInfo.model.trim();
        _cachedModelName = model.isNotEmpty ? model : 'Mac Device';
        return _cachedModelName!;
      }

      if (Platform.isWindows) {
        final winInfo = await _plugin.windowsInfo;
        final name = winInfo.computerName.trim();
        _cachedModelName = name.isNotEmpty ? name : 'Windows Device';
        return _cachedModelName!;
      }
    } catch (_) {
      // In tests or headless environments
    }

    _cachedModelName = 'Android Device';
    return _cachedModelName!;
  }

  /// Returns user-facing passkey label: 'My (device model)' (e.g. 'My Pixel 9 Pro')
  Future<String> getDefaultPasskeyName() async {
    final model = await getDeviceModelName();
    return 'My $model';
  }

  @visibleForTesting
  void setMockModelName(String? name) {
    _cachedModelName = name;
  }
}
