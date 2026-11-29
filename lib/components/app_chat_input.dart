import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';

/// Unified chat input component for Support Tickets, AI Assistant, and Chat
/// screens.
///
/// Features:
/// - Sits flush on bottom zero without redundant stacked padding.
/// - Starts at 1 line (44px pill) vertically centered with the 44x44 circular
///   send button, expanding dynamically up to 4 lines on newline input.
/// - Adaptive light/dark backgrounds and borders aligned with responsive
///   message list boundaries.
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

  /// Optional custom horizontal padding. If null, matches
  /// [AppResponsive.horizontalPadding].
  final double? horizontalPadding;

  /// Whether to apply bottom safe area padding. Defaults to true.
  final bool bottomSafeArea;

  /// Whether the assistant is currently streaming a response.
  final bool isStreaming;

  /// Callback invoked when the user taps the stop button while [isStreaming].
  final VoidCallback? onStop;

  /// Optional maximum character length enforced by the text field.
  final int? maxLength;

  /// Optional stop button tooltip.
  final String? stopTooltip;

  /// Optional send button tooltip.
  final String? sendTooltip;

  /// Optional key attached to the inner [TextField].
  final Key? inputKey;

  /// Optional key attached to the send action button.
  final Key? sendButtonKey;

  /// Whether a message submission is currently in flight.
  final bool isSending;

  /// Keyboard action button behavior. Defaults to [TextInputAction.newline]
  /// so pressing Enter inserts a newline and grows the input up to 4 lines.
  final TextInputAction textInputAction;

  /// Optional compact toolbar rendered directly above the composer input row.
  final Widget? topToolbar;

  /// Optional override for outer composer bar background color.
  final Color? backgroundColor;

  /// Optional override for outer composer bar top border color.
  final Color? borderColor;

  /// Optional override for inner pill input background color.
  final Color? inputBackgroundColor;

  /// Optional override for inner pill input border color.
  final Color? inputBorderColor;

  /// Optional override for the circular send button background color.
  final Color? sendButtonColor;

  /// Optional override for the circular send icon/spinner color.
  final Color? sendIconColor;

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
    this.isStreaming = false,
    this.onStop,
    this.maxLength,
    this.stopTooltip,
    this.sendTooltip,
    this.inputKey,
    this.sendButtonKey,
    this.isSending = false,
    this.textInputAction = TextInputAction.newline,
    this.topToolbar,
    this.backgroundColor,
    this.borderColor,
    this.inputBackgroundColor,
    this.inputBorderColor,
    this.sendButtonColor,
    this.sendIconColor,
  });

  void _submit() {
    if (!enabled || isStreaming || isSending) return;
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

    final showStop = isStreaming && onStop != null;
    final isMultilineNewline = textInputAction == TextInputAction.newline;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: borderColor ??
                (isDark ? const Color(0xFF2C394A) : Colors.grey.shade200),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: bottomSafeArea,
        minimum: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            hPadding,
            topToolbar != null ? 6 : 8,
            hPadding,
            8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (topToolbar != null) ...[
                topToolbar!,
                const SizedBox(height: 6),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: inputBackgroundColor ??
                            (isDark
                                ? const Color(0xFF1E2630)
                                : Colors.grey.shade100),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: inputBorderColor ??
                              (isDark
                                  ? const Color(0xFF2C394A)
                                  : Colors.grey.shade300),
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        heightFactor: 1.0,
                        child: TextField(
                          key: inputKey,
                          controller: controller,
                          focusNode: focusNode,
                          enabled: enabled,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: maxLength,
                          keyboardType: isMultilineNewline
                              ? TextInputType.multiline
                              : TextInputType.text,
                          textInputAction: textInputAction,
                          textAlignVertical: TextAlignVertical.center,
                          onSubmitted:
                              isMultilineNewline ? null : (_) => _submit(),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 14,
                            height: 1.35,
                          ),
                          decoration: InputDecoration(
                            hintText: hintText,
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 14,
                              height: 1.35,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            counterText: '',
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 11),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: Material(
                      color: showStop
                          ? (isDark
                              ? Colors.red.shade400
                              : Colors.red.shade600)
                          : (sendButtonColor ?? brandColor),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: isSending
                          ? Center(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: sendIconColor ?? Colors.white,
                                ),
                              ),
                            )
                          : IconButton(
                              key: sendButtonKey,
                              constraints: const BoxConstraints.tightFor(
                                width: 44,
                                height: 44,
                              ),
                              padding: EdgeInsets.zero,
                              tooltip: showStop ? stopTooltip : sendTooltip,
                              icon: Icon(
                                showStop
                                    ? Icons.stop_rounded
                                    : Icons.send_rounded,
                                color: showStop
                                    ? Colors.white
                                    : (sendIconColor ?? Colors.white),
                                size: showStop ? 20 : 19,
                              ),
                              onPressed: showStop
                                  ? onStop
                                  : (enabled ? _submit : null),
                            ),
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
}
