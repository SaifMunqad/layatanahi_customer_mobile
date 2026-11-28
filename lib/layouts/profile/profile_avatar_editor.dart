import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/image_cropper_dialog.dart';

/// Generates a non-square 16:9 sample image so the user can test cropping.
Future<Uint8List> generateNonSquareSampleAvatar() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 800, 450));

  const gradient = LinearGradient(
    colors: [Color(0xFF00838F), Color(0xFF00E5FF), Color(0xFF004D40)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  final paint = Paint()
    ..shader = gradient.createShader(const Rect.fromLTWH(0, 0, 800, 450));
  canvas.drawRect(const Rect.fromLTWH(0, 0, 800, 450), paint);

  final circlePaint = Paint()..color = Colors.white.withValues(alpha: 0.25);
  canvas.drawCircle(const Offset(400, 225), 140, circlePaint);

  final picture = recorder.endRecording();
  final img = await picture.toImage(800, 450);
  final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

/// Opens the profile photo options sheet (crop sample photo or reset to preset).
void showProfilePhotoOptionsSheet(
  BuildContext context, {
  required Color brandColor,
  required ValueChanged<Uint8List?> onAvatarPicked,
}) {
  final l10n = AppLocalizations.of(context);
  showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  l10n?.profilePhotoOptions ?? 'Profile Photo Options',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: brandColor.withValues(alpha: 0.15),
                  child: Icon(Icons.crop_rotate_rounded, color: brandColor),
                ),
                title: Text(
                  l10n?.choosePhotoAndCrop ?? 'Choose Photo & Open Crop View',
                ),
                subtitle: Text(
                  l10n?.choosePhotoAndCropSubtitle ??
                      'Pan, zoom, and crop non-square photo into square',
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final rawBytes = await generateNonSquareSampleAvatar();
                  if (!context.mounted) {
                    return;
                  }
                  final cropped = await Navigator.of(context).push<Uint8List>(
                    MaterialPageRoute(
                      builder: (_) =>
                          ImageCropperDialog(rawImageBytes: rawBytes),
                    ),
                  );
                  if (cropped != null && context.mounted) {
                    onAvatarPicked(cropped);
                  }
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: brandColor.withValues(alpha: 0.15),
                  child: Icon(Icons.palette_outlined, color: brandColor),
                ),
                title: Text(l10n?.usePresetAvatar ?? 'Use Preset Avatar'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  onAvatarPicked(null);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Interactive avatar header with camera badge and "Change & Crop Photo" link.
class ProfileEditAvatarPicker extends StatelessWidget {
  /// Optional cropped avatar bytes currently selected.
  final Uint8List? avatarBytes;

  /// Primary brand accent color.
  final Color brandColor;

  /// Callback invoked when the user taps the avatar or edit button.
  final VoidCallback onTapPick;

  /// Creates a [ProfileEditAvatarPicker].
  const ProfileEditAvatarPicker({
    super.key,
    required this.avatarBytes,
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
              GestureDetector(
                onTap: onTapPick,
                child: CircleAvatar(
                  radius: 54,
                  backgroundColor: brandColor.withValues(alpha: 0.15),
                  backgroundImage:
                      avatarBytes != null ? MemoryImage(avatarBytes!) : null,
                  child: avatarBytes == null
                      ? Icon(Icons.person, size: 60, color: brandColor)
                      : null,
                ),
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: GestureDetector(
                  onTap: onTapPick,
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
          onPressed: onTapPick,
          icon: Icon(Icons.crop, size: 16, color: brandColor),
          label: Text(
            l10n?.changeAndCropPhoto ?? 'Change & Crop Photo',
            style: TextStyle(color: brandColor, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
