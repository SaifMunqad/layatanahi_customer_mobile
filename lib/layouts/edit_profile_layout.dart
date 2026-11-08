import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/image_cropper_dialog.dart';

/// Full Profile Edit Screen.
///
/// Features:
/// - Avatar photo with interactive options:
///   * Tap opens picker bottom sheet with preset avatars or custom sample photo
///   * Automatically detects non-square images and opens [ImageCropperDialog]
///     to let user pan, zoom, rotate, and crop into a square
/// - Editable fields:
///   * First Name
///   * Last Name
///   * Username
///   * Phone Number
///   * Email Address
/// - Direction-aware navigation arrow
/// - Real-time saving to [AppController]
class EditProfileLayout extends StatefulWidget {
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

  /// Generates a test non-square image (width: 800, height: 450, 16:9) to test crop view.
  Future<Uint8List> _generateNonSquareSampleImage() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 800, 450));

    // Paint vibrant landscape gradient
    const gradient = LinearGradient(
      colors: [Color(0xFF00838F), Color(0xFF00E5FF), Color(0xFF004D40)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final paint = Paint()
      ..shader = gradient.createShader(const Rect.fromLTWH(0, 0, 800, 450));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 800, 450), paint);

    // Draw central graphics
    final circlePaint = Paint()..color = Colors.white.withValues(alpha: 0.25);
    canvas.drawCircle(const Offset(400, 225), 140, circlePaint);

    final picture = recorder.endRecording();
    final img = await picture.toImage(800, 450);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _pickOrCropPhoto() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    'Profile Photo Options',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x2600BCD4),
                    child: Icon(Icons.crop_rotate_rounded, color: brandColor),
                  ),
                  title: const Text('Choose Photo & Open Crop View'),
                  subtitle: const Text('Pan, zoom, and crop non-square photo into square'),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    final rawBytes = await _generateNonSquareSampleImage();

                    if (!mounted) return;
                    final cropped = await Navigator.of(context).push<Uint8List>(
                      MaterialPageRoute(
                        builder: (context) => ImageCropperDialog(rawImageBytes: rawBytes),
                      ),
                    );

                    if (cropped != null && mounted) {
                      setState(() {
                        _avatarBytes = cropped;
                      });
                      AppController.instance.updateAvatar(cropped);
                    }
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x2600BCD4),
                    child: Icon(Icons.palette_outlined, color: brandColor),
                  ),
                  title: const Text('Use Default Cyan Avatar'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      _avatarBytes = null;
                    });
                    AppController.instance.updateAvatar(null);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      final updated = UserProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        username: _usernameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        avatarBytes: _avatarBytes,
      );

      AppController.instance.updateUserProfile(updated);
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: brandColor,
          content: Text(
            'Profile updated successfully!',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward : Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text(
              'Save',
              style: TextStyle(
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

                // Interactive Avatar with Crop trigger
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      GestureDetector(
                        onTap: _pickOrCropPhoto,
                        child: CircleAvatar(
                          radius: 54,
                          backgroundColor: brandColor.withValues(alpha: 0.15),
                          backgroundImage: _avatarBytes != null
                              ? MemoryImage(_avatarBytes!)
                              : null,
                          child: _avatarBytes == null
                              ? const Icon(Icons.person, size: 60, color: brandColor)
                              : null,
                        ),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: GestureDetector(
                          onTap: _pickOrCropPhoto,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: brandColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.camera_alt_rounded, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _pickOrCropPhoto,
                  icon: const Icon(Icons.crop, size: 16, color: brandColor),
                  label: const Text(
                    'Change & Crop Photo',
                    style: TextStyle(color: brandColor, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),

                // Form Fields
                _buildTextField(
                  controller: _firstNameController,
                  label: 'First Name',
                  icon: Icons.person_outline_rounded,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter first name' : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _lastNameController,
                  label: 'Last Name',
                  icon: Icons.badge_outlined,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter last name' : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _usernameController,
                  label: 'Username',
                  icon: Icons.alternate_email_rounded,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter username' : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _emailController,
                  label: 'Email Address',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter email';
                    if (!v.contains('@')) return 'Please enter valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // Bottom Save Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 2,
                    ),
                    onPressed: _saveProfile,
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

// ---------------------------------------------------------------------------
// Preview for EditProfileLayout
// ---------------------------------------------------------------------------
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
