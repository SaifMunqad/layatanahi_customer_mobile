import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

/// The role/type of toast determining its background color and icon.
enum ToastType {
  success,
  error,
  info,
}

class AppToastData {
  final int id;
  final String message;
  final ToastType type;
  final Duration duration;

  const AppToastData({
    required this.id,
    required this.message,
    required this.type,
    required this.duration,
  });
}

/// Global top-sliding toast notification system.
///
/// Features:
/// - Slides in from the top of the screen and returns to the top after 4 seconds.
/// - Callable from anywhere without a BuildContext:
///   * [AppToast.show]
///   * [AppToast.success]
///   * [AppToast.error]
///   * [AppToast.info]
///   * [AppToast.fromResponse]
/// - Theme-adaptive 40% opacity styling with glassmorphic backdrop blur:
///   * Success: Green with 40% opacity.
///   * Error: Red with 40% opacity.
///   * Info: White with 40% opacity in dark theme, Dark with 40% opacity in light theme.
/// - Truncated to 1 line with ellipsis (`...`) by default; long-press expands to show
///   the full message and pauses the auto-dismiss timer.
/// - Dismissible via tap or upward swipe.
class AppToast {
  AppToast._();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Global notifier watched by [AppToastHost].
  static final ValueNotifier<AppToastData?> toastNotifier = ValueNotifier<AppToastData?>(null);

  /// Trigger a toast notification.
  static void show({
    required String message,
    ToastType type = ToastType.info,
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) return;

    // Post to the global notifier (works regardless of whether context is provided)
    toastNotifier.value = AppToastData(
      id: DateTime.now().microsecondsSinceEpoch,
      message: cleanMessage,
      type: type,
      duration: duration,
    );
  }

  /// Convenience method for Success toasts (Green 40% opacity).
  static void success(
    String message, {
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(message: message, type: ToastType.success, context: context, duration: duration);
  }

  /// Convenience method for Error toasts (Red 40% opacity).
  static void error(
    String message, {
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(message: message, type: ToastType.error, context: context, duration: duration);
  }

  /// Convenience method for Info toasts (White 40% on dark, Dark 40% on light).
  static void info(
    String message, {
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(message: message, type: ToastType.info, context: context, duration: duration);
  }

  /// Parses endpoint response objects or Maps:
  /// - `sucess: true` or `success: true` -> triggers Success toast
  /// - `error: true` -> triggers Error toast
  /// - `info: true` -> triggers Info toast
  /// - `message` or `msg` -> the displayed string
  static void fromResponse(
    dynamic response, {
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    if (response == null) return;

    if (response is Map) {
      final message = (response['message'] ?? response['msg'] ?? '').toString().trim();
      if (message.isEmpty) return;

      final isSuccess = response['success'] == true || response['sucess'] == true;
      final isError = response['error'] == true;
      final isInfo = response['info'] == true;

      if (isError) {
        error(message, context: context, duration: duration);
      } else if (isSuccess) {
        success(message, context: context, duration: duration);
      } else if (isInfo) {
        info(message, context: context, duration: duration);
      } else {
        final status = response['status']?.toString().toLowerCase();
        if (status == 'success' || status == 'ok') {
          success(message, context: context, duration: duration);
        } else if (status == 'error' || status == 'fail' || status == 'failed') {
          error(message, context: context, duration: duration);
        } else {
          info(message, context: context, duration: duration);
        }
      }
    }
  }

  /// Dismisses any currently visible toast.
  static void dismiss() {
    toastNotifier.value = null;
  }
}

/// Global Toast Host Widget.
///
/// Place this in [MaterialApp.builder] so that toasts are displayed reliably
/// above all screens, routes, dialogs, and modal bottom sheets.
class AppToastHost extends StatefulWidget {
  final Widget child;

  const AppToastHost({super.key, required this.child});

  @override
  State<AppToastHost> createState() => _AppToastHostState();
}

class _AppToastHostState extends State<AppToastHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  AppToastData? _currentToast;
  Timer? _dismissTimer;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    // Slide in from top (above viewport) to top safe area
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    AppToast.toastNotifier.addListener(_onToastChanged);
  }

  void _onToastChanged() {
    final newToast = AppToast.toastNotifier.value;
    if (!mounted) return;

    if (newToast == null) {
      _dismiss();
      return;
    }

    _dismissTimer?.cancel();
    setState(() {
      _currentToast = newToast;
      _isExpanded = false;
    });

    _animController.forward(from: 0.0);
    _startDismissTimer(newToast.duration);
  }

  void _startDismissTimer(Duration duration) {
    _dismissTimer?.cancel();
    _dismissTimer = Timer(duration, () {
      _dismiss();
    });
  }

  void _dismiss() {
    _dismissTimer?.cancel();
    if (!mounted || _currentToast == null) return;

    _animController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _currentToast = null;
          _isExpanded = false;
        });
      }
    });
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });

    // If user expands full text on long-press, pause auto-dismiss so they can read comfortably
    if (_isExpanded) {
      _dismissTimer?.cancel();
    } else if (_currentToast != null) {
      _startDismissTimer(_currentToast!.duration);
    }
  }

  @override
  void dispose() {
    AppToast.toastNotifier.removeListener(_onToastChanged);
    _dismissTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top > 0 ? mediaQuery.padding.top + 8 : 16.0;
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final screenWidth = mediaQuery.size.width;

    // Minimum and maximum width constraints so toast is never full screen width
    const minToastWidth = 200.0;
    final maxToastWidth = (screenWidth > 600 ? 460.0 : screenWidth - 32.0).clamp(minToastWidth, 520.0);

    return Directionality(
      textDirection: textDirection,
      child: Stack(
        children: [
          widget.child,
          if (_currentToast != null)
            Positioned(
              top: topPadding,
              left: 16,
              right: 16,
              child: Align(
                alignment: Alignment.topCenter,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: minToastWidth,
                        maxWidth: maxToastWidth,
                      ),
                      child: _buildToastCard(_currentToast!, isDark),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToastCard(AppToastData toast, bool isDark) {
    // Toast colors per specifications:
    // Success: Green with 40% opacity (0x66 = 40%)
    // Error: Red with 40% opacity
    // Info:
    //   * Dark theme: White with 40% opacity
    //   * Light theme: Dark with 40% opacity
    Color bgColor;
    Color borderColor;
    Color fgColor;
    IconData icon;

    switch (toast.type) {
      case ToastType.success:
        bgColor = const Color(0x662E7D32); // Green with 40% opacity
        borderColor = const Color(0x994CAF50);
        fgColor = Colors.white;
        icon = Icons.check_circle_rounded;
        break;
      case ToastType.error:
        bgColor = const Color(0x66C62828); // Red with 40% opacity
        borderColor = const Color(0x99EF5350);
        fgColor = Colors.white;
        icon = Icons.error_rounded;
        break;
      case ToastType.info:
        if (isDark) {
          bgColor = const Color(0x66FFFFFF); // White with 40% opacity on dark theme
          borderColor = const Color(0x99FFFFFF);
          fgColor = Colors.white;
          icon = Icons.info_outline_rounded;
        } else {
          bgColor = const Color(0x661B232D); // Dark with 40% opacity on light theme
          borderColor = const Color(0x991B232D);
          fgColor = Colors.white;
          icon = Icons.info_outline_rounded;
        }
        break;
    }

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: _dismiss,
        onLongPress: _toggleExpanded,
        onVerticalDragUpdate: (details) {
          // Swipe up to dismiss immediately back to top
          if (details.primaryDelta != null && details.primaryDelta! < -4) {
            _dismiss();
          }
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    _isExpanded ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: _isExpanded ? 2.0 : 0.0),
                    child: Icon(icon, color: fgColor, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    fit: FlexFit.loose,
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            toast.message,
                            maxLines: _isExpanded ? null : 1,
                            overflow: _isExpanded
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                            style: TextStyle(
                              color: fgColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          if (_isExpanded) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Long-pressed • Tap or swipe up to dismiss',
                              style: TextStyle(
                                color: fgColor.withValues(alpha: 0.75),
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  // 'X' button is only displayed in full toast view (when user holds/expands the toast)
                  if (_isExpanded) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _dismiss,
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.close_rounded,
                          color: fgColor.withValues(alpha: 0.8),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
