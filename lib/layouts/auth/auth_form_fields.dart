import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth/auth_form_controllers.dart';
import 'package:layatanahi_mobile/layouts/auth/auth_register_fields.dart';
import 'package:layatanahi_mobile/layouts/profile/privacy_policy_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/app_segmented_tabs.dart';

/// Authentication form content supporting both Sign In and Registration modes,
/// password autofill hints, strong password generation, and cross-app quick login.
class AuthFormContent extends StatelessWidget {
  /// Form key used to validate user inputs before submission.
  final GlobalKey<FormState> formKey;

  /// Primary brand accent color.
  final Color brandColor;

  /// Whether registration mode is active (false = Sign In).
  final bool isRegister;

  /// Whether an authentication request is currently in progress.
  final bool isLoading;

  /// Whether the primary password field is obscured.
  final bool obscurePassword;

  /// Whether the confirm password field is obscured.
  final bool obscureConfirmPassword;

  /// Shared form controllers and focus nodes.
  final AuthFormControllers controllers;

  /// Callback when the user switches between Sign In and Register tabs.
  final ValueChanged<bool> onModeChanged;

  /// Callback when the user manually edits the username field.
  final VoidCallback onUsernameChanged;

  /// Callback to reset username auto-generation from first/last name.
  final VoidCallback onResetAutoUsername;

  /// Toggles visibility of the primary password field.
  final VoidCallback onTogglePasswordVisibility;

  /// Toggles visibility of the confirm password field.
  final VoidCallback onToggleConfirmPasswordVisibility;

  /// Generates and fills a strong password into both password fields.
  final VoidCallback onSuggestStrongPassword;

  /// Opens the in-app Forgot Password recovery flow.
  final VoidCallback onForgotPassword;

  /// Signs in using a detected cross-app account hint.
  final ValueChanged<CrossAppAccountHint> onCrossAppHintTap;

  /// Validates and submits the current form.
  final VoidCallback onSubmit;

  /// Creates an [AuthFormContent].
  const AuthFormContent({
    super.key,
    required this.formKey,
    required this.brandColor,
    required this.isRegister,
    required this.isLoading,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.controllers,
    required this.onModeChanged,
    required this.onUsernameChanged,
    required this.onResetAutoUsername,
    required this.onTogglePasswordVisibility,
    required this.onToggleConfirmPasswordVisibility,
    required this.onSuggestStrongPassword,
    required this.onForgotPassword,
    required this.onCrossAppHintTap,
    required this.onSubmit,
  });

  Widget _buildEmailField(AppLocalizations? l10n) {
    return TextFormField(
      controller: controllers.email,
      focusNode: controllers.emailFocus,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) =>
          (isRegister ? controllers.phoneFocus : controllers.passwordFocus)
              .requestFocus(),
      keyboardType: TextInputType.emailAddress,
      autofillHints: isRegister
          ? const [AutofillHints.newUsername, AutofillHints.email]
          : const [AutofillHints.username, AutofillHints.email],
      decoration: InputDecoration(
        labelText: l10n?.email ?? 'Email Address',
        prefixIcon: Icon(Icons.email_outlined, color: brandColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) {
          return l10n?.reqEmail ?? 'Please enter email';
        }
        if (!val.contains('@')) {
          return l10n?.reqValidEmail ?? 'Please enter valid email';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField(AppLocalizations? l10n) {
    return TextFormField(
      controller: controllers.password,
      focusNode: controllers.passwordFocus,
      obscureText: obscurePassword,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: isRegister ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: (_) {
        if (isRegister) {
          controllers.confirmPasswordFocus.requestFocus();
        } else if (!isLoading) {
          onSubmit();
        }
      },
      autofillHints: isRegister
          ? const [AutofillHints.newPassword]
          : const [AutofillHints.password],
      decoration: InputDecoration(
        labelText: l10n?.password ?? 'Password',
        prefixIcon: Icon(Icons.lock_outline_rounded, color: brandColor),
        suffixIcon: IconButton(
          icon: Icon(
            obscurePassword ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: onTogglePasswordVisibility,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (val) => val == null || val.length < 6
          ? (l10n?.reqPasswordLength ?? 'Password must be at least 6 characters')
          : null,
    );
  }

  Widget _buildConfirmPasswordField(AppLocalizations? l10n) {
    return TextFormField(
      controller: controllers.confirmPassword,
      focusNode: controllers.confirmPasswordFocus,
      obscureText: obscureConfirmPassword,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) {
        if (!isLoading) {
          onSubmit();
        }
      },
      autofillHints: const [AutofillHints.newPassword],
      decoration: InputDecoration(
        labelText: l10n?.confirmPassword ?? 'Confirm Password',
        prefixIcon: Icon(Icons.lock_reset_rounded, color: brandColor),
        suffixIcon: IconButton(
          icon: Icon(
            obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: onToggleConfirmPasswordVisibility,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (val) {
        if (!isRegister) {
          return null;
        }
        if (val == null || val.isEmpty) {
          return l10n?.reqConfirmPassword ?? 'Please confirm password';
        }
        if (val != controllers.password.text) {
          return l10n?.reqPasswordMatch ?? 'Passwords do not match';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AutofillGroup(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                isRegister
                    ? (l10n?.joinLayatanahi ?? 'Join Layatanahi')
                    : (l10n?.welcomeToLayatanahi ?? 'Welcome to Layatanahi'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: brandColor,
                    ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                isRegister
                    ? (l10n?.registerSubtitle ??
                        'Fill in the details below to register a new account')
                    : (l10n?.signInSubtitle ??
                        'Sign in with your email and password to access your account'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppSegmentedTabs<bool>(
              items: [
                SegmentItem(
                  value: false,
                  label: l10n?.signInTitle ?? 'Sign In',
                  icon: Icons.login_rounded,
                ),
                SegmentItem(
                  value: true,
                  label: l10n?.signUp ?? 'Register',
                  icon: Icons.person_add_rounded,
                ),
              ],
              selectedValue: isRegister,
              brandColor: brandColor,
              onSelected: onModeChanged,
            ),
            const SizedBox(height: 20),
            if (isRegister)
              AuthRegisterFieldsSection(
                brandColor: brandColor,
                controllers: controllers,
                emailField: _buildEmailField(l10n),
                passwordField: _buildPasswordField(l10n),
                confirmPasswordField: _buildConfirmPasswordField(l10n),
                onUsernameChanged: onUsernameChanged,
                onResetAutoUsername: onResetAutoUsername,
                onSuggestStrongPassword: onSuggestStrongPassword,
              )
            else ...[
              ListenableBuilder(
                listenable: AppController.instance,
                builder: (context, _) {
                  final hints = AppController.instance.crossAppHints;
                  if (hints.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SharedCrossAppQuickContinueSection(
                      title: 'Quick Continue from Layatanahi Business',
                      hints: hints,
                      brandColor: brandColor,
                      busy: isLoading,
                      resolveAvatarUrl: (url) =>
                          url != null ? ApiConfig.resolvePublicUrl(url) : null,
                      onTapHint: onCrossAppHintTap,
                    ),
                  );
                },
              ),
              _buildEmailField(l10n),
              const SizedBox(height: 14),
              _buildPasswordField(l10n),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  key: const ValueKey('forgot_password_button'),
                  onPressed: onForgotPassword,
                  icon: Icon(
                    Icons.lock_reset_rounded,
                    size: 18,
                    color: brandColor,
                  ),
                  label: Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: brandColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 2,
                ),
                onPressed: isLoading ? null : onSubmit,
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isRegister
                            ? (l10n?.createAccountTitle ?? 'Create Account')
                            : (l10n?.signInTitle ?? 'Sign In'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  TextButton(
                    key: const ValueKey('auth_privacy_policy_link'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => ExternalLauncherService.openWebsite(
                      context,
                      PrivacyPolicyPage.privacyPolicyUrlFor(context),
                      title: l10n?.footerLegalPrivacy ?? 'Privacy Policy',
                      brandColor: brandColor,
                    ),
                    child: Text(
                      l10n?.footerLegalPrivacy ?? 'Privacy Policy',
                      style: TextStyle(fontSize: 12, color: brandColor),
                    ),
                  ),
                  Text(
                    '•',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? Colors.grey.shade500
                          : Colors.grey.shade600,
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('auth_terms_link'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => ExternalLauncherService.openWebsite(
                      context,
                      PrivacyPolicyPage.termsOfServiceUrlFor(context),
                      title: l10n?.footerLegalTerms ?? 'Terms of Service',
                      brandColor: brandColor,
                    ),
                    child: Text(
                      l10n?.footerLegalTerms ?? 'Terms of Service',
                      style: TextStyle(fontSize: 12, color: brandColor),
                    ),
                  ),
                  Text(
                    '•',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? Colors.grey.shade500
                          : Colors.grey.shade600,
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('auth_return_policy_link'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => ExternalLauncherService.openWebsite(
                      context,
                      PrivacyPolicyPage.returnPolicyUrlFor(context),
                      title: l10n?.footerLegalReturns ?? 'Return Policy',
                      brandColor: brandColor,
                    ),
                    child: Text(
                      l10n?.footerLegalReturns ?? 'Return Policy',
                      style: TextStyle(fontSize: 12, color: brandColor),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
