import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';

/// Unified chat input component for AI Assistant and Business Branch chat screens.
///
/// Features:
/// - Sits flush on bottom zero without redundant stacked padding.
/// - Pill-shaped text input with adaptive light/dark backgrounds and borders.
/// - Brand-accented circular send button.
/// - Automatically aligns horizontal size with responsive message list boundaries.
/// - Supports both keyboard 'Enter/Send' action and button tap.
class AppChatInput extends StatelessWidget {
  /// Controller managing the text being edited.
  final TextEditingController controller;

  /// Optional focus node for managing keyboard focus.
  final FocusNode? focusNode;

  /// Placeholder hint text.
  final String hintText;

  /// Callback invoked when a message is sent.
  final ValueChanged<String> onSend;

  /// Brand accent color. Defaults to [Colors.cyan].
  final Color brandColor;

  /// Whether the input is active.
  final bool enabled;

  /// Optional custom horizontal padding. If null, matches [AppResponsive.horizontalPadding].
  final double? horizontalPadding;

  /// Whether to apply bottom safe area padding. Defaults to true.
  final bool bottomSafeArea;

  const AppChatInput({
    super.key,
    required this.controller,
    this.focusNode,
    this.hintText = 'Type a message...',
    required this.onSend,
    this.brandColor = Colors.cyan,
    this.enabled = true,
    this.horizontalPadding,
    this.bottomSafeArea = true,
  });

  void _submit() {
    final text = controller.text.trim();
    if (text.isNotEmpty) {
      onSend(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hPadding = horizontalPadding ??
        AppResponsive.horizontalPadding(context, defaultPadding: 16.0);

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: bottomSafeArea,
        minimum: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPadding, 8, hPadding, 8),
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
                  ),
                ),
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _submit(),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 20,
              backgroundColor: brandColor,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                onPressed: enabled ? _submit : null,
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
