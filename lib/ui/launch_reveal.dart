import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'app_theme.dart';
import 'motion.dart';

/// Branded reveal that plays once when the app is opened.
///
/// The overlay uses the same plain white background as the native splash
/// screen, so the hand over from the platform splash to the first Flutter
/// frame is seamless and reads neutral (the previous pale cream-mint
/// `#F2FAF4` looked yellowish on warm displays and made the opening
/// screen look like a blank yellow flash). The reveal is skipped while
/// automated tests run, which keeps the golden captures pixel identical.
class LaunchReveal extends StatefulWidget {
  const LaunchReveal({required this.child, super.key});

  final Widget child;

  @override
  State<LaunchReveal> createState() => _LaunchRevealState();
}

class _LaunchRevealState extends State<LaunchReveal>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 1150);

  late final bool _enabled;
  late final AnimationController _controller;
  bool _done = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    // Decided here rather than initState so the system reduced-motion
    // setting can skip the reveal entirely.
    _enabled = AppMotion.launch && !MediaQuery.disableAnimationsOf(context);
    if (!_enabled) {
      return;
    }
    _controller = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener(_handleStatus);
    // Decode the splash artwork during the first frames so the opening
    // screen never flashes an empty background.
    unawaited(
      precacheImage(const AssetImage('assets/images/splash_a.jpg'), context),
    );
    _controller.forward();
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && !_done) {
      setState(() => _done = true);
    }
  }

  @override
  void dispose() {
    if (_enabled) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        // Content starts appearing and the overlay starts fading much
        // earlier than the mark animation ends, so the home screen is
        // readable well before the reveal completes instead of looking
        // blank/washed-out until the very end.
        final contentOpacity = Curves.easeOut.transform(_span(t, 0.30, 0.68));
        final contentScale =
            1.045 - 0.045 * Curves.easeOutCubic.transform(_span(t, 0.28, 0.72));
        final overlayOpacity =
            1 - Curves.easeInCubic.transform(_span(t, 0.32, 0.64));
        return Stack(
          children: [
            Opacity(
              opacity: contentOpacity,
              child: Transform.scale(scale: contentScale, child: child),
            ),
            // Remove the overlay (and its AbsorbPointer) as soon as it has
            // fully faded instead of blocking touches/scroll until the
            // controller formally completes.
            if (!_done && overlayOpacity > 0)
              Positioned.fill(
                child: AbsorbPointer(
                  child: Opacity(
                    opacity: overlayOpacity,
                    child: _LaunchOverlay(progress: t),
                  ),
                ),
              ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _LaunchOverlay extends StatelessWidget {
  const _LaunchOverlay({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    // Mirrors the original splash screen: splash artwork background, a
    // white title band sliding in, then the looping lightning Lottie
    // fading in behind it (the original starts the animation when the
    // title slide finishes).
    final bandOpacity = Curves.easeOut.transform(_span(progress, 0.00, 0.26));
    final bandSlide =
        24 * (1 - Curves.easeOutCubic.transform(_span(progress, 0.00, 0.30)));
    final lottieOpacity = Curves.easeOut.transform(_span(progress, 0.26, 0.54));

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/splash_a.jpg', fit: BoxFit.cover),
        Opacity(
          opacity: 0.2 * lottieOpacity,
          child: Lottie.asset(
            'assets/lottie/lightening2.json',
            fit: BoxFit.cover,
            repeat: true,
          ),
        ),
        Center(
          child: Opacity(
            opacity: bandOpacity,
            child: Transform.translate(
              offset: Offset(0, bandSlide),
              child: Container(
                width: double.infinity,
                height: 120,
                color: Colors.white.withValues(alpha: 0.8),
                alignment: Alignment.center,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Electricity Bill Viewer',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: AppTheme.displayFont,
                        fontSize: 30,
                        color: AppColors.primary,
                      ),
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

double _span(double value, double begin, double end) {
  if (value <= begin) {
    return 0;
  }
  if (value >= end) {
    return 1;
  }
  return (value - begin) / (end - begin);
}
