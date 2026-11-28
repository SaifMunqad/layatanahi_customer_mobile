import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/profile/profile_avatar_editor.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Full Profile Edit Screen allowing photo cropping and profile field updates.
class EditProfileLayout extends StatefulWidget {
  /// Creates an [EditProfileLayout].
  const EditProfileLayout({super.key});

  @override
  State<EditProfileLayout> createState() => _EditProfileLayoutState();
}

class _EditProfileLayoutState extends State<EditProfileLayout> {
  static const Color brandColor = Colors.cyan;

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  Uint8List? _avatarBytes;

  @override
  void initState() {
    super.initState();
    final user = AppController.instance.userProfile;
    _firstNameController = TextEditingController(text: user.firstName);
    _lastNameController = TextEditingController(text: user.lastName);
    _usernameController = TextEditingController(text: user.username);
    _phoneController = TextEditingController(text: user.phone);
    _emailController = TextEditingController(text: user.email);
    _avatarBytes = user.avatarBytes;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _pickOrCropPhoto() {
    showProfilePhotoOptionsSheet(
      context,
      brandColor: brandColor,
      onAvatarPicked: (bytes) {
        setState(() {
          _avatarBytes = bytes;
        });
        AppController.instance.updateAvatar(bytes);
      },
    );
  }

  void _saveProfile() {
    final l10n = AppLocalizations.of(context);
    if (_formKey.currentState?.validate() ?? false) {
      final current = AppController.instance.userProfile;
      final updated = current.copyWith(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        username: _usernameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        avatarBytes: _avatarBytes,
      );

      AppController.instance.updateUserProfile(updated);
      unawaited(
        TwoFactorService.instance
            .updateProfile(
              firstName: updated.firstName,
              lastName: updated.lastName,
              username: updated.username,
              email: updated.email,
              phone: updated.phone,
            )
            .catchError((_) => ApiResponse.error(0, '')),
      );
      Navigator.of(context).pop();

      AppToast.success(
        l10n?.profileUpdatedSuccess ?? 'Profile updated successfully!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward : Icons.arrow_back),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.editProfile ?? 'Edit Profile',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: Text(
              l10n?.save ?? 'Save',
              style: const TextStyle(
                color: brandColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                ProfileEditAvatarPicker(
                  avatarBytes: _avatarBytes,
                  brandColor: brandColor,
                  onTapPick: _pickOrCropPhoto,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _firstNameController,
                  label: l10n?.firstName ?? 'First Name',
                  icon: Icons.person_outline_rounded,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? (l10n?.reqFirstName ?? 'Please enter first name')
                      : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _lastNameController,
                  label: l10n?.lastName ?? 'Last Name',
                  icon: Icons.badge_outlined,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? (l10n?.reqLastName ?? 'Please enter last name')
                      : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _usernameController,
                  label: l10n?.username ?? 'Username',
                  icon: Icons.alternate_email_rounded,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? (l10n?.reqUsername ?? 'Please enter username')
                      : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _phoneController,
                  label: l10n?.phone ?? 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _emailController,
                  label: l10n?.email ?? 'Email Address',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return l10n?.reqEmail ?? 'Please enter email';
                    }
                    if (!v.contains('@')) {
                      return l10n?.reqValidEmail ?? 'Please enter valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                    onPressed: _saveProfile,
                    child: Text(
                      l10n?.saveChanges ?? 'Save Changes',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: brandColor),
        filled: true,
        fillColor: isDark ? const Color(0xFF1B232D) : Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: brandColor, width: 2),
        ),
      ),
    );
  }
}

/// Interactive preview for [EditProfileLayout].
@Preview(name: 'Edit Profile Preview')
Widget previewEditProfileLayout() {
  return MaterialApp(
    theme: ThemeData(
      colorSchemeSeed: Colors.cyan,
      useMaterial3: true,
    ),
    home: const EditProfileLayout(),
  );
}
