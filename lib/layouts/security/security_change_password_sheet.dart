import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Displays the modal sheet allowing the user to update their account password.
Future<void> showChangePasswordBottomSheet(
  BuildContext context, {
  required Color brandColor,
  required VoidCallback onReloadSecurityData,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (bottomSheetCtx) {
      final isDark = Theme.of(bottomSheetCtx).brightness == Brightness.dark;
      final bg = isDark ? const Color(0xFF1B232D) : Colors.white;

      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(bottomSheetCtx).viewInsets.bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: Color(0x2600BCD4),
                      child: Icon(
                        Icons.lock_reset_rounded,
                        color: Colors.cyan,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Change Password',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(bottomSheetCtx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SharedChangePasswordContent(
                  brandColor: brandColor,
                  onSubmit: ({
                    required currentPassword,
                    required newPassword,
                    required confirmPassword,
                  }) async {
                    final res = await TwoFactorService.instance.updatePassword(
                      currentPassword: currentPassword,
                      newPassword: newPassword,
                      confirmPassword: confirmPassword,
                    );
                    if (!context.mounted || !bottomSheetCtx.mounted) {
                      return;
                    }
                    if (!res.isSuccess) {
                      throw AuthApiException(
                        res.message ?? 'Failed to update password.',
                        statusCode: res.statusCode,
                      );
                    }
                    Navigator.of(bottomSheetCtx).pop();
                    AppToast.success('Password updated successfully!');
                    onReloadSecurityData();
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
