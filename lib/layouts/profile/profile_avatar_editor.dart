import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/image_cropper_dialog.dart';
import 'package:layatanahi_mobile/services/profile/profile_media_picker_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Opens the profile photo options sheet allowing the user to select an image
/// from their gallery and crop it to a 1:1 square.
///
/// Gallery permission is requested **only** when the user taps the Gallery
/// option inside this sheet.
void showProfilePhotoOptionsSheet(
  BuildContext context, {
  required Color brandColor,
  required ValueChanged<Uint8List> onAvatarCropped,
}) {
  final l10n = AppLocalizations.of(context);
  showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n?.profilePhotoOptions ?? 'Profile Photo Options',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: brandColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l10n?.squareCropBadge ?? '1:1 Square',
                        style: TextStyle(
                          color: brandColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                key: const ValueKey('profile_photo_gallery_option'),
                leading: CircleAvatar(
                  backgroundColor: brandColor.withValues(alpha: 0.15),
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: brandColor,
                  ),
                ),
                title: Text(
                  l10n?.chooseFromGallery ?? 'Choose from Gallery',
                ),
                subtitle: Text(
                  l10n?.chooseFromGallerySubtitle ??
                      'Select a photo and crop it into a square (1:1)',
                ),
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  await _handleGallerySelection(
                    context,
                    brandColor: brandColor,
                    onAvatarCropped: onAvatarCropped,
                  );
                },
              ),
              const SizedBox(height: 4),
              ListTile(
                key: const ValueKey('profile_photo_cancel_option'),
                leading: CircleAvatar(
                  backgroundColor: Colors.grey.withValues(alpha: 0.14),
                  child: const Icon(Icons.close_rounded, color: Colors.grey),
                ),
                title: Text(l10n?.cancel ?? 'Cancel'),
                onTap: () => Navigator.of(sheetCtx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _handleGallerySelection(
  BuildContext context, {
  required Color brandColor,
  required ValueChanged<Uint8List> onAvatarCropped,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await ProfileMediaPickerService.instance.pickFromGallery();
  if (!context.mounted) return;

  switch (result.status) {
    case GalleryPickStatus.picked:
      final rawBytes = result.bytes;
      if (rawBytes == null || rawBytes.isEmpty) {
        return;
      }
      final cropped = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute(
          builder: (_) => ImageCropperDialog(rawImageBytes: rawBytes),
        ),
      );
      if (cropped != null && cropped.isNotEmpty && context.mounted) {
        onAvatarCropped(cropped);
      }
    case GalleryPickStatus.cancelled:
      return;
    case GalleryPickStatus.denied:
      AppToast.info(
        l10n?.galleryPermissionDenied ??
            'Gallery permission is required to choose a profile photo.',
      );
    case GalleryPickStatus.permanentlyDenied:
      await _showGalleryPermissionSettingsDialog(
        context,
        brandColor: brandColor,
      );
    case GalleryPickStatus.unsupportedFormat:
      AppToast.error(
        l10n?.componentsPhotoBrowseUnsupportedFileType ??
            'Only JPEG, PNG, or WebP images are supported.',
      );
    case GalleryPickStatus.fileTooLarge:
      AppToast.error('Selected image is too large (max 5 MB).');
    case GalleryPickStatus.error:
      AppToast.error(
        result.message?.trim().isNotEmpty == true
            ? result.message!.trim()
            : 'Could not open gallery.',
      );
  }
}

Future<void> _showGalleryPermissionSettingsDialog(
  BuildContext context, {
  required Color brandColor,
}) async {
  final l10n = AppLocalizations.of(context);
  final open = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: Icon(Icons.photo_library_outlined, color: brandColor, size: 32),
      title: Text(
        l10n?.galleryPermissionTitle ?? 'Gallery Permission Required',
      ),
      content: Text(
        l10n?.galleryPermissionSettingsBody ??
            'Please enable photo library access in Settings so you can pick a profile photo from your gallery.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        FilledButton(
          key: const ValueKey('gallery_open_settings_button'),
          style: FilledButton.styleFrom(backgroundColor: brandColor),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n?.openSettings ?? 'Open Settings'),
        ),
      ],
    ),
  );
  if (open == true) {
    await ProfileMediaPickerService.instance.openAppSettings();
  }
}

/// Interactive avatar header with camera badge and "Change & Crop Photo" link.
class ProfileEditAvatarPicker extends StatelessWidget {
  /// Optional cropped avatar bytes currently selected.
  final Uint8List? avatarBytes;

  /// Optional remote avatar URL when no local override bytes are loaded.
  final String? avatarUrl;

  /// User display name for fallback initials.
  final String? displayName;

  /// Whether an avatar upload is currently in progress.
  final bool isUploading;

  /// Primary brand accent color.
  final Color brandColor;

  /// Callback invoked when the user taps the avatar or edit button.
  final VoidCallback onTapPick;

  /// Creates a [ProfileEditAvatarPicker].
  const ProfileEditAvatarPicker({
    super.key,
    required this.avatarBytes,
    this.avatarUrl,
    this.displayName,
    this.isUploading = false,
    required this.brandColor,
    required this.onTapPick,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Center(
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  UserAvatar(
                    imageBytes: avatarBytes,
                    imageUrl: avatarUrl,
                    name: displayName,
                    radius: 54,
                    brandColor: brandColor,
                    onTap: isUploading ? null : onTapPick,
                  ),
                  if (isUploading)
                    Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.45),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.6,
                        ),
                      ),
                    ),
                ],
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: GestureDetector(
                  onTap: isUploading ? null : onTapPick,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: brandColor,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          key: const ValueKey('edit_profile_change_photo_button'),
          onPressed: isUploading ? null : onTapPick,
          icon: Icon(Icons.crop, size: 16, color: brandColor),
          label: Text(
            isUploading
                ? (l10n?.uploadingPhoto ?? 'Uploading photo...')
                : (l10n?.changeAndCropPhoto ?? 'Change & Crop Photo'),
            style: TextStyle(color: brandColor, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
