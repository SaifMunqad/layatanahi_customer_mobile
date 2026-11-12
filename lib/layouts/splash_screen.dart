import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/app_layout.dart';
import 'package:layatanahi_mobile/widgets/layatanahi_logo.dart';

/// Animated Splash Screen shown when opening the app.
///
/// Features:
/// - Replaces any blank or black screen during app startup with an animated
///   centered Layatanahi infinity logo.
/// - Smooth pulse, scale, and fade entrance animations.
/// - Matches the theme background color and synchronizes Android navigation
///   and multi-tasking bar background colors.
/// - Seamlessly transitions into [AppLayout] upon completion.
class SplashScreen extends StatefulWidget {
  final Widget? nextScreen;
  final Duration duration;

  const SplashScreen({
    super.key,
    this.nextScreen,
    this.duration = const Duration(milliseconds: 1400),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _timer;
  Timer? _fallbackTimer;
  bool _hasNavigated = false;

  static const Color brandColor = Colors.cyan;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.6, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 40,
      ),
    ]).animate(_controller);

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeIn),
    );

    _controller.forward();

    // Primary navigation timer
    _timer = Timer(widget.duration, _navigateToNext);
    // Safety fallback: guarantee navigation even if the app was backgrounded or delayed
    _fallbackTimer = Timer(widget.duration + const Duration(milliseconds: 1500), _navigateToNext);
  }

  void _navigateToNext() {
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;
    _timer?.cancel();
    _fallbackTimer?.cancel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = widget.nextScreen ?? const AppLayout();

      try {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 400),
            pageBuilder: (context, animation, secondaryAnimation) => target,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      } catch (e) {
        // Fallback to standard pushReplacement or push
        try {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => target),
          );
        } catch (_) {
          try {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => target),
            );
          } catch (_) {}
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fallbackTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark ||
        AppController.instance.themeMode == ThemeMode.dark;
    final scaffoldBg = theme.scaffoldBackgroundColor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: scaffoldBg,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: scaffoldBg,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _navigateToNext,
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: LayatanahiLogo(
                      size: 40,
                      color: isDark ? Colors.white : brandColor,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
