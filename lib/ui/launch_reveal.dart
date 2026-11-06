import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'motion.dart';

/// Branded reveal that plays once when the app is opened.
///
/// The overlay uses the same mint background as the native splash screen, so
/// the hand over from the platform splash to the first Flutter frame is
/// seamless. The reveal is skipped while automated tests run, which keeps the
/// golden captures pixel identical.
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

  @override
  void initState() {
    super.initState();
    _enabled = AppMotion.launch;
    if (!_enabled) {
      return;
    }
    _controller = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener(_handleStatus);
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
        final contentOpacity = Curves.easeOut.transform(
          _span(t, 0.56, 0.92),
        );
        final contentScale = 1.045 -
            0.045 * Curves.easeOutCubic.transform(_span(t, 0.50, 0.96));
        final overlayOpacity = 1 -
            Curves.easeInCubic.transform(_span(t, 0.56, 0.90));
        return Stack(
          children: [
            Opacity(
              opacity: contentOpacity,
              child: Transform.scale(scale: contentScale, child: child),
            ),
            if (!_done)
              Positioned.fill(
                child: Opacity(
                  opacity: overlayOpacity,
                  child: _LaunchOverlay(progress: t),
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
    final markScale = 0.78 +
        0.22 * Curves.easeOutBack.transform(_span(progress, 0.00, 0.54));
    final halo = Curves.easeOutCubic.transform(_span(progress, 0.08, 0.62));
    final wordOpacity = Curves.easeOut.transform(_span(progress, 0.20, 0.48));
    final wordSlide = 12 *
        (1 - Curves.easeOutCubic.transform(_span(progress, 0.20, 0.52)));
    final rule = Curves.easeOutCubic.transform(_span(progress, 0.06, 0.58));

    return ColoredBox(
      color: AppColors.background,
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
                          colors: [AppColors.mint, AppColors.background],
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
                child: const Text(
                  'ELECTRICITY BILL PAKISTAN',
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
                      color: AppColors.primary,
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
