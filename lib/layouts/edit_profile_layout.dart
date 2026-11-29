import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/profile/profile_avatar_editor.dart';
import 'package:layatanahi_mobile/services/profile/customer_profile_service.dart';
import 'package:layatanahi_mobile/services/profile/profile_media_picker_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Full Profile Edit Screen allowing square gallery avatar uploads and
/// customer profile field updates (`first_name`, `last_name`, `phone`,
/// `organization_name`).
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
  late final TextEditingController _organizationController;
  late final TextEditingController _emailController;

  Uint8List? _avatarBytes;
  String? _avatarUrl;
  bool _isUploadingAvatar = false;
  bool _isSaving = false;
  bool _hasEditedFields = false;

  @override
  void initState() {
    super.initState();
    final user = AppController.instance.userProfile;
    _firstNameController = TextEditingController(text: user.firstName);
    _lastNameController = TextEditingController(text: user.lastName);
    _usernameController = TextEditingController(text: user.username);
    _phoneController = TextEditingController(text: user.phone);
    _organizationController =
        TextEditingController(text: user.organizationName);
    _emailController = TextEditingController(text: user.email);
    _avatarBytes = user.avatarBytes;
    _avatarUrl = user.avatarUrl;

    for (final ctrl in [
      _firstNameController,
      _lastNameController,
      _phoneController,
      _organizationController,
    ]) {
      ctrl.addListener(_markDirty);
    }

    if (AppController.instance.isLoggedIn) {
      unawaited(_refreshFromServer());
    }
  }

  void _markDirty() {
    _hasEditedFields = true;
  }

  Future<void> _refreshFromServer() async {
    final res = await CustomerProfileService.instance.fetchProfile();
    if (!mounted || !res.isSuccess) return;
    final latest = AppController.instance.userProfile;
    setState(() {
      if (!_hasEditedFields) {
        _firstNameController.text = latest.firstName;
        _lastNameController.text = latest.lastName;
        _phoneController.text = latest.phone;
        _organizationController.text = latest.organizationName;
        _hasEditedFields = false;
      }
      _usernameController.text = latest.username;
      _emailController.text = latest.email;
      if (!_isUploadingAvatar) {
        _avatarBytes = latest.avatarBytes;
        _avatarUrl = latest.avatarUrl;
      }
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _organizationController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _pickOrCropPhoto() {
    if (_isUploadingAvatar) return;
    showProfilePhotoOptionsSheet(
      context,
      brandColor: brandColor,
      onAvatarCropped: (bytes) => unawaited(_uploadCroppedAvatar(bytes)),
    );
  }

  Future<void> _uploadCroppedAvatar(Uint8List bytes) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _avatarBytes = bytes;
      _isUploadingAvatar = true;
    });

    final optimized = await ProfileMediaPickerService.instance
        .optimizeSquareAvatarForUpload(bytes);
    if (!mounted) return;

    final res = await CustomerProfileService.instance.uploadAvatar(
      optimized.bytes,
      fileName: optimized.fileName,
    );
    if (!mounted) return;

    setState(() {
      _isUploadingAvatar = false;
      if (res.isSuccess) {
        _avatarBytes =
            AppController.instance.userProfile.avatarBytes ?? optimized.bytes;
        _avatarUrl = AppController.instance.userProfile.avatarUrl;
      } else {
        // Revert local preview back to the persisted profile avatar on failure.
        _avatarBytes = AppController.instance.userProfile.avatarBytes;
        _avatarUrl = AppController.instance.userProfile.avatarUrl;
      }
    });

    if (res.isSuccess) {
      AppToast.success(
        l10n?.avatarUpdatedSuccess ?? 'Profile photo updated!',
      );
    } else {
      AppToast.error(
        res.message ?? 'Could not upload profile photo. Please try again.',
      );
    }
  }

  Future<void> _saveProfile() async {
    if (_isSaving || _isUploadingAvatar) return;
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    final res = await CustomerProfileService.instance.updateProfile(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phone: _phoneController.text.trim(),
      organizationName: _organizationController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (res.isSuccess) {
      Navigator.of(context).pop();
      AppToast.success(
        l10n?.profileUpdatedSuccess ?? 'Profile updated successfully!',
      );
    } else {
      AppToast.error(
        res.message ?? 'Could not update profile. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
            key: const ValueKey('edit_profile_appbar_save'),
            onPressed: (_isSaving || _isUploadingAvatar) ? null : _saveProfile,
            child: Text(
              l10n?.save ?? 'Save',
              style: TextStyle(
                color: (_isSaving || _isUploadingAvatar)
                    ? Colors.grey
                    : brandColor,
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
                  avatarUrl: _avatarUrl,
                  displayName: AppController.instance.userProfile.fullName,
                  isUploading: _isUploadingAvatar,
                  brandColor: brandColor,
                  onTapPick: _pickOrCropPhoto,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  key: const ValueKey('edit_profile_first_name_field'),
                  controller: _firstNameController,
                  label: l10n?.firstName ?? 'First Name',
                  icon: Icons.person_outline_rounded,
                  maxLength: CustomerProfileService.maxFirstNameLength,
                  validator: (v) {
                    final clean = v?.trim() ?? '';
                    if (clean.isEmpty) {
                      return l10n?.reqFirstName ?? 'Please enter first name';
                    }
                    if (clean.length >
                        CustomerProfileService.maxFirstNameLength) {
                      return 'Max ${CustomerProfileService.maxFirstNameLength} characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  key: const ValueKey('edit_profile_last_name_field'),
                  controller: _lastNameController,
                  label: l10n?.lastName ?? 'Last Name',
                  icon: Icons.badge_outlined,
                  maxLength: CustomerProfileService.maxLastNameLength,
                  validator: (v) {
                    final clean = v?.trim() ?? '';
                    if (clean.isEmpty) {
                      return l10n?.reqLastName ?? 'Please enter last name';
                    }
                    if (clean.length >
                        CustomerProfileService.maxLastNameLength) {
                      return 'Max ${CustomerProfileService.maxLastNameLength} characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  key: const ValueKey('edit_profile_phone_field'),
                  controller: _phoneController,
                  label: l10n?.phone ?? 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  maxLength: CustomerProfileService.maxPhoneLength,
                  validator: (v) {
                    final clean = v?.trim() ?? '';
                    if (clean.length > CustomerProfileService.maxPhoneLength) {
                      return 'Max ${CustomerProfileService.maxPhoneLength} characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  key: const ValueKey('edit_profile_organization_field'),
                  controller: _organizationController,
                  label: l10n?.organizationName ?? 'Organization Name',
                  icon: Icons.business_outlined,
                  maxLength: CustomerProfileService.maxOrganizationNameLength,
                  validator: (v) {
                    final clean = v?.trim() ?? '';
                    if (clean.length >
                        CustomerProfileService.maxOrganizationNameLength) {
                      return 'Max ${CustomerProfileService.maxOrganizationNameLength} characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  key: const ValueKey('edit_profile_username_field'),
                  controller: _usernameController,
                  label: l10n?.username ?? 'Username',
                  icon: Icons.alternate_email_rounded,
                  readOnly: true,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  key: const ValueKey('edit_profile_email_field'),
                  controller: _emailController,
                  label: l10n?.email ?? 'Email Address',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  readOnly: true,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l10n?.accountFieldReadOnlyHint ??
                          'Email and username cannot be changed here.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    key: const ValueKey('edit_profile_save_button'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                    onPressed:
                        (_isSaving || _isUploadingAvatar) ? null : _saveProfile,
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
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
    Key? key,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = readOnly
        ? (isDark ? const Color(0xFF151C24) : Colors.grey.shade100)
        : (isDark ? const Color(0xFF1B232D) : Colors.grey.shade50);

    return TextFormField(
      key: key,
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      maxLength: maxLength,
      validator: validator,
      style: readOnly
          ? TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            )
          : null,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        prefixIcon: Icon(
          icon,
          color: readOnly ? Colors.grey : brandColor,
        ),
        suffixIcon: readOnly
            ? const Icon(Icons.lock_outline_rounded, size: 18, color: Colors.grey)
            : null,
        filled: true,
        fillColor: fillColor,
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
          borderSide: BorderSide(
            color: readOnly
                ? (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300)
                : brandColor,
            width: readOnly ? 1 : 2,
          ),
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
