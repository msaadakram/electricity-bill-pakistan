import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Shared motion vocabulary for the app.
///
/// Every helper in this file returns the untouched child once its motion has
/// finished, so animations never change the resting layout of the app.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 170);

  static const medium = Duration(milliseconds: 300);

  static const slow = Duration(milliseconds: 440);

  static const slower = Duration(milliseconds: 680);

  static const stagger = Duration(milliseconds: 55);

  static const enter = Curves.easeOutCubic;

  static const exit = Curves.easeInCubic;

  static const emphasized = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Ambient (never ending) motion is switched off while automated tests run
  /// so that golden captures stay deterministic.
  static bool? ambientOverride;

  /// The one shot launch reveal is switched off while automated tests run so
  /// that golden captures start on the settled home screen.
  static bool? launchOverride;

  static bool get ambient => ambientOverride ?? !_automatedTests;

  static bool get launch => launchOverride ?? !_automatedTests;

  static bool get _automatedTests =>
      Platform.environment.containsKey('FLUTTER_TEST');
}

/// Fades and slides a child into place once, optionally after a delay.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.slow,
    this.offset = const Offset(0, 0.08),
    this.curve = AppMotion.enter,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final Curve curve;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + widget.duration;
    _controller = AnimationController(vsync: this, duration: total)
      ..addStatusListener(_handleStatus);
    final begin = widget.delay.inMicroseconds / total.inMicroseconds;
    _animation = _controller.drive(
      CurveTween(curve: Interval(begin, 1, curve: widget.curve)),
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
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: widget.offset,
          end: Offset.zero,
        ).animate(_animation),
        child: widget.child,
      ),
    );
  }
}

/// Fades a child in the first time it scrolls into the viewport.
///
/// The reveal only changes opacity, never geometry, so it cannot shift the
/// scroll position of the surrounding page.
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    required this.child,
    this.duration = AppMotion.slow,
    this.curve = AppMotion.enter,
    this.onReveal,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final Curve curve;
  final VoidCallback? onReveal;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  ScrollableState? _scrollable;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = _controller.drive(CurveTween(curve: widget.curve));
    WidgetsBinding.instance.addPostFrameCallback((_) => _evaluate());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scrollable = Scrollable.maybeOf(context);
    if (identical(scrollable, _scrollable)) {
      return;
    }
    _scrollable?.position.removeListener(_evaluate);
    _scrollable = scrollable;
    _scrollable?.position.addListener(_evaluate);
  }

  @override
  void dispose() {
    _scrollable?.position.removeListener(_evaluate);
    _controller.dispose();
    super.dispose();
  }

  void _evaluate() {
    if (_revealed || !mounted) {
      return;
    }
    final scrollable = _scrollable;
    if (scrollable == null || !scrollable.position.hasContentDimensions) {
      _reveal();
      return;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      return;
    }
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) {
      _reveal();
      return;
    }
    final reveal = viewport.getOffsetToReveal(box, 0.0);
    final position = scrollable.position;
    if (reveal.offset < position.pixels + position.viewportDimension) {
      _reveal();
    }
  }

  void _reveal() {
    if (_revealed) {
      return;
    }
    _revealed = true;
    widget.onReveal?.call();
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _animation, child: widget.child);
  }
}

/// Shrinks a child slightly while it is held down.
class PressableScale extends StatefulWidget {
  const PressableScale({
    required this.child,
    this.pressedScale = 0.97,
    this.duration = AppMotion.fast,
    super.key,
  });

  final Widget child;
  final double pressedScale;
  final Duration duration;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_handleStatus);
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted && _active) {
      setState(() => _active = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() {
    if (!mounted) {
      return;
    }
    setState(() => _active = true);
    _controller.forward();
  }

  void _release() {
    if (!mounted) {
      return;
    }
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _press(),
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final scale = 1 - (1 - widget.pressedScale) * _controller.value;
          return Transform.scale(scale: scale, child: child);
        },
      ),
    );
  }
}

/// Counts a number up whenever the value changes.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    required this.value,
    this.style,
    this.suffix = '',
    this.duration = AppMotion.medium,
    super.key,
  });

  final int value;
  final TextStyle? style;
  final String suffix;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: AppMotion.emphasized,
      builder: (context, animated, child) {
        return Text('${animated.round()}$suffix', style: style);
      },
    );
  }
}

/// Route that fades and lifts the next screen into place.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: AppMotion.medium,
        reverseTransitionDuration: AppMotion.fast,
        pageBuilder: (context, animation, secondaryAnimation) => builder(context),
        transitionsBuilder:
            (context, animation, secondaryAnimation, child) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: AppMotion.emphasized,
                reverseCurve: AppMotion.exit,
              );
              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                ),
              );
            },
      );
}

/// Drifts a child along a slow elliptical path.
class AmbientDrift extends StatefulWidget {
  const AmbientDrift({
    required this.child,
    this.amplitude = 12,
    this.period = const Duration(seconds: 9),
    this.phase = 0,
    super.key,
  });

  final Widget child;
  final double amplitude;
  final Duration period;
  final double phase;

  @override
  State<AmbientDrift> createState() => _AmbientDriftState();
}

class _AmbientDriftState extends State<AmbientDrift>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (!AppMotion.ambient) {
      return;
    }
    _controller = AnimationController(vsync: this, duration: widget.period)
      ..repeat();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: controller,
      child: widget.child,
      builder: (context, child) {
        final angle = (controller.value + widget.phase) * 2 * math.pi;
        return Transform.translate(
          offset: Offset(
            math.sin(angle) * widget.amplitude,
            math.cos(angle) * widget.amplitude * 0.55,
          ),
          child: child,
        );
      },
    );
  }
}

/// Breathes a child by scaling it gently up and down.
class AmbientPulse extends StatefulWidget {
  const AmbientPulse({
    required this.child,
    this.period = const Duration(milliseconds: 1800),
    this.minScale = 0.8,
    this.maxScale = 1.25,
    super.key,
  });

  final Widget child;
  final Duration period;
  final double minScale;
  final double maxScale;

  @override
  State<AmbientPulse> createState() => _AmbientPulseState();
}

class _AmbientPulseState extends State<AmbientPulse>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (!AppMotion.ambient) {
      return;
    }
    _controller = AnimationController(vsync: this, duration: widget.period)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: controller,
      child: widget.child,
      builder: (context, child) {
        final scale = widget.minScale +
            (widget.maxScale - widget.minScale) * controller.value;
        return Transform.scale(scale: scale, child: child);
      },
    );
  }
}

/// Slides a child forward while it is held down.
class PressableSlide extends StatefulWidget {
  const PressableSlide({
    required this.child,
    this.offset = 3,
    this.duration = AppMotion.fast,
    super.key,
  });

  final Widget child;
  final double offset;
  final Duration duration;

  @override
  State<PressableSlide> createState() => _PressableSlideState();
}

class _PressableSlideState extends State<PressableSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_handleStatus);
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted && _active) {
      setState(() => _active = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() {
    if (!mounted) {
      return;
    }
    setState(() => _active = true);
    _controller.forward();
  }

  void _release() {
    if (!mounted) {
      return;
    }
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _press(),
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(widget.offset * _controller.value, 0),
            child: child,
          );
        },
      ),
    );
  }
}
