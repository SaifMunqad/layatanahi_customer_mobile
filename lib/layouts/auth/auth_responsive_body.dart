import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/layouts/auth/auth_chrome_sections.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';

/// Responsive scaffold body for AuthDialog supporting tablet 50/50 split,
/// compact landscape banner, and portrait pinned-bottom SSO layouts.
class AuthResponsiveBody extends StatelessWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Active hero image metadata.
  final AuthScreenImage authImage;

  /// Whether registration mode is active.
  final bool isRegister;

  /// Built authentication form widget.
  final Widget form;

  /// Invoked when the Passkey sign-in button is tapped.
  final VoidCallback onPasskeyTap;

  /// Invoked when Google or Facebook sign-in is tapped.
  final ValueChanged<String> onSocialTap;

  /// Creates an [AuthResponsiveBody].
  const AuthResponsiveBody({
    super.key,
    required this.brandColor,
    required this.authImage,
    required this.isRegister,
    required this.form,
    required this.onPasskeyTap,
    required this.onSocialTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPortrait = !AppResponsive.isLandscape(context);
    final isTabletLandscape = AppResponsive.isTablet(context) && !isPortrait;

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
          final isCompactHeight = constraints.maxHeight < 460;
          final usePinnedBottom =
              !isTabletLandscape && constraints.maxHeight >= 540;

          if (isTabletLandscape) {
            return Row(
              key: const ValueKey('tablet_landscape_split_row'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 1,
                  child: Padding(
                    key: const ValueKey('auth_image_panel_half'),
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: AuthHeroImagePanel(
                        authImage: authImage,
                        brandColor: brandColor,
                        isFullHeight: true,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: SingleChildScrollView(
                    key: const ValueKey('auth_form_section_half'),
                    padding: EdgeInsets.fromLTRB(
                      24.0,
                      12.0,
                      24.0,
                      12.0 + keyboardInset,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        form,
                        const SizedBox(height: 16),
                        AuthBottomSection(
                          brandColor: brandColor,
                          isRegister: isRegister,
                          isInline: true,
                          onPasskeyTap: onPasskeyTap,
                          onSocialTap: onSocialTap,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          final verticalPadding = isCompactHeight ? 8.0 : 16.0;
          final scrollBody = SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24.0,
              verticalPadding,
              24.0,
              verticalPadding + (usePinnedBottom ? 0.0 : keyboardInset),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isPortrait) ...[
                  ClipRRect(
                    key: const ValueKey('auth_image_panel_banner'),
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      height: 148,
                      child: AuthHeroImagePanel(
                        authImage: authImage,
                        brandColor: brandColor,
                        isFullHeight: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                form,
                if (!usePinnedBottom) ...[
                  const SizedBox(height: 8),
                  AuthBottomSection(
                    brandColor: brandColor,
                    isRegister: isRegister,
                    isInline: true,
                    onPasskeyTap: onPasskeyTap,
                    onSocialTap: onSocialTap,
                  ),
                ],
              ],
            ),
          );

          if (usePinnedBottom) {
            return SharedAuthPinnedBottomLayout(
              keyboardInset: keyboardInset,
              form: scrollBody,
              bottom: AuthBottomSection(
                brandColor: brandColor,
                isRegister: isRegister,
                isInline: false,
                onPasskeyTap: onPasskeyTap,
                onSocialTap: onSocialTap,
              ),
            );
          }

          return scrollBody;
        },
      ),
    );
  }
}
