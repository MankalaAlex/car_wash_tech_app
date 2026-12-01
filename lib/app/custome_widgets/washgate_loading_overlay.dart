import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Full-screen "WashGate" loading overlay.
///
/// The screen underneath stays alive (controllers, typed text, scroll position
/// and the keyboard all survive), it is only *blurred a little bit*, and the
/// animation `assets/animations/washgate-loader.json` loops in the middle
/// while [visible] is `true`:
///
/// ```dart
/// Obx(
///   () => WashGateLoadingOverlay(
///     visible: controller.isLoading.value,
///     child: Scaffold(...),
///   ),
/// );
/// ```
///
/// Every dimension is derived from the current [MediaQuery] instead of fixed
/// pixels, so the loader keeps exactly the same visual weight on a small phone,
/// a normal phone and a large phone — nothing has to be tuned per device.
class WashGateLoadingOverlay extends StatelessWidget {
  const WashGateLoadingOverlay({
    super.key,
    required this.visible,
    required this.child,
    this.semanticsLabel,
    this.blockInteraction = true,
  });

  /// The looping loader animation (blue "washgate" drops).
  static const String animationAsset = 'assets/animations/washgate-loader.json';

  /// Loader size, as a fraction of the screen's shortest side.
  static const double _loaderScale = 0.32;

  /// Blur radius, as a fraction of the screen's shortest side, so the page is
  /// blurred by the same *relative* amount on every device.
  static const double _blurScale = 0.014;

  /// Light scrim painted over the blurred page so the blue loader stays legible
  /// on both bright and dark screens.
  static const Color _scrimColor = Color(0x99FFFFFF);

  /// Whether the overlay is currently shown.
  final bool visible;

  /// The screen the overlay is drawn on top of.
  final Widget child;

  /// Accessibility label announced while the overlay is visible.
  final String? semanticsLabel;

  /// When `true` (default) taps and scrolls on the page underneath are
  /// swallowed, so a loading screen can never trigger an action twice.
  final bool blockInteraction;

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    final blurSigma = shortestSide * _blurScale;
    final loaderSide = shortestSide * _loaderScale;

    return Stack(
      fit: StackFit.expand,
      children: [
        // ---- the page: blurred (and inert) while loading ----
        ClipRect(
          child: ImageFiltered(
            enabled: visible,
            imageFilter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
            child: IgnorePointer(
              ignoring: visible && blockInteraction,
              child: child,
            ),
          ),
        ),

        // ---- loader on top ----
        if (visible)
          Positioned.fill(
            child: AbsorbPointer(
              child: ColoredBox(
                color: _scrimColor,
                child: Center(
                  child: Semantics(
                    label: semanticsLabel,
                    liveRegion: true,
                    child: SizedBox.square(
                      dimension: loaderSide,
                      child: Lottie.asset(
                        animationAsset,
                        repeat: true,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
