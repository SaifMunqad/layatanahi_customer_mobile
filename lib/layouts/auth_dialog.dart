import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth/auth_form_controllers.dart';
import 'package:layatanahi_mobile/layouts/auth/auth_form_fields.dart';
import 'package:layatanahi_mobile/layouts/auth/auth_responsive_body.dart';
import 'package:layatanahi_mobile/layouts/auth/auth_submit_helpers.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Authentication Screen (Login / Register) shown to guests.
///
/// Supports email/password sign-in (with 2FA and Forgot Password recovery),
/// customer registration with username auto-suggestion, Passkeys, and SSO.
class AuthDialog extends StatefulWidget {
  /// Whether the dialog opens directly on the registration tab.
  final bool initialIsRegister;

  /// Whether this dialog is adding a secondary account while signed in.
  final bool addAccountMode;

  /// Creates an [AuthDialog].
  const AuthDialog({
    super.key,
    this.initialIsRegister = false,
    this.addAccountMode = false,
  });

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog> {
  static const Color brandColor = Colors.cyan;

  late bool _isRegister;
  final _formKey = GlobalKey<FormState>();
  final _controllers = AuthFormControllers();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isUsernameCustomized = false;
  bool _isLoading = false;

  AuthScreenImage _authImage = const AuthScreenImage();

  @override
  void initState() {
    super.initState();
    _isRegister = widget.initialIsRegister;
    _controllers.firstName.addListener(_autoRecommendUsername);
    _controllers.lastName.addListener(_autoRecommendUsername);
    _loadAuthScreenImage();
    AppController.instance.refreshCrossAppHints();
  }

  Future<void> _loadAuthScreenImage() async {
    final img = await TwoFactorService.instance.fetchAuthImage();
    if (!mounted) {
      return;
    }
    setState(() => _authImage = img);
  }

  /// Generates a strong random password using the shared auth service.
  static String generateStrongPassword() =>
      SharedAuthService.generateStrongPassword();

  void _suggestStrongPassword() {
    final password = generateStrongPassword();
    setState(() {
      _controllers.password.text = password;
      _controllers.confirmPassword.text = password;
      _obscurePassword = false;
      _obscureConfirmPassword = false;
    });
    AppToast.info(
      AppLocalizations.of(context)?.strongPasswordGenerated ??
          'Strong password generated. Let your password manager save it.',
    );
  }

  void _autoRecommendUsername() {
    if (!_isUsernameCustomized) {
      _controllers.autoRecommendUsername();
    }
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  Future<void> _openForgotPasswordFlow() async {
    final resetEmail = await openAuthForgotPasswordFlow(
      context,
      initialEmail: _controllers.email.text.trim(),
      brandColor: brandColor,
    );
    if (!mounted) {
      return;
    }
    if (resetEmail != null && resetEmail.isNotEmpty) {
      setState(() {
        _controllers.email.text = resetEmail;
        _controllers.password.clear();
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final email = _controllers.email.text.trim();
    final password = _controllers.password.text;

    if (_isRegister) {
      setState(() => _isLoading = true);
      try {
        final success = await submitCustomerRegister(
          context,
          firstName: _controllers.firstName.text,
          lastName: _controllers.lastName.text,
          usernameInput: _controllers.username.text,
          email: email,
          phone: _controllers.phone.text,
          password: password,
          confirmPassword: _controllers.confirmPassword.text,
        );
        if (mounted && success) {
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        if (mounted) {
          AppToast.error(
            formatUserError(
              e,
              fallback: 'Unable to complete registration. Please try again.',
              devPrefix: 'Registration error',
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      final verified = await performEmailSignInWith2FA(
        context,
        email: email,
        password: password,
      );
      if (!mounted) {
        return;
      }
      if (verified != null) {
        applyAuthLoginResult(verified, email);
        final userData = verified.user ?? const {};
        final customerData = verified.customer ?? const {};
        final name = (customerData['first_name'] ??
                userData['first_name'] ??
                customerData['username'] ??
                userData['username'] ??
                email.split('@').first)
            .toString()
            .trim();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        } else {
          setState(() => _isLoading = false);
        }
        AppToast.success('Welcome back, $name!');
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoading = false);
      AppToast.error(
        formatUserError(
          e,
          fallback: 'Unable to sign in. Please try again.',
          devPrefix: 'Login error',
        ),
      );
    }
  }

  Future<void> _handleSocialLogin(String provider) async {
    if (_isLoading) {
      return;
    }
    final cleanProvider = provider.toLowerCase().trim();
    setState(() => _isLoading = true);
    try {
      final signedIn = await performSocialSignIn(context, provider: provider);
      if (!mounted) {
        return;
      }
      if (signedIn != null) {
        applyAuthLoginResult(
          signedIn.result,
          signedIn.email,
          socialProvider: cleanProvider,
        );
        final customerData = signedIn.result.customer ?? const {};
        final userData = signedIn.result.user ?? const {};
        final name = (customerData['first_name'] ??
                userData['first_name'] ??
                customerData['username'] ??
                userData['username'] ??
                signedIn.email.split('@').first)
            .toString()
            .trim();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        } else {
          setState(() => _isLoading = false);
        }
        AppToast.success('Welcome, $name!');
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoading = false);
      AppToast.error(
        formatUserError(
          e,
          fallback: 'Unable to complete sign-in. Please try again.',
          devPrefix: '$provider sign-in error',
        ),
      );
    }
  }

  Future<void> _handlePasskeyLogin() async {
    if (_isLoading) {
      return;
    }
    setState(() => _isLoading = true);
    try {
      final ok = await performPasskeySignIn(context);
      if (mounted && ok) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(
          formatUserError(
            e,
            fallback: 'Passkey authentication failed. Please try again.',
            devPrefix: 'Passkey authentication error',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleCrossAppHintTap(CrossAppAccountHint hint) async {
    if (_isLoading) {
      return;
    }
    setState(() => _isLoading = true);
    try {
      final ok = await AppController.instance.loginWithCrossAppHint(hint);
      if (!mounted) {
        return;
      }
      if (ok) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        }
        AppToast.success('Welcome back, ${hint.fullName}!');
      } else {
        AppToast.error(
          'Could not continue with ${hint.fullName}. Please sign in with email & password.',
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(
          formatUserError(
            e,
            fallback: 'Unable to complete sign-in. Please try again.',
            devPrefix: 'Cross-app sign-in error',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward : Icons.arrow_back),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.addAccountMode
              ? 'Add Account'
              : (_isRegister
                  ? (l10n?.createAccountTitle ?? 'Create Account')
                  : (l10n?.signInTitle ?? 'Sign In')),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: AuthResponsiveBody(
        brandColor: brandColor,
        authImage: _authImage,
        isRegister: _isRegister,
        onPasskeyTap: _handlePasskeyLogin,
        onSocialTap: _handleSocialLogin,
        form: AuthFormContent(
          formKey: _formKey,
          brandColor: brandColor,
          isRegister: _isRegister,
          isLoading: _isLoading,
          obscurePassword: _obscurePassword,
          obscureConfirmPassword: _obscureConfirmPassword,
          controllers: _controllers,
          onModeChanged: (isReg) {
            finishSharedAutofillContext(shouldSave: false);
            setState(() => _isRegister = isReg);
          },
          onUsernameChanged: () => _isUsernameCustomized = true,
          onResetAutoUsername: () {
            _isUsernameCustomized = false;
            _autoRecommendUsername();
          },
          onTogglePasswordVisibility: () =>
              setState(() => _obscurePassword = !_obscurePassword),
          onToggleConfirmPasswordVisibility: () =>
              setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
          onSuggestStrongPassword: _suggestStrongPassword,
          onForgotPassword: _openForgotPasswordFlow,
          onCrossAppHintTap: _handleCrossAppHintTap,
          onSubmit: _submit,
        ),
      ),
    );
  }
}
