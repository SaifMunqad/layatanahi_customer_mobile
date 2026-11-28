import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/auth/auth_form_controllers.dart';

/// Registration-only fields for AuthFormContent, including name row,
/// auto-suggested username, email, phone, and password pair with generator CTA.
class AuthRegisterFieldsSection extends StatelessWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Shared form controllers and focus nodes.
  final AuthFormControllers controllers;

  /// Builder for the shared email input field.
  final Widget emailField;

  /// Builder for the primary password input field.
  final Widget passwordField;

  /// Builder for the confirm password input field.
  final Widget confirmPasswordField;

  /// Called when the user edits the username field manually.
  final VoidCallback onUsernameChanged;

  /// Called when the user resets username auto-generation.
  final VoidCallback onResetAutoUsername;

  /// Called when the user requests a generated strong password.
  final VoidCallback onSuggestStrongPassword;

  /// Creates an [AuthRegisterFieldsSection].
  const AuthRegisterFieldsSection({
    super.key,
    required this.brandColor,
    required this.controllers,
    required this.emailField,
    required this.passwordField,
    required this.confirmPasswordField,
    required this.onUsernameChanged,
    required this.onResetAutoUsername,
    required this.onSuggestStrongPassword,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: controllers.firstName,
                focusNode: controllers.firstNameFocus,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) =>
                    controllers.lastNameFocus.requestFocus(),
                decoration: InputDecoration(
                  labelText: l10n?.firstName ?? 'First Name',
                  prefixIcon: Icon(Icons.person_outline, color: brandColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? (l10n?.reqFirstName ?? 'Please enter first name')
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: controllers.lastName,
                focusNode: controllers.lastNameFocus,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) =>
                    controllers.usernameFocus.requestFocus(),
                decoration: InputDecoration(
                  labelText: l10n?.lastName ?? 'Last Name',
                  prefixIcon: Icon(Icons.badge_outlined, color: brandColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? (l10n?.reqLastName ?? 'Please enter last name')
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: controllers.username,
          focusNode: controllers.usernameFocus,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => controllers.emailFocus.requestFocus(),
          onChanged: (_) => onUsernameChanged(),
          decoration: InputDecoration(
            labelText: l10n?.username ?? 'Username',
            hintText: 'e.g. john_doe',
            prefixIcon: Icon(Icons.alternate_email, color: brandColor),
            suffixIcon: controllers.username.text.isNotEmpty
                ? IconButton(
                    icon: Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: brandColor,
                    ),
                    tooltip: 'Auto-suggested based on your name',
                    onPressed: onResetAutoUsername,
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          validator: (val) => val == null || val.trim().isEmpty
              ? (l10n?.reqUsername ?? 'Please enter username')
              : null,
        ),
        const SizedBox(height: 14),
        emailField,
        const SizedBox(height: 14),
        TextFormField(
          controller: controllers.phone,
          focusNode: controllers.phoneFocus,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => controllers.passwordFocus.requestFocus(),
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: l10n?.phone ?? 'Phone Number',
            prefixIcon: Icon(Icons.phone_outlined, color: brandColor),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 600) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: passwordField),
                  const SizedBox(width: 12),
                  Expanded(child: confirmPasswordField),
                ],
              );
            }
            return Column(
              children: [
                passwordField,
                const SizedBox(height: 14),
                confirmPasswordField,
              ],
            );
          },
        ),
        const SizedBox(height: 6),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('suggest_password_button'),
            onPressed: onSuggestStrongPassword,
            icon: Icon(
              Icons.auto_fix_high_rounded,
              size: 18,
              color: brandColor,
            ),
            label: Text(
              l10n?.suggestStrongPassword ?? 'Suggest a strong password',
              style: TextStyle(
                color: brandColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
