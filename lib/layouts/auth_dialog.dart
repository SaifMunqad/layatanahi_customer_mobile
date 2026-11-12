import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/two_factor_challenge_dialog.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_segmented_tabs.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/brand_logos.dart';

/// Authentication Screen (Login / Register) shown to guests.
///
/// Features:
/// - Sign In: Email + Password, Passkey login button, Google + Facebook fixed at bottom
/// - Register: First Name & Last Name (same line), auto-recommended Username,
///   Email + Phone Number, Password + Confirm Password (responsive: same line on md screens,
///   two lines on sm/xs phones), Google + Facebook fixed at bottom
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

  @override
  void initState() {
    super.initState();
    _isRegister = widget.initialIsRegister;

    // Listen to first & last name to automatically recommend a clean username
    _firstNameController.addListener(_autoRecommendUsername);
    _lastNameController.addListener(_autoRecommendUsername);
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

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (_isRegister) {
        final username = _usernameController.text.trim().isNotEmpty
            ? _usernameController.text.trim()
            : email.split('@').first;

        AppController.instance.login(
          email: email,
          username: username,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phone: _phoneController.text.trim(),
        );

        Navigator.of(context).pop(true);
        AppToast.success('Account created successfully! Welcome to Layatanahi.');
        return;
      }

      // Sign In Flow with 2FA / MFA Support
      setState(() => _isLoading = true);

      try {
        final loginResult = await TwoFactorService.instance.login(
          email: email,
          password: password,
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
    final userData = result.user;
    final firstName = userData?['first_name']?.toString() ?? '';
    final lastName = userData?['last_name']?.toString() ?? '';
    final username = userData?['email']?.toString().split('@').first ?? email.split('@').first;

    AppController.instance.login(
      email: email,
      username: username,
      authToken: result.token,
      firstName: firstName.isNotEmpty ? firstName : null,
      lastName: lastName.isNotEmpty ? lastName : null,
    );

    Navigator.of(context).pop(true);
    AppToast.success('Welcome back, ${firstName.isNotEmpty ? firstName : username}!');
  }

  void _handleSocialLogin(String provider) {
    AppController.instance.login(
      email: '${provider.toLowerCase()}user@layatanahi.com',
      username: '${provider.toLowerCase()}_user',
    );

    final current = AppController.instance.userProfile;
    AppController.instance.updateUserProfile(
      current.copyWith(
        firstName: provider,
        lastName: 'User',
        isGoogleConnected: provider.toLowerCase() == 'google' ? true : current.isGoogleConnected,
        isFacebookConnected: provider.toLowerCase() == 'facebook' ? true : current.isFacebookConnected,
      ),
    );

    Navigator.of(context).pop(true);

    AppToast.success('Successfully authenticated with $provider!');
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    child: const Icon(Icons.person_rounded, size: 38, color: brandColor),
                  ),
                ),
                const SizedBox(height: 12),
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
                    style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                  ),
                ),
                const SizedBox(height: 20),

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
                  onSelected: (isReg) => setState(() => _isRegister = isReg),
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
                ] else ...[
                  // -----------------------------------------------------------
                  // Sign In Fields: Email & Password
                  // -----------------------------------------------------------
                  _buildEmailField(l10n),
                  const SizedBox(height: 14),
                  _buildPasswordField(l10n),
                ],
                const SizedBox(height: 24),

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
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      // -----------------------------------------------------------------------
      // Bottom Auth Options (Passkey on Sign In, then Google & Facebook)
      // -----------------------------------------------------------------------
      bottomNavigationBar: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 16.0),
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
      ),
    );
  }

  Widget _buildEmailField(AppLocalizations? l10n) {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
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
