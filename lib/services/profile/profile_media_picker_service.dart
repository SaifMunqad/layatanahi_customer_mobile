import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Outcome status returned when selecting a profile image from the gallery.
enum GalleryPickStatus {
  /// User selected a valid image and its bytes are populated.
  picked,

  /// User dismissed the permission prompt or gallery picker.
  cancelled,

  /// User denied the gallery permission once (can ask again).
  denied,

  /// User permanently denied gallery permission; Settings must be opened.
  permanentlyDenied,

  /// Selected file format is not one of jpeg/jpg/png/webp.
  unsupportedFormat,

  /// Selected image exceeds maximum allowed size before/after processing.
  fileTooLarge,

  /// Platform channel or I/O error occurred while reading the image.
  error,
}

/// Result returned by [ProfileMediaPickerService.pickFromGallery].
class GalleryPickResult {
  /// Status of the gallery selection operation.
  final GalleryPickStatus status;

  /// Raw image bytes when [status] is [GalleryPickStatus.picked].
  final Uint8List? bytes;

  /// Original or normalized file name (e.g. `avatar.jpg`).
  final String? fileName;

  /// MIME type of the selected image (e.g. `image/jpeg`).
  final String? mimeType;

  /// Optional human-readable error message.
  final String? message;

  /// Creates a [GalleryPickResult].
  const GalleryPickResult({
    required this.status,
    this.bytes,
    this.fileName,
    this.mimeType,
    this.message,
  });
}

/// Bridges Flutter to the native Android gallery picker with on-demand runtime
/// media permission requests triggered strictly when the user clicks Gallery.
class ProfileMediaPickerService {
  ProfileMediaPickerService._();

  /// Shared singleton instance.
  static final ProfileMediaPickerService instance =
      ProfileMediaPickerService._();

  /// Native method channel matching `ProfileMediaChannelHandler`.
  static const MethodChannel _channel =
      MethodChannel('com.layatanahi.app/profile_media');

  /// Maximum upload size accepted by `POST /api/v1/customer/profile/avatar` (5 MB).
  static const int maxAvatarBytes = 5 * 1024 * 1024;

  /// Supported image file extensions for customer avatars.
  static const Set<String> supportedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
  };

  /// Supported MIME types for customer avatars.
  static const Set<String> supportedMimeTypes = {
    'image/jpeg',
    'image/jpg',
    'image/png',
    'image/webp',
  };

  /// Test hook replacing the native gallery picker & permission call.
  @visibleForTesting
  Future<GalleryPickResult> Function()? debugPickFromGalleryOverride;

  /// Test hook replacing native square avatar JPEG compression.
  @visibleForTesting
  Future<({Uint8List bytes, String fileName})> Function(
    Uint8List squarePngBytes,
  )? debugOptimizeAvatarOverride;

  /// Test hook replacing opening Android app settings.
  @visibleForTesting
  Future<bool> Function()? debugOpenAppSettingsOverride;

  /// Resets test overrides between test cases.
  @visibleForTesting
  void resetForTesting() {
    debugPickFromGalleryOverride = null;
    debugOptimizeAvatarOverride = null;
    debugOpenAppSettingsOverride = null;
  }

  /// Requests gallery permission (if not already granted) and launches the
  /// system image gallery picker.
  ///
  /// Must ONLY be called when the user explicitly taps the Gallery action.
  Future<GalleryPickResult> pickFromGallery() async {
    final override = debugPickFromGalleryOverride;
    if (override != null) {
      return override();
    }

    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'pickImageFromGallery',
      );
      if (raw == null) {
        return const GalleryPickResult(status: GalleryPickStatus.cancelled);
      }

      final statusStr = (raw['status'] ?? '').toString().trim().toLowerCase();
      switch (statusStr) {
        case 'picked':
          final rawBytes = raw['bytes'];
          final bytes = rawBytes is Uint8List
              ? rawBytes
              : (rawBytes is List<int> ? Uint8List.fromList(rawBytes) : null);
          if (bytes == null || bytes.isEmpty) {
            return const GalleryPickResult(
              status: GalleryPickStatus.error,
              message: 'Selected image was empty.',
            );
          }
          final fileName =
              (raw['fileName'] ?? 'avatar.jpg').toString().trim();
          final mimeType = raw['mimeType']?.toString().trim().toLowerCase();
          if (!isSupportedFormat(fileName: fileName, mimeType: mimeType)) {
            return const GalleryPickResult(
              status: GalleryPickStatus.unsupportedFormat,
            );
          }
          return GalleryPickResult(
            status: GalleryPickStatus.picked,
            bytes: bytes,
            fileName: fileName.isNotEmpty ? fileName : 'avatar.jpg',
            mimeType: mimeType,
          );
        case 'denied':
          return const GalleryPickResult(status: GalleryPickStatus.denied);
        case 'permanently_denied':
          return const GalleryPickResult(
            status: GalleryPickStatus.permanentlyDenied,
          );
        case 'unsupported_format':
          return const GalleryPickResult(
            status: GalleryPickStatus.unsupportedFormat,
          );
        case 'file_too_large':
          return const GalleryPickResult(
            status: GalleryPickStatus.fileTooLarge,
          );
        case 'cancelled':
          return const GalleryPickResult(status: GalleryPickStatus.cancelled);
        default:
          return GalleryPickResult(
            status: GalleryPickStatus.error,
            message: raw['message']?.toString(),
          );
      }
    } on MissingPluginException {
      return const GalleryPickResult(
        status: GalleryPickStatus.error,
        message: 'Gallery picker is unavailable on this platform.',
      );
    } on PlatformException catch (e) {
      return GalleryPickResult(
        status: GalleryPickStatus.error,
        message: e.message,
      );
    } catch (_) {
      return const GalleryPickResult(
        status: GalleryPickStatus.error,
        message: 'Could not open gallery.',
      );
    }
  }

  /// Compresses a square-cropped PNG avatar into a lightweight square JPEG
  /// (`~40-80 KB`) via the native Android channel when available, falling back
  /// to the original square PNG when running on platforms/tests without the
  /// plugin.
  Future<({Uint8List bytes, String fileName})> optimizeSquareAvatarForUpload(
    Uint8List squarePngBytes,
  ) async {
    final override = debugOptimizeAvatarOverride;
    if (override != null) {
      return override(squarePngBytes);
    }
    try {
      final compressed = await _channel.invokeMethod<Uint8List>(
        'compressSquareAvatar',
        <String, dynamic>{
          'bytes': squarePngBytes,
          'quality': 90,
        },
      );
      if (compressed != null && compressed.isNotEmpty) {
        return (bytes: compressed, fileName: 'avatar.jpg');
      }
    } on MissingPluginException {
      // Fall back to square PNG on platforms or test harnesses without plugin.
    } on PlatformException {
      // Fall back to square PNG if native JPEG compression fails.
    } catch (_) {}
    return (bytes: squarePngBytes, fileName: 'avatar.png');
  }

  /// Opens the OS application settings screen so the user can enable gallery
  /// access after a permanent denial.
  Future<bool> openAppSettings() async {
    final override = debugOpenAppSettingsOverride;
    if (override != null) {
      return override();
    }
    try {
      final opened = await _channel.invokeMethod<bool>('openAppSettings');
      return opened ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Validates whether [fileName] / [mimeType] matches the backend's accepted
  /// image types (`jpeg`, `png`, `jpg`, `webp`).
  static bool isSupportedFormat({
    required String fileName,
    String? mimeType,
  }) {
    final normalizedMime = mimeType?.trim().toLowerCase();
    if (normalizedMime != null && normalizedMime.isNotEmpty) {
      return supportedMimeTypes.contains(normalizedMime);
    }
    final dotIdx = fileName.lastIndexOf('.');
    if (dotIdx < 0 || dotIdx == fileName.length - 1) {
      return false;
    }
    final ext = fileName.substring(dotIdx + 1).toLowerCase().trim();
    return supportedExtensions.contains(ext);
  }
}
