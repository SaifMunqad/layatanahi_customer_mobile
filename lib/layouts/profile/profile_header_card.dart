import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';

/// Displays the user's avatar with an interactive edit/sign-in badge, full name,
/// and secondary username/email or guest call-to-action.
class ProfileHeaderCard extends StatelessWidget {
  /// Whether the active user session is a guest session.
  final bool isGuest;

  /// Optional decoded avatar image bytes for signed-in users.
  final Uint8List? avatarBytes;

  /// Optional resolved remote avatar URL for signed-in users.
  final String? avatarUrl;

  /// Display name shown beneath the avatar.
  final String displayName;

  /// Secondary subtitle (handle + email, or sign-in prompt).
  final String displaySubtitle;

  /// Primary brand accent color.
  final Color brandColor;

  /// Callback invoked when the user taps the avatar, badge, or name area.
  final VoidCallback onTap;

  /// Creates a [ProfileHeaderCard].
  const ProfileHeaderCard({
    super.key,
    required this.isGuest,
    required this.avatarBytes,
    this.avatarUrl,
    required this.displayName,
    required this.displaySubtitle,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              UserAvatar(
                imageBytes: !isGuest ? avatarBytes : null,
                imageUrl: !isGuest ? avatarUrl : null,
                name: isGuest ? null : displayName,
                radius: 52,
                brandColor: brandColor,
                onTap: onTap,
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: brandColor,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      isGuest ? Icons.login_rounded : Icons.edit_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 4.0,
              ),
              child: Column(
                children: [
                  Text(
                    displayName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displaySubtitle,
                    style: TextStyle(
                      color: isGuest ? brandColor : Colors.grey.shade600,
                      fontWeight: isGuest ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
