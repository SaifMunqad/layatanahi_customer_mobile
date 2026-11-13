import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/two_factor_challenge_dialog.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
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

  const AuthDialog({
    super.key,
    this.initialIsRegister = false,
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

    // Pre-fill the last used email so returning users only need their password
    // (which the system password manager fills in).
    _prefillLastEmail();

    // Load the public login/register screen image from GET /api/v1/auth/image
    _loadAuthScreenImage();
  }

  static const String _lastEmailPrefKey = 'last_login_email';

  Future<void> _loadAuthScreenImage() async {
    final img = await TwoFactorService.instance.fetchAuthImage();
    if (!mounted) return;
    setState(() {
      _authImage = img;
    });
  }

  Future<void> _prefillLastEmail() async {
    try {
      if (!AppDatabase.instance.isOpen) return;
      final saved = await AppDatabase.instance.getPreference(_lastEmailPrefKey);
      if (!mounted) return;
      if (saved != null && saved.isNotEmpty && _emailController.text.isEmpty) {
        _emailController.text = saved;
      }
    } catch (_) {}
  }

  /// Remembers the email (never the password) for the next sign in.
  Future<void> _rememberEmail(String email) async {
    try {
      if (!AppDatabase.instance.isOpen) return;
      await AppDatabase.instance.savePreference(_lastEmailPrefKey, email);
    } catch (_) {}
  }

  /// Generates a strong random password and fills both password fields so the
  /// system password manager can offer to save it.
  static String generateStrongPassword() {
    const lower = 'abcdefghijkmnopqrstuvwxyz';
    const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const digits = '23456789';
    const symbols = '!@#\$%^&*-_+=?';
    const all = lower + upper + digits + symbols;
    final rnd = Random.secure();

    final chars = <String>[
      lower[rnd.nextInt(lower.length)],
      upper[rnd.nextInt(upper.length)],
      digits[rnd.nextInt(digits.length)],
      symbols[rnd.nextInt(symbols.length)],
      for (var i = 0; i < 12; i++) all[rnd.nextInt(all.length)],
    ]..shuffle(rnd);
    return chars.join();
  }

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
    TextInput.finishAutofillContext(shouldSave: true);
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
    super.dispose();
  }

  Future<void> _openForgotPasswordFlow() async {
    final resetEmail = await showDialog<String>(
      context: context,
      builder: (ctx) => _ForgotPasswordDialog(
        initialEmail: _emailController.text.trim(),
        brandColor: brandColor,
      ),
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

          AppController.instance.login(
            email: email,
            username: accountUsername,
            authToken: token.trim(),
            firstName: firstName,
            lastName: lastName,
            phone: phone,
          );
          _rememberEmail(email);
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

    AppController.instance.login(
      email: email,
      username: username,
      authToken: result.token,
      firstName: firstName.isNotEmpty ? firstName : null,
      lastName: lastName.isNotEmpty ? lastName : null,
      phone: phone.isNotEmpty ? phone : null,
    );

    _rememberEmail(email);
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

    AppController.instance.login(
      email: email,
      username: username,
      authToken: result.token,
      firstName: firstName.isNotEmpty ? firstName : null,
      lastName: lastName.isNotEmpty ? lastName : null,
      phone: phone.isNotEmpty ? phone : null,
    );

    AppController.instance.updateConnectedAccounts(
      isGoogleConnected: cleanProvider == 'google' ? true : null,
      isFacebookConnected: cleanProvider == 'facebook' ? true : null,
    );

    _rememberEmail(email);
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.key_rounded, color: brandColor, size: 28),
            const SizedBox(width: 10),
            Text(l10n?.signInWithPasskey ?? 'Sign In with Passkey'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.passkeyDialogMessage ??
                  'Verifying your biometric credential (Fingerprint / Face ID)...',
            ),
            const SizedBox(height: 20),
            const Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: Color(0x2600BCD4),
                child: Icon(Icons.fingerprint_rounded, size: 48, color: brandColor),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: brandColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n?.verifyAndContinue ?? 'Verify & Continue'),
          ),
        ],
      ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isTabletLandscape =
        AppResponsive.isTablet(context) && AppResponsive.isLandscape(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward : Icons.arrow_back),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _isRegister
              ? (l10n?.createAccountTitle ?? 'Create Account')
              : (l10n?.signInTitle ?? 'Sign In'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: isTabletLandscape
            ? Row(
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
                        child: _AuthHeroImagePanel(
                          authImage: _authImage,
                          isRegister: _isRegister,
                          brandColor: brandColor,
                          isFullHeight: true,
                        ),
                      ),
                    ),
                  ),
                  // Half 2: Form Section + Social/Passkey Footer (50% width on tablet landscape)
                  Expanded(
                    flex: 1,
                    child: SingleChildScrollView(
                      key: const ValueKey('auth_form_section_half'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 12.0,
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
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero Image Banner for Portrait / Phone screens
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 148,
                        child: _AuthHeroImagePanel(
                          authImage: _authImage,
                          isRegister: _isRegister,
                          brandColor: brandColor,
                          isFullHeight: false,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFormContent(context, l10n, isDark),
                  ],
                ),
              ),
      ),
      // On phones & portrait tablets, keep the bottom auth options pinned at the bottom
      bottomNavigationBar: isTabletLandscape
          ? null
          : _buildBottomAuthSection(context, l10n, isDark),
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
                TextInput.finishAutofillContext(shouldSave: false);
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
      color: isInline ? Colors.transparent : Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: isInline
              ? const EdgeInsets.only(top: 4.0, bottom: 16.0)
              : const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildOrDivider(isDark, l10n?.orContinueWith ?? 'or continue with'),
              if (!_isRegister) ...[
                const SizedBox(height: 12),
                _PasskeyButton(
                  isDark: isDark,
                  brandColor: brandColor,
                  label: l10n?.signInWithPasskey ?? 'Sign In with Passkey',
                  onTap: _handlePasskeyLogin,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SocialAuthButton(
                      iconWidget: const GoogleLogo(size: 20),
                      label: 'Google',
                      isDark: isDark,
                      onTap: () => _handleSocialLogin('Google'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SocialAuthButton(
                      iconWidget: const FacebookLogo(size: 20),
                      label: 'Facebook',
                      isDark: isDark,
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
      obscureText: _obscurePassword,
      keyboardType: TextInputType.visiblePassword,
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
      obscureText: _obscureConfirmPassword,
      keyboardType: TextInputType.visiblePassword,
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

  Widget _buildOrDivider(bool isDark, String text) {
    return Row(
      children: [
        Expanded(
          child: Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
            ),
          ),
        ),
        Expanded(
          child: Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
        ),
      ],
    );
  }
}

/// Displays the login/register visual loaded from `GET /api/v1/auth/image`
/// or falls back to [_LocalLoginFallbackImage] when offline or unavailable.
class _AuthHeroImagePanel extends StatelessWidget {
  final AuthScreenImage authImage;
  final bool isRegister;
  final Color brandColor;
  final bool isFullHeight;

  const _AuthHeroImagePanel({
    required this.authImage,
    required this.isRegister,
    required this.brandColor,
    required this.isFullHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Network image from GET /api/v1/auth/image or bundled local fallback
        if (authImage.hasNetworkImage)
          Image.network(
            authImage.imageUrl!,
            key: const ValueKey('network_login_image'),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _LocalLoginFallbackImage(),
          )
        else
          const _LocalLoginFallbackImage(),

        // 2. Subtle gradient overlay for text contrast
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.25),
                Colors.black.withValues(alpha: 0.68),
              ],
            ),
          ),
        ),

        // 3. Brand identity overlay
        Padding(
          padding: EdgeInsets.all(isFullHeight ? 28.0 : 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: isFullHeight ? 22 : 18,
                    backgroundColor: brandColor.withValues(alpha: 0.25),
                    child: LayatanahiLogo(
                      width: isFullHeight ? 26 : 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Layatanahi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Login or register to use all of the system\'s features.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: isFullHeight ? 14 : 12,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  if (authImage.photographerName != null &&
                      authImage.photographerName!.isNotEmpty) ...[
                    SizedBox(height: isFullHeight ? 10 : 6),
                    Align(
                      alignment: AlignmentDirectional.bottomEnd,
                      child: InkWell(
                        key: const ValueKey('photographer_credit_badge'),
                        borderRadius: BorderRadius.circular(20),
                        onTap: (authImage.photographerUrl != null &&
                                authImage.photographerUrl!.isNotEmpty)
                            ? () => ExternalLauncherService.openWebsite(
                                  context,
                                  authImage.photographerUrl!,
                                  title: authImage.photographerName!,
                                  brandColor: brandColor,
                                )
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.camera_alt_outlined,
                                size: 12,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Photo by ${authImage.photographerName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bundled local login artwork used when `GET /api/v1/auth/image` fails or is offline.
class _LocalLoginFallbackImage extends StatelessWidget {
  const _LocalLoginFallbackImage();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('local_login_image'),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF004D61),
            Color(0xFF00838F),
            Color(0xFF0F2027),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.cyanAccent.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.tealAccent.withValues(alpha: 0.10),
              ),
            ),
          ),
          Center(
            child: LayatanahiLogo(
              width: 100,
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
        ],
      ),
    );
  }
}

/// In-app Forgot Password & Password Reset Dialog so users can request a reset
/// code and set a new password directly inside the mobile app without visiting the website.
class _ForgotPasswordDialog extends StatefulWidget {
  final String initialEmail;
  final Color brandColor;

  const _ForgotPasswordDialog({
    required this.initialEmail,
    required this.brandColor,
  });

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _tokenController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _codeSentStep = false;
  bool _isSubmitting = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _statusMessage;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _suggestResetPassword() {
    final generated = _AuthDialogState.generateStrongPassword();
    setState(() {
      _newPasswordController.text = generated;
      _confirmPasswordController.text = generated;
      _obscureNew = false;
      _obscureConfirm = false;
    });
  }

  Future<void> _sendResetCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'Please enter a valid email address.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _statusMessage = null;
    });

    final res = await TwoFactorService.instance.requestPasswordReset(
      email: email,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.isSuccess) {
      setState(() {
        _codeSentStep = true;
        _statusMessage = res.message ??
            'A password reset code has been sent to $email. Enter it below with your new password.';
      });
    } else {
      setState(() {
        _errorMessage =
            res.message ?? 'Could not send reset code. Please check your email and try again.';
      });
    }
  }

  Future<void> _submitNewPassword() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final email = _emailController.text.trim();
    final res = await TwoFactorService.instance.resetPassword(
      email: email,
      token: _tokenController.text.trim(),
      password: _newPasswordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.isSuccess) {
      TextInput.finishAutofillContext(shouldSave: true);
      Navigator.of(context).pop(email);
      AppToast.success(
        res.message ?? 'Your password has been reset! You can now sign in.',
      );
    } else {
      setState(() {
        _errorMessage =
            res.message ?? 'Password reset failed. Please check your reset code.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: widget.brandColor.withValues(alpha: 0.15),
            child: Icon(
              Icons.lock_reset_rounded,
              color: widget.brandColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _codeSentStep ? 'Set New Password' : 'Forgot Password',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _codeSentStep
                        ? 'Enter the reset code/token sent to your email along with your new password.'
                        : 'Enter your account email address to receive a password reset code directly in the app.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('forgot_email_field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.username, AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: l10n?.email ?? 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined, color: widget.brandColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty || !val.contains('@')) {
                        return l10n?.reqValidEmail ?? 'Please enter valid email';
                      }
                      return null;
                    },
                  ),
                  if (_codeSentStep) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('reset_token_field'),
                      controller: _tokenController,
                      decoration: InputDecoration(
                        labelText: 'Reset Code / Token',
                        prefixIcon: Icon(Icons.pin_outlined, color: widget.brandColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Please enter the reset code'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('reset_new_password_field'),
                      controller: _newPasswordController,
                      obscureText: _obscureNew,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration: InputDecoration(
                        labelText: 'New Password',
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          color: widget.brandColor,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureNew ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () =>
                              setState(() => _obscureNew = !_obscureNew),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (val) => (val == null || val.length < 6)
                          ? (l10n?.reqPasswordLength ??
                              'Password must be at least 6 characters')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('reset_confirm_password_field'),
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration: InputDecoration(
                        labelText: l10n?.confirmPassword ?? 'Confirm Password',
                        prefixIcon: Icon(
                          Icons.lock_reset_rounded,
                          color: widget.brandColor,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (val) => val != _newPasswordController.text
                          ? (l10n?.reqPasswordMatch ?? 'Passwords do not match')
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        key: const ValueKey('reset_suggest_password_button'),
                        onPressed: _suggestResetPassword,
                        icon: Icon(
                          Icons.auto_fix_high_rounded,
                          size: 16,
                          color: widget.brandColor,
                        ),
                        label: Text(
                          l10n?.suggestStrongPassword ??
                              'Suggest a strong password',
                          style: TextStyle(
                            color: widget.brandColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _statusMessage!,
                      style: TextStyle(
                        color: widget.brandColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      key: const ValueKey('already_have_code_button'),
                      onPressed: () {
                        setState(() {
                          _codeSentStep = !_codeSentStep;
                          _errorMessage = null;
                        });
                      },
                      child: Text(
                        _codeSentStep
                            ? 'Resend code to email'
                            : 'I already have a reset code',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        ElevatedButton(
          key: ValueKey(
            _codeSentStep
                ? 'submit_reset_password_button'
                : 'send_reset_code_button',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.brandColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _isSubmitting
              ? null
              : (_codeSentStep ? _submitNewPassword : _sendResetCode),
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_codeSentStep ? 'Reset Password' : 'Send Reset Code'),
        ),
      ],
    );
  }
}

/// Standalone Passkey Login Option Tile
class _PasskeyButton extends StatelessWidget {
  final bool isDark;
  final Color brandColor;
  final String? label;
  final VoidCallback onTap;

  const _PasskeyButton({
    required this.isDark,
    required this.brandColor,
    this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(14);

    return Material(
      color: isDark ? const Color(0xFF1B232D) : Colors.grey.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: brandColor.withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: brandColor.withValues(alpha: 0.15),
                child: Icon(Icons.key_rounded, color: brandColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label ?? 'Sign In with Passkey',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const Text(
                      'Fast & secure with biometric or screen lock',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Standalone Social Provider Login Button with custom logo
class _SocialAuthButton extends StatelessWidget {
  final Widget iconWidget;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _SocialAuthButton({
    required this.iconWidget,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(14);

    return Material(
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconWidget,
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
