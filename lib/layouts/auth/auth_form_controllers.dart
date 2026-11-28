import 'package:flutter/material.dart';

/// Bundles the [TextEditingController]s and [FocusNode]s used across both
/// Sign In and Registration tabs in AuthDialog.
class AuthFormControllers {
  /// Controller for registration first name.
  final firstName = TextEditingController();

  /// Controller for registration last name.
  final lastName = TextEditingController();

  /// Controller for registration username.
  final username = TextEditingController();

  /// Controller for sign-in / registration email address.
  final email = TextEditingController();

  /// Controller for optional registration phone number.
  final phone = TextEditingController();

  /// Controller for primary password.
  final password = TextEditingController();

  /// Controller for registration confirmation password.
  final confirmPassword = TextEditingController();

  /// Focus node for first name.
  final firstNameFocus = FocusNode();

  /// Focus node for last name.
  final lastNameFocus = FocusNode();

  /// Focus node for username.
  final usernameFocus = FocusNode();

  /// Focus node for email.
  final emailFocus = FocusNode();

  /// Focus node for phone number.
  final phoneFocus = FocusNode();

  /// Focus node for primary password.
  final passwordFocus = FocusNode();

  /// Focus node for confirm password.
  final confirmPasswordFocus = FocusNode();

  /// Populates [username] from [firstName] and [lastName] while untouched.
  void autoRecommendUsername() {
    final first = firstName.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '');
    final last = lastName.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '');

    if (first.isNotEmpty || last.isNotEmpty) {
      username.text = last.isNotEmpty ? '${first}_$last' : first;
    }
  }

  /// Disposes all controllers and focus nodes held by this bundle.
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    username.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    confirmPassword.dispose();
    firstNameFocus.dispose();
    lastNameFocus.dispose();
    usernameFocus.dispose();
    emailFocus.dispose();
    phoneFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
  }
}
