import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'motion.dart';

class Eyebrow extends StatelessWidget {
  const Eyebrow(
    this.text, {
    this.color = AppColors.ink,
    this.size = 11,
    super.key,
  });

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTheme.eyebrow(color: color, size: size),
    );
  }
}

class DisplayLine {
  const DisplayLine(this.text, {this.color});

  final String text;
  final Color? color;
}

class DisplayHeading extends StatelessWidget {
  const DisplayHeading({
    required this.lines,
    this.size = 40,
    this.defaultColor = AppColors.ink,
    this.height = 0.96,
    this.letterSpacing = -1.5,
    super.key,
  });

  final List<DisplayLine> lines;
  final double size;
  final Color defaultColor;
  final double height;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in lines)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              line.text,
              maxLines: 1,
              softWrap: false,
              style: AppTheme.display(
                size: size,
                color: line.color ?? defaultColor,
                height: height,
                letterSpacing: letterSpacing,
              ),
            ),
          ),
      ],
    );
  }
}

class TickerStrip extends StatelessWidget {
  const TickerStrip({required this.items, this.height = 44, super.key});

  final List<String> items;
  final double height;

  List<Widget> _itemWidgets() {
    final children = <Widget>[];
    for (var index = 0; index < items.length; index++) {
      if (index > 0) {
        children.add(
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Icon(Icons.eco_rounded, size: 13, color: AppColors.primary),
          ),
        );
      }
      children.add(
        Text(
          items[index].toUpperCase(),
          style: const TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: Colors.white,
          ),
        ),
      );
    }
    return children;
  }

  @override
  Widget build(BuildContext context) {
    // The static scrolling strip is also the reduced-motion fallback: the
    // system "disable animations" setting turns the endless marquee into a
    // plain horizontally scrollable strip.
    if (!AppMotion.ambient || MediaQuery.disableAnimationsOf(context)) {
      return Container(
        height: height,
        color: AppColors.ink,
        alignment: Alignment.centerLeft,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(mainAxisSize: MainAxisSize.min, children: _itemWidgets()),
        ),
      );
    }
    return _MarqueeStrip(items: items, height: height);
  }
}

class _MarqueeStrip extends StatefulWidget {
  const _MarqueeStrip({required this.items, required this.height});

  final List<String> items;
  final double height;

  @override
  State<_MarqueeStrip> createState() => _MarqueeStripState();
}

class _MarqueeStripState extends State<_MarqueeStrip>
    with SingleTickerProviderStateMixin {
  final GlobalKey _copyKey = GlobalKey();
  late final AnimationController _controller;
  double _copyWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _measure() {
    if (!mounted) {
      return;
    }
    final box = _copyKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      return;
    }
    final width = box.size.width;
    if ((width - _copyWidth).abs() < 0.5) {
      return;
    }
    setState(() => _copyWidth = width);
    final duration = Duration(
      milliseconds: (width * 24).round().clamp(7000, 45000),
    );
    _controller.duration = duration;
    _controller.value = 0;
    _controller.repeat();
  }

  List<Widget> _itemWidgets() {
    final children = <Widget>[];
    for (var index = 0; index < widget.items.length; index++) {
      if (index > 0) {
        children.add(
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Icon(Icons.eco_rounded, size: 13, color: AppColors.primary),
          ),
        );
      }
      children.add(
        Text(
          widget.items[index].toUpperCase(),
          style: const TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: Colors.white,
          ),
        ),
      );
    }
    return children;
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    return Container(
      height: widget.height,
      color: AppColors.ink,
      alignment: Alignment.centerLeft,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final copies = _copyWidth > 0
              ? ((constraints.maxWidth / _copyWidth).ceil() + 2).clamp(2, 24)
              : 2;
          return ClipRect(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final dx = _copyWidth * _controller.value;
                return Transform.translate(
                  offset: Offset(-dx, 0),
                  child: child,
                );
              },
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: 0,
                maxWidth: double.infinity,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < copies; index++)
                      Padding(
                        key: index == 0 ? _copyKey : null,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: _itemWidgets(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.eyebrow,
    required this.title,
    this.description,
    this.titleSize = 30,
    this.eyebrowColor = AppColors.deepForest,
    this.titleColor = AppColors.ink,
    this.descriptionColor,
    this.eyebrowTrailing,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String? description;
  final double titleSize;
  final Color eyebrowColor;
  final Color titleColor;
  final Color? descriptionColor;
  final Widget? eyebrowTrailing;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Eyebrow(eyebrow, color: eyebrowColor),
              ?eyebrowTrailing,
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: AppTheme.display(
            size: titleSize,
            color: titleColor,
            letterSpacing: -1.1,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 12),
          Text(
            description!,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: descriptionColor),
          ),
        ],
      ],
    );

    return text;
  }
}

class StatPill extends StatelessWidget {
  const StatPill({
    required this.value,
    required this.label,
    this.icon,
    this.background = Colors.white,
    this.valueColor = AppColors.ink,
    this.labelColor = AppColors.deepForest,
    super.key,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color background;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: labelColor),
            const SizedBox(width: 8),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: AppTheme.display(
                  size: 18,
                  color: valueColor,
                  letterSpacing: -0.6,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTheme.bodyFont,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum PillVariant { solid, outline, inverted }

class PillButton extends StatelessWidget {
  const PillButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = PillVariant.solid,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillVariant variant;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final foreground = switch (variant) {
      PillVariant.solid => enabled ? Colors.white : AppColors.muted,
      PillVariant.outline => enabled ? AppColors.ink : AppColors.muted,
      PillVariant.inverted => Colors.white,
    };
    final background = switch (variant) {
      PillVariant.solid => enabled ? AppColors.ink : AppColors.mint,
      PillVariant.outline => Colors.transparent,
      PillVariant.inverted => Colors.transparent,
    };
    final border = switch (variant) {
      PillVariant.solid => BorderSide.none,
      PillVariant.outline => BorderSide(
        color: enabled ? AppColors.ink : AppColors.muted,
        width: 1.8,
      ),
      PillVariant.inverted => const BorderSide(color: Colors.white, width: 1.8),
    };

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontFamily: AppTheme.bodyFont,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
                color: foreground,
              ),
            ),
          ),
        ),
        if (icon != null) ...[
          const SizedBox(width: 9),
          Icon(icon, size: 18, color: foreground),
        ],
      ],
    );

    final button = Material(
      color: background,
      shape: StadiumBorder(side: border),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          child: content,
        ),
      ),
    );

    final pressable = enabled ? PressableScale(child: button) : button;

    if (!expand) {
      return pressable;
    }
    return SizedBox(width: double.infinity, child: pressable);
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.surface,
    this.onTap,
    this.borderSide,
    this.radius = AppRadius.card,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;
  final BorderSide? borderSide;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: borderSide ?? BorderSide.none,
    );

    if (onTap == null) {
      return Material(
        color: color,
        shape: shape,
        child: Padding(padding: padding, child: child),
      );
    }
    // The InkWell must sit inside the coloured Material: a transparent
    // Material above it paints the splash underneath the opaque card, so the
    // tap feedback is invisible.
    return Material(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class DarkSection extends StatelessWidget {
  const DarkSection({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 40, 20, 44),
    this.color = AppColors.forest,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: color,
      padding: padding,
      child: child,
    );
  }
}

class StepNumber extends StatelessWidget {
  const StepNumber(this.value, {this.color = AppColors.primary, super.key});

  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: TextStyle(
        fontFamily: AppTheme.bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: 0.6,
      ),
    );
  }
}

class RoundActionButton extends StatelessWidget {
  const RoundActionButton({
    required this.icon,
    required this.onTap,
    this.size = 38,
    this.background = AppColors.ink,
    this.foreground = Colors.white,
    this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color background;
  final Color foreground;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final material = Material(
      color: background,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * 0.5, color: foreground),
        ),
      ),
    );
    // Decorative arrows (onTap == null with no label) sit inside an already
    // tappable card. Expose them to semantics as nothing instead of an
    // empty unlabelled node that screen readers may stop on.
    final button = (onTap == null && semanticLabel == null)
        ? ExcludeSemantics(child: material)
        : Semantics(
            button: onTap != null,
            label: semanticLabel,
            child: material,
          );

    if (onTap == null) {
      return button;
    }
    return PressableScale(child: button);
  }
}

class MetaChip extends StatelessWidget {
  const MetaChip({
    required this.icon,
    required this.label,
    this.color = AppColors.deepForest,
    this.background = AppColors.pale,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.bodyFont,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class RingBadge extends StatelessWidget {
  const RingBadge({
    required this.caption,
    required this.value,
    required this.subtitle,
    this.size = 96,
    super.key,
  });

  final String caption;
  final String value;
  final String subtitle;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.ink,
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.all(size * 0.13),
            child: CustomPaint(
              painter: _RingTextPainter(caption: caption),
              child: const SizedBox.expand(),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: AppTheme.display(
                  size: size * 0.26,
                  color: AppColors.primary,
                  letterSpacing: -0.8,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: AppTheme.bodyFont,
                  fontSize: size * 0.09,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingTextPainter extends CustomPainter {
  const _RingTextPainter({required this.caption});

  final String caption;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2 - 4;
    final centre = Offset(size.width / 2, size.height / 2);
    final totalAngle = (caption.length * 7.2) / radius;
    const startAngle = -math.pi / 2;

    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    for (var index = 0; index < caption.length; index++) {
      final charPainter = TextPainter(
        text: TextSpan(
          text: caption[index],
          style: const TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 8,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final angle = startAngle + totalAngle / 2 + (index * 7.2 / radius);
      canvas.save();
      canvas.rotate(angle);
      canvas.translate(0, -radius);
      charPainter.paint(
        canvas,
        Offset(-charPainter.width / 2, -charPainter.height / 2),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RingTextPainter oldDelegate) =>
      oldDelegate.caption != caption;
}
