import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Global toast overlay host widget.
///
/// Place this in [MaterialApp.builder] so that toasts render reliably above all
/// screens, routes, dialogs, and modal bottom sheets.
class AppToastHost extends StatefulWidget {
  /// Child widget tree rendered beneath active toast banners.
  final Widget child;

  /// Creates an [AppToastHost].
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
    _dismissTimer = Timer(duration, _dismiss);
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

    // Pause auto-dismiss when expanded so the user can read the full message.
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
    final topPadding =
        mediaQuery.padding.top > 0 ? mediaQuery.padding.top + 8 : 16.0;
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final screenWidth = mediaQuery.size.width;

    const minToastWidth = 200.0;
    final maxToastWidth = (screenWidth > 600 ? 460.0 : screenWidth - 32.0)
        .clamp(minToastWidth, 520.0);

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
    final Color bgColor;
    final Color borderColor;
    const fgColor = Colors.white;
    final IconData icon;

    switch (toast.type) {
      case ToastType.success:
        bgColor = const Color(0x662E7D32);
        borderColor = const Color(0x994CAF50);
        icon = Icons.verified_rounded;
        break;
      case ToastType.error:
        bgColor = const Color(0x66C62828);
        borderColor = const Color(0x99EF5350);
        icon = Icons.error_rounded;
        break;
      case ToastType.info:
        if (isDark) {
          bgColor = const Color(0x66FFFFFF);
          borderColor = const Color(0x99FFFFFF);
        } else {
          bgColor = const Color(0x661B232D);
          borderColor = const Color(0x991B232D);
        }
        icon = Icons.info_outline_rounded;
        break;
    }

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: _dismiss,
        onLongPress: _toggleExpanded,
        onVerticalDragUpdate: (details) {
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
                crossAxisAlignment: _isExpanded
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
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
