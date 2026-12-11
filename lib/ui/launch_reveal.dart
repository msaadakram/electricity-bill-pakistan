import 'dart:async';

import 'package:flutter/material.dart';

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
    // Decode the brand mark during the first frames so the opening screen
    // never shows an empty placeholder where the logo should be.
    unawaited(
      precacheImage(const AssetImage('assets/images/brand_mark.png'), context),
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
    final markOpacity = Curves.easeOut.transform(_span(progress, 0.00, 0.26));
    final markScale =
        0.78 + 0.22 * Curves.easeOutBack.transform(_span(progress, 0.00, 0.54));
    final halo = Curves.easeOutCubic.transform(_span(progress, 0.08, 0.62));
    final wordOpacity = Curves.easeOut.transform(_span(progress, 0.20, 0.48));
    final wordSlide =
        12 * (1 - Curves.easeOutCubic.transform(_span(progress, 0.20, 0.52)));
    final rule = Curves.easeOutCubic.transform(_span(progress, 0.06, 0.58));

    return ColoredBox(
      // Pure white (see class doc): neutral on every display and seamless
      // with the native splash, whose window background is now white too.
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 132,
              height: 132,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: (1 - halo) * 0.5,
                    child: Container(
                      width: 96 + 32 * halo,
                      height: 96 + 32 * halo,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [AppColors.mint, Colors.white],
                        ),
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: markOpacity,
                    child: Transform.scale(
                      scale: markScale,
                      child: Image.asset(
                        'assets/images/brand_mark.png',
                        width: 84,
                        height: 84,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Opacity(
              opacity: wordOpacity,
              child: Transform.translate(
                offset: Offset(0, wordSlide),
                // Scale down instead of wrapping at large system text sizes
                // so the one-line brand word never breaks across lines.
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'ELECTRICITY BILL PAKISTAN',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.4,
                      color: AppColors.forest,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Opacity(
              opacity: wordOpacity,
              child: Container(
                width: 132,
                height: 3,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: rule,
                  child: Container(
                    decoration: BoxDecoration(
                      // primaryText stays this visible on white (5.9:1);
                      // primary was only 2.4:1.
                      color: AppColors.primaryText,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
