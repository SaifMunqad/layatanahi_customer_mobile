import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/two_factor_challenge_dialog.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/social_auth_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_segmented_tabs.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/brand_logos.dart';

/// Authentication Screen (Login / Register) shown to guests.
///
/// Features:
/// - Public hero image loaded from `GET /api/v1/auth/image` without auth token,
///   with photographer credit and automatic fallback to a bundled local image.
/// - Tablet landscape 50/50 split layout: one half for the login image panel and
///   one half for the authentication form section.
/// - Sign In: Email + Password, in-app Forgot Password reset flow, Passkey login
///   button, Google + Facebook fixed at bottom.
/// - Register: First Name & Last Name (same line), auto-recommended Username,
///   Email + Phone Number, Password + Confirm Password, strong password generator,
///   Google + Facebook fixed at bottom.
class AuthDialog extends StatefulWidget {
  final bool initialIsRegister;
  final bool addAccountMode;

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

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _firstNameFocusNode = FocusNode();
  final _lastNameFocusNode = FocusNode();
  final _usernameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isUsernameCustomized = false;
  bool _isLoading = false;

  AuthScreenImage _authImage = const AuthScreenImage();

  @override
  void initState() {
    super.initState();
    _isRegister = widget.initialIsRegister;

    // Listen to first & last name to automatically recommend a clean username
    _firstNameController.addListener(_autoRecommendUsername);
    _lastNameController.addListener(_autoRecommendUsername);

    // Load the public login/register screen image from GET /api/v1/auth/image
    _loadAuthScreenImage();
    AppController.instance.refreshCrossAppHints();
  }

  Future<void> _loadAuthScreenImage() async {
    final img = await TwoFactorService.instance.fetchAuthImage();
    if (!mounted) return;
    setState(() {
      _authImage = img;
    });
  }

  /// Generates a strong random password and fills both password fields so the
  /// system password manager can offer to save it.
  static String generateStrongPassword() =>
      SharedAuthService.generateStrongPassword();

  void _suggestStrongPassword() {
    final password = generateStrongPassword();
    setState(() {
      _passwordController.text = password;
      _confirmPasswordController.text = password;
      _obscurePassword = false;
      _obscureConfirmPassword = false;
    });
    AppToast.info(
      AppLocalizations.of(context)?.strongPasswordGenerated ??
          'Strong password generated. Let your password manager save it.',
    );
  }

  /// Tells the OS the credentials were used successfully so the password
  /// manager can save / update the email + password for next time.
  void _saveCredentialsWithPasswordManager() {
    finishSharedAutofillContext(shouldSave: true);
  }

  void _autoRecommendUsername() {
    if (_isUsernameCustomized) return;
    final first = _firstNameController.text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');
    final last = _lastNameController.text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');

    if (first.isNotEmpty || last.isNotEmpty) {
      final recommended = last.isNotEmpty ? '${first}_$last' : first;
      _usernameController.text = recommended;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _usernameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _openForgotPasswordFlow() async {
    final l10n = AppLocalizations.of(context);
    final resetEmail = await SharedForgotPasswordDialog.show(
      context,
      initialEmail: _emailController.text.trim(),
      brandColor: brandColor,
      suggestStrongPasswordLabel:
          l10n?.suggestStrongPassword ?? 'Suggest a strong password',
      onNotify: (msg, {isError = false}) {
        if (isError) {
          AppToast.error(msg);
        } else {
          AppToast.success(msg);
        }
      },
      onRequestReset: (email) async {
        final res =
            await TwoFactorService.instance.requestPasswordReset(email: email);
        if (!res.isSuccess) {
          throw AuthApiException(
            res.message ??
                'Could not send reset code. Please check your email and try again.',
            statusCode: res.statusCode,
          );
        }
        return null;
      },
      onConfirmReset: ({
        required String email,
        required String token,
        required String password,
        required String passwordConfirmation,
      }) async {
        final res = await TwoFactorService.instance.resetPassword(
          email: email,
          token: token,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );
        if (!res.isSuccess) {
          throw AuthApiException(
            res.message ??
                'Password reset failed. Please check your reset code.',
            statusCode: res.statusCode,
          );
        }
        return res.message ??
            'Your password has been reset! You can now sign in.';
      },
    );
    if (!mounted) return;
    if (resetEmail != null && resetEmail.isNotEmpty) {
      setState(() {
        _emailController.text = resetEmail;
        _passwordController.clear();
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (_isRegister) {
        final username = _usernameController.text.trim().isNotEmpty
            ? _usernameController.text.trim()
            : email.split('@').first;

        setState(() => _isLoading = true);
        try {
          final deviceName = await DeviceInfoService.instance.getDeviceModelName();
          final response = await TwoFactorService.instance.register(
            firstName: _firstNameController.text,
            lastName: _lastNameController.text,
            username: username,
            email: email,
            phone: _phoneController.text,
            password: password,
            passwordConfirmation: _confirmPasswordController.text.isNotEmpty
                ? _confirmPasswordController.text
                : password,
            deviceName: deviceName,
          );

          if (!mounted) return;
          if (!response.isSuccess) {
            AppToast.error(response.message ?? 'Account registration failed.');
            return;
          }

          final rootMap = response.data is Map ? response.data as Map : const {};
          final payload = rootMap['data'] is Map ? rootMap['data'] as Map : rootMap;
          final token = (payload['token'] ??
                  payload['access_token'] ??
                  rootMap['token'] ??
                  rootMap['access_token'])
              ?.toString();
          final user = payload['user'] is Map
              ? payload['user'] as Map
              : (rootMap['user'] is Map ? rootMap['user'] as Map : const {});
          final customer = payload['customer'] is Map
              ? payload['customer'] as Map
              : (rootMap['customer'] is Map
                  ? rootMap['customer'] as Map
                  : const {});
          final accountUsername = customer['username']?.toString() ??
              user['username']?.toString() ??
              username;
          final firstName = customer['first_name']?.toString() ??
              user['first_name']?.toString() ??
              _firstNameController.text.trim();
          final lastName = customer['last_name']?.toString() ??
              user['last_name']?.toString() ??
              _lastNameController.text.trim();
          final phone = customer['phone']?.toString() ??
              user['phone']?.toString() ??
              _phoneController.text.trim();

          if (token == null || token.trim().isEmpty) {
            AppToast.error(
              'Registration succeeded but the server did not return an authentication token.',
            );
            return;
          }

          final userId = (user['id'] as num?)?.toInt() ??
              int.tryParse(user['id']?.toString() ?? '') ??
              (customer['user_id'] as num?)?.toInt();
          final avatarUrl =
              (user['photo_link'] ?? user['avatar_url'])?.toString();

          AppController.instance.login(
            email: email,
            username: accountUsername,
            userId: userId,
            avatarUrl: avatarUrl,
            authToken: token.trim(),
            firstName: firstName,
            lastName: lastName,
            phone: phone,
          );
          _saveCredentialsWithPasswordManager();
          Navigator.of(context).pop(true);
          AppToast.success(response.message ?? 'Account created successfully! Welcome to Layatanahi.');
        } catch (e) {
          if (mounted) AppToast.error('Registration error: $e');
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
        return;
      }

      // Sign In Flow with 2FA / MFA Support
      setState(() => _isLoading = true);

      try {
        final deviceName = await DeviceInfoService.instance.getDeviceModelName();
        final loginResult = await TwoFactorService.instance.login(
          email: email,
          password: password,
          deviceName: deviceName,
        );

        if (!mounted) return;

        if (loginResult.twoFactorRequired) {
          setState(() => _isLoading = false);

          // Present 2FA verification challenge dialog
          final verified = await TwoFactorChallengeDialog.show(
            context,
            challengeToken: loginResult.challengeToken!,
            availableMethods: loginResult.availableMethods,
            initialMessage: loginResult.message,
          );

          if (!mounted) return;

          if (verified != null && verified.isSuccess && verified.token != null) {
            _completeLogin(verified, email);
          }
          return;
        }

        if (loginResult.isSuccess && loginResult.token != null) {
          _completeLogin(loginResult, email);
          return;
        }

        setState(() => _isLoading = false);
        AppToast.error(loginResult.message ?? 'Invalid email or password.');
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        AppToast.error('Login error: $e');
      }
    }
  }

  void _completeLogin(LoginResult result, String email) {
    final userData = result.user ?? const {};
    final customerData = result.customer ?? const {};
    final firstName = (customerData['first_name'] ??
            userData['first_name'] ??
            '')
        .toString()
        .trim();
    final lastName = (customerData['last_name'] ??
            userData['last_name'] ??
            '')
        .toString()
        .trim();
    final phone = (customerData['phone'] ?? userData['phone'] ?? '')
        .toString()
        .trim();
    final rawUsername = (customerData['username'] ??
            userData['username'] ??
            '')
        .toString()
        .trim();
    final username = rawUsername.isNotEmpty
        ? rawUsername
        : (userData['email']?.toString().split('@').first ??
            email.split('@').first);

    final userId = (userData['id'] as num?)?.toInt() ??
        int.tryParse(userData['id']?.toString() ?? '') ??
        (customerData['user_id'] as num?)?.toInt();
    final avatarUrl =
        (userData['photo_link'] ?? userData['avatar_url'])?.toString();

    AppController.instance.login(
      email: email,
      username: username,
      userId: userId,
      avatarUrl: avatarUrl,
      authToken: result.token,
      firstName: firstName.isNotEmpty ? firstName : null,
      lastName: lastName.isNotEmpty ? lastName : null,
      phone: phone.isNotEmpty ? phone : null,
    );

    _saveCredentialsWithPasswordManager();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
    AppToast.success('Welcome back, ${firstName.isNotEmpty ? firstName : username}!');
  }

  Future<void> _handleSocialLogin(String provider) async {
    if (_isLoading) return;
    final cleanProvider = provider.toLowerCase().trim();

    setState(() => _isLoading = true);
    try {
      final deviceName = await DeviceInfoService.instance.getDeviceModelName();
      final result = cleanProvider == 'google'
          ? await SocialAuthService.instance.signInWithGoogle(
              deviceName: deviceName,
            )
          : await SocialAuthService.instance.signInWithFacebook(
              deviceName: deviceName,
            );

      if (!mounted) return;

      // User cancelled the native Google / Facebook picker
      if (result == null) {
        setState(() => _isLoading = false);
        return;
      }

      if (result.twoFactorRequired && result.challengeToken != null) {
        setState(() => _isLoading = false);
        final verified = await showDialog<LoginResult>(
          context: context,
          barrierDismissible: false,
          builder: (_) => TwoFactorChallengeDialog(
            challengeToken: result.challengeToken!,
            availableMethods: result.availableMethods,
          ),
        );
        if (!mounted) return;
        if (verified != null && verified.isSuccess && verified.token != null) {
          final email = (verified.user?['email'] ??
                  result.user?['email'] ??
                  '$cleanProvider@layatanahi.store')
              .toString();
          _completeSocialLogin(verified, email, cleanProvider);
        }
        return;
      }

      if (result.isSuccess && result.token != null) {
        final email = (result.user?['email'] ??
                result.customer?['email'] ??
                '$cleanProvider@layatanahi.store')
            .toString();
        _completeSocialLogin(result, email, cleanProvider);
        return;
      }

      setState(() => _isLoading = false);
      AppToast.error(
        result.message ?? 'Could not sign in with $provider.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppToast.error('$provider sign-in error: $e');
    }
  }

  void _completeSocialLogin(
    LoginResult result,
    String email,
    String cleanProvider,
  ) {
    final userData = result.user ?? const {};
    final customerData = result.customer ?? const {};
    final firstName = (customerData['first_name'] ??
            userData['first_name'] ??
            '')
        .toString()
        .trim();
    final lastName = (customerData['last_name'] ??
            userData['last_name'] ??
            '')
        .toString()
        .trim();
    final phone = (customerData['phone'] ?? userData['phone'] ?? '')
        .toString()
        .trim();
    final rawUsername = (customerData['username'] ??
            userData['username'] ??
            '')
        .toString()
        .trim();
    final username = rawUsername.isNotEmpty
        ? rawUsername
        : email.split('@').first;

    final userId = (userData['id'] as num?)?.toInt() ??
        int.tryParse(userData['id']?.toString() ?? '') ??
        (customerData['user_id'] as num?)?.toInt();
    final avatarUrl =
        (userData['photo_link'] ?? userData['avatar_url'])?.toString();

    AppController.instance.login(
      email: email,
      username: username,
      userId: userId,
      avatarUrl: avatarUrl,
      authToken: result.token,
      firstName: firstName.isNotEmpty ? firstName : null,
      lastName: lastName.isNotEmpty ? lastName : null,
      phone: phone.isNotEmpty ? phone : null,
    );

    AppController.instance.updateConnectedAccounts(
      isGoogleConnected: cleanProvider == 'google' ? true : null,
      isFacebookConnected: cleanProvider == 'facebook' ? true : null,
    );

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
    AppToast.success(
      'Welcome, ${firstName.isNotEmpty ? firstName : username}!',
    );
  }

  Future<void> _handlePasskeyLogin() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await SharedPasskeyPromptDialog.show(
      context,
      brandColor: brandColor,
      title: l10n?.signInWithPasskey ?? 'Sign In with Passkey',
      message: l10n?.passkeyDialogMessage ??
          'Verifying your biometric credential (Fingerprint / Face ID)...',
      cancelLabel: l10n?.cancel ?? 'Cancel',
      confirmLabel: l10n?.verifyAndContinue ?? 'Verify & Continue',
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      final deviceName = await DeviceInfoService.instance.getDeviceModelName();
      final result = await PasskeyService.instance.loginWithPasskey(
        deviceName: deviceName,
      );
      if (!mounted) return;

      if (result.isSuccess) {
        Navigator.of(context).pop(true);
        AppToast.success(result.message ?? 'Passkey sign-in successful!');
      } else {
        AppToast.error(result.message ?? 'Passkey verification failed.');
      }
    } catch (e) {
      if (mounted) {
        AppToast.error('Passkey authentication error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleCrossAppHintTap(CrossAppAccountHint hint) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final ok = await AppController.instance.loginWithCrossAppHint(hint);
      if (!mounted) return;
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
      if (mounted) AppToast.error('Cross-app sign-in error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isPortrait = !AppResponsive.isLandscape(context);
    final isTabletLandscape =
        AppResponsive.isTablet(context) && !isPortrait;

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
      body: SafeArea(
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
                  // Half 1: Login Image Panel (50% width on tablet landscape)
                  Expanded(
                    flex: 1,
                    child: Padding(
                      key: const ValueKey('auth_image_panel_half'),
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: _buildHeroImagePanel(isFullHeight: true),
                      ),
                    ),
                  ),
                  // Half 2: Form Section + Social/Passkey Footer (50% width on tablet landscape)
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
                          _buildFormContent(context, l10n, isDark),
                          const SizedBox(height: 16),
                          _buildBottomAuthSection(
                            context,
                            l10n,
                            isDark,
                            isInline: true,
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
                    // Hero Image Banner for landscape phone screens
                    ClipRRect(
                      key: const ValueKey('auth_image_panel_banner'),
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 148,
                        child: _buildHeroImagePanel(isFullHeight: false),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildFormContent(context, l10n, isDark),
                  if (!usePinnedBottom) ...[
                    const SizedBox(height: 8),
                    _buildBottomAuthSection(
                      context,
                      l10n,
                      isDark,
                      isInline: true,
                    ),
                  ],
                ],
              ),
            );

            if (usePinnedBottom) {
              return SharedAuthPinnedBottomLayout(
                keyboardInset: keyboardInset,
                form: scrollBody,
                bottom: _buildBottomAuthSection(context, l10n, isDark),
              );
            }

            return scrollBody;
          },
        ),
      ),
    );
  }

  Widget _buildHeroImagePanel({required bool isFullHeight}) {
    return SharedAuthHeroImagePanel(
      authImage: SharedAuthScreenImage(
        imageUrl: _authImage.imageUrl,
        photographerName: _authImage.photographerName,
        photographerUrl: _authImage.photographerUrl,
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
      onPhotographerTap: (_authImage.photographerUrl != null &&
              _authImage.photographerUrl!.isNotEmpty)
          ? () => ExternalLauncherService.openWebsite(
                context,
                _authImage.photographerUrl!,
                title: _authImage.photographerName ?? 'Photographer',
                brandColor: brandColor,
              )
          : null,
    );
  }

  Widget _buildFormContent(
    BuildContext context,
    AppLocalizations? l10n,
    bool isDark,
  ) {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                _isRegister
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
                _isRegister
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

            // Toggle between Sign In & Register using AppSegmentedTabs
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
              selectedValue: _isRegister,
              brandColor: brandColor,
              onSelected: (isReg) {
                // Discard any in-flight autofill context of the other mode.
                finishSharedAutofillContext(shouldSave: false);
                setState(() => _isRegister = isReg);
              },
            ),
            const SizedBox(height: 20),

            // -------------------------------------------------------------
            // Register Fields
            // -------------------------------------------------------------
            if (_isRegister) ...[
              // First Name & Last Name on the same line
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstNameController,
                      focusNode: _firstNameFocusNode,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          _lastNameFocusNode.requestFocus(),
                      decoration: InputDecoration(
                        labelText: l10n?.firstName ?? 'First Name',
                        prefixIcon: const Icon(Icons.person_outline, color: brandColor),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      validator: (val) =>
                          _isRegister && (val == null || val.trim().isEmpty)
                              ? (l10n?.reqFirstName ?? 'Please enter first name')
                              : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lastNameController,
                      focusNode: _lastNameFocusNode,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          _usernameFocusNode.requestFocus(),
                      decoration: InputDecoration(
                        labelText: l10n?.lastName ?? 'Last Name',
                        prefixIcon: const Icon(Icons.badge_outlined, color: brandColor),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      validator: (val) =>
                          _isRegister && (val == null || val.trim().isEmpty)
                              ? (l10n?.reqLastName ?? 'Please enter last name')
                              : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Auto-recommended Username
              TextFormField(
                controller: _usernameController,
                focusNode: _usernameFocusNode,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _emailFocusNode.requestFocus(),
                onChanged: (_) => _isUsernameCustomized = true,
                decoration: InputDecoration(
                  labelText: l10n?.username ?? 'Username',
                  hintText: 'e.g. john_doe',
                  prefixIcon: const Icon(Icons.alternate_email, color: brandColor),
                  suffixIcon: _usernameController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.auto_awesome_rounded, size: 18, color: brandColor),
                          tooltip: 'Auto-suggested based on your name',
                          onPressed: () {
                            _isUsernameCustomized = false;
                            _autoRecommendUsername();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) =>
                    _isRegister && (val == null || val.trim().isEmpty)
                        ? (l10n?.reqUsername ?? 'Please enter username')
                        : null,
              ),
              const SizedBox(height: 14),

              // Email Address
              _buildEmailField(l10n),
              const SizedBox(height: 14),

              // Phone Number
              TextFormField(
                controller: _phoneController,
                focusNode: _phoneFocusNode,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n?.phone ?? 'Phone Number',
                  prefixIcon: const Icon(Icons.phone_outlined, color: brandColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 14),

              // Password + Confirm Password (Adaptive: same line for md screens, 2 lines for sm/xs phones)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isMd = constraints.maxWidth >= 600;
                  if (isMd) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPasswordField(l10n)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildConfirmPasswordField(l10n)),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildPasswordField(l10n),
                        const SizedBox(height: 14),
                        _buildConfirmPasswordField(l10n),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('suggest_password_button'),
                  onPressed: _suggestStrongPassword,
                  icon: const Icon(Icons.auto_fix_high_rounded, size: 18, color: brandColor),
                  label: Text(
                    l10n?.suggestStrongPassword ?? 'Suggest a strong password',
                    style: const TextStyle(color: brandColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ] else ...[
              // -----------------------------------------------------------
              // Cross-App Quick Continue from Layatanahi Business
              // -----------------------------------------------------------
              ListenableBuilder(
                listenable: AppController.instance,
                builder: (context, _) {
                  final hints = AppController.instance.crossAppHints;
                  if (hints.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SharedCrossAppQuickContinueSection(
                      title: 'Quick Continue from Layatanahi Business',
                      hints: hints,
                      brandColor: brandColor,
                      busy: _isLoading,
                      resolveAvatarUrl: (url) =>
                          url != null ? ApiConfig.resolvePublicUrl(url) : null,
                      onTapHint: _handleCrossAppHintTap,
                    ),
                  );
                },
              ),
              // -----------------------------------------------------------
              // Sign In Fields: Email, Password, & In-App Forgot Password
              // -----------------------------------------------------------
              _buildEmailField(l10n),
              const SizedBox(height: 14),
              _buildPasswordField(l10n),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  key: const ValueKey('forgot_password_button'),
                  onPressed: _openForgotPasswordFlow,
                  icon: const Icon(
                    Icons.lock_reset_rounded,
                    size: 18,
                    color: brandColor,
                  ),
                  label: const Text(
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

            // Submit Button (Sign In / Register)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isRegister
                            ? (l10n?.createAccountTitle ?? 'Create Account')
                            : (l10n?.signInTitle ?? 'Sign In'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomAuthSection(
    BuildContext context,
    AppLocalizations? l10n,
    bool isDark, {
    bool isInline = false,
  }) {
    return Container(
      key: isInline ? null : const ValueKey('auth_bottom_section'),
      color: isInline ? Colors.transparent : Theme.of(context).scaffoldBackgroundColor,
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
              if (!_isRegister) ...[
                const SizedBox(height: 12),
                SharedPasskeyButton(
                  brandColor: brandColor,
                  label: l10n?.signInWithPasskey ?? 'Sign In with Passkey',
                  onTap: _handlePasskeyLogin,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SharedSocialAuthButton(
                      iconWidget: const GoogleLogo(size: 20),
                      label: 'Google',
                      onTap: () => _handleSocialLogin('Google'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SharedSocialAuthButton(
                      iconWidget: const FacebookLogo(size: 20),
                      label: 'Facebook',
                      onTap: () => _handleSocialLogin('Facebook'),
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

  Widget _buildEmailField(AppLocalizations? l10n) {
    return TextFormField(
      controller: _emailController,
      focusNode: _emailFocusNode,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) =>
          (_isRegister ? _phoneFocusNode : _passwordFocusNode).requestFocus(),
      keyboardType: TextInputType.emailAddress,
      autofillHints: _isRegister
          ? const [AutofillHints.newUsername, AutofillHints.email]
          : const [AutofillHints.username, AutofillHints.email],
      decoration: InputDecoration(
        labelText: l10n?.email ?? 'Email Address',
        prefixIcon: const Icon(Icons.email_outlined, color: brandColor),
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
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      obscureText: _obscurePassword,
      keyboardType: TextInputType.visiblePassword,
      textInputAction:
          _isRegister ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: (_) {
        if (_isRegister) {
          _confirmPasswordFocusNode.requestFocus();
        } else if (!_isLoading) {
          _submit();
        }
      },
      autofillHints: _isRegister
          ? const [AutofillHints.newPassword]
          : const [AutofillHints.password],
      decoration: InputDecoration(
        labelText: l10n?.password ?? 'Password',
        prefixIcon: const Icon(Icons.lock_outline_rounded, color: brandColor),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: () =>
              setState(() => _obscurePassword = !_obscurePassword),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (val) =>
          val == null || val.length < 6
              ? (l10n?.reqPasswordLength ?? 'Password must be at least 6 characters')
              : null,
    );
  }

  Widget _buildConfirmPasswordField(AppLocalizations? l10n) {
    return TextFormField(
      controller: _confirmPasswordController,
      focusNode: _confirmPasswordFocusNode,
      obscureText: _obscureConfirmPassword,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) {
        if (!_isLoading) {
          _submit();
        }
      },
      autofillHints: const [AutofillHints.newPassword],
      decoration: InputDecoration(
        labelText: l10n?.confirmPassword ?? 'Confirm Password',
        prefixIcon: const Icon(Icons.lock_reset_rounded, color: brandColor),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: () =>
              setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (val) {
        if (!_isRegister) return null;
        if (val == null || val.isEmpty) {
          return l10n?.reqConfirmPassword ?? 'Please confirm password';
        }
        if (val != _passwordController.text) {
          return l10n?.reqPasswordMatch ?? 'Passwords do not match';
        }
        return null;
      },
    );
  }
}

