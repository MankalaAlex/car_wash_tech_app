// my_new_app/lib/app/views/splash_screen_view.dart
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:lottie/lottie.dart';

import '../controllers/splash_screen_controller.dart';
import '../theme/app_theme.dart';

/// Splash screen driven by `assets/animations/washgate-splash.json`.
///
/// There is NO hard-coded splash duration: the Lottie animation is played
/// exactly once and the navigation is triggered only when it reaches its last
/// frame (see [SplashScreenController.onAnimationFinished]).
class SplashScreenView extends GetView<SplashScreenController> {
  const SplashScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final customTheme = CustomTheme.of(context);

    return Scaffold(
      backgroundColor: customTheme.bgColor,
      body: SizedBox.expand(
        child: _SplashAnimation(onFinished: controller.onAnimationFinished),
      ),
    );
  }
}

class _SplashAnimation extends StatefulWidget {
  const _SplashAnimation({required this.onFinished});

  /// Invoked once, when the animation reached its last frame (or when it could
  /// not be played at all).
  final VoidCallback onFinished;

  @override
  State<_SplashAnimation> createState() => _SplashAnimationState();
}

class _SplashAnimationState extends State<_SplashAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(vsync: this)
    ..addStatusListener(_onAnimationStatus);

  /// `true` once the animation reported completion, so the navigation is
  /// triggered exactly once.
  bool _finished = false;

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _finish();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    debugPrint('[SPLASH] ✓ Animation finished - navigating');
    widget.onFinished();
  }

  void _play(LottieComposition composition) {
    if (!mounted) return;
    debugPrint('[SPLASH] Lottie loaded (duration: ${composition.duration})');
    _animation
      ..duration = composition.duration
      ..value = 0
      ..forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/animations/washgate-splash.json',
      controller: _animation,
      fit: BoxFit.contain,
      alignment: Alignment.center,
      onLoaded: _play,
      errorBuilder: (context, error, stackTrace) {
        // Never block the user on a broken animation: keep the static splash
        // image and let the controller navigate right away.
        debugPrint('[SPLASH] ✗ Lottie failed to load: $error');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _finish();
        });
        return Image.asset('assets/car_tech/splash.png', fit: BoxFit.cover);
      },
    );
  }
}
