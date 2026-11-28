import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/brand_logos.dart';

/// Hero image panel rendered beside or above the authentication form on
/// landscape and tablet screens.
class AuthHeroImagePanel extends StatelessWidget {
  /// Public hero image metadata returned from `/api/v1/auth/image`.
  final AuthScreenImage authImage;

  /// Primary brand accent color.
  final Color brandColor;

  /// Whether the panel fills the full height of a tablet split layout.
  final bool isFullHeight;

  /// Creates an [AuthHeroImagePanel].
  const AuthHeroImagePanel({
    super.key,
    required this.authImage,
    required this.brandColor,
    required this.isFullHeight,
  });

  @override
  Widget build(BuildContext context) {
    return SharedAuthHeroImagePanel(
      authImage: SharedAuthScreenImage(
        imageUrl: authImage.imageUrl,
        photographerName: authImage.photographerName,
        photographerUrl: authImage.photographerUrl,
      ),
      brandColor: brandColor,
      brandTitle: 'Layatanahi',
      tagline: 'Login or register to use all of the system\'s features.',
      isFullHeight: isFullHeight,
      logoWidget: LayatanahiLogo(
        width: isFullHeight ? 26 : 20,
        color: Colors.white,
      ),
      fallbackTopAccentColor: Colors.cyanAccent.withValues(alpha: 0.12),
      fallbackBottomAccentColor: Colors.tealAccent.withValues(alpha: 0.10),
      fallbackCenterArtwork: LayatanahiLogo(
        width: 100,
        color: Colors.white.withValues(alpha: 0.16),
      ),
      onPhotographerTap: (authImage.photographerUrl != null &&
              authImage.photographerUrl!.isNotEmpty)
          ? () => ExternalLauncherService.openWebsite(
                context,
                authImage.photographerUrl!,
                title: authImage.photographerName ?? 'Photographer',
                brandColor: brandColor,
              )
          : null,
    );
  }
}

/// Footer authentication section offering Passkey (sign-in only) plus Google
/// and Facebook single sign-on buttons.
class AuthBottomSection extends StatelessWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Whether the form is currently in registration mode.
  final bool isRegister;

  /// Whether this section renders inline within the scroll view rather than pinned.
  final bool isInline;

  /// Callback invoked when the user taps Sign In with Passkey.
  final VoidCallback onPasskeyTap;

  /// Callback invoked when the user taps Google or Facebook SSO.
  final ValueChanged<String> onSocialTap;

  /// Creates an [AuthBottomSection].
  const AuthBottomSection({
    super.key,
    required this.brandColor,
    required this.isRegister,
    required this.isInline,
    required this.onPasskeyTap,
    required this.onSocialTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      key: isInline ? null : const ValueKey('auth_bottom_section'),
      color: isInline
          ? Colors.transparent
          : Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        maintainBottomViewPadding: true,
        child: Padding(
          padding: isInline
              ? const EdgeInsets.only(top: 4.0, bottom: 16.0)
              : const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SharedAuthOrDivider(
                text: l10n?.orContinueWith ?? 'or continue with',
              ),
              if (!isRegister) ...[
                const SizedBox(height: 12),
                SharedPasskeyButton(
                  brandColor: brandColor,
                  label: l10n?.signInWithPasskey ?? 'Sign In with Passkey',
                  onTap: onPasskeyTap,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SharedSocialAuthButton(
                      iconWidget: const GoogleLogo(size: 20),
                      label: 'Google',
                      onTap: () => onSocialTap('Google'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SharedSocialAuthButton(
                      iconWidget: const FacebookLogo(size: 20),
                      label: 'Facebook',
                      onTap: () => onSocialTap('Facebook'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
