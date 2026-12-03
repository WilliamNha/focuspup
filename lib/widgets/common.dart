import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';

/// Pill button with a chunky bottom edge that disappears when pressed.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.background = FP.ink,
    this.foreground = FP.onColor,
    this.edge = const Color(0x592A211B),
    this.height = 56,
    this.trailing,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;
  final Color edge;
  final double height;
  final Widget? trailing;
  final bool expand;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled
            ? (_) {
                setState(() => _down = false);
                HapticFeedback.lightImpact();
                widget.onTap!();
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          height: widget.height,
          width: widget.expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          transform: Matrix4.translationValues(0, _down ? 4 : 0, 0),
          decoration: BoxDecoration(
            color: widget.background,
            borderRadius: BorderRadius.circular(999),
            boxShadow: _down ? const [] : [BoxShadow(color: widget.edge, offset: const Offset(0, 4))],
          ),
          child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.label, style: FP.text(17, color: widget.foreground, weight: FontWeight.w800)),
              if (widget.trailing != null) ...[const SizedBox(width: 8), widget.trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Bone glyph — the currency. Always ball-orange unless told otherwise.
class BoneIcon extends StatelessWidget {
  const BoneIcon({super.key, this.size = 18, this.color = FP.orange});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _BonePainter(color));
}

class _BonePainter extends CustomPainter {
  _BonePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s, s);
    canvas.translate(12, 12);
    canvas.rotate(-math.pi / 4);
    final p = Paint()..color = color;
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-7, -2, 14, 4), const Radius.circular(2)), p);
    for (final o in const [Offset(-7.5, -2.6), Offset(-7.5, 2.6), Offset(7.5, -2.6), Offset(7.5, 2.6)]) {
      canvas.drawCircle(o, 3, p);
    }
  }

  @override
  bool shouldRepaint(_BonePainter old) => old.color != color;
}

/// Orange pill showing the bone balance; bumps when the value changes.
class BoneBalance extends StatefulWidget {
  const BoneBalance({super.key, required this.bones});
  final int bones;

  @override
  State<BoneBalance> createState() => _BoneBalanceState();
}

class _BoneBalanceState extends State<BoneBalance> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 320));

  @override
  void didUpdateWidget(BoneBalance old) {
    super.didUpdateWidget(old);
    if (old.bones != widget.bones) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.bones} bones',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.scale(scale: 1 + 0.15 * math.sin(math.pi * _c.value), child: child),
        child: Container(
          padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
          decoration: BoxDecoration(color: FP.orange, borderRadius: BorderRadius.circular(999)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(color: FP.surface, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const BoneIcon(size: 16),
            ),
            const SizedBox(width: 6),
            Text(formatThousands(widget.bones), style: FP.text(15, weight: FontWeight.w800)),
          ]),
        ),
      ),
    );
  }
}

/// Floating tab bar: Focus, Park, Stats, Shop, Pups.
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({super.key, required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.timer_outlined, 'Focus'),
    (Icons.park_outlined, 'Park'),
    (Icons.bar_chart_rounded, 'Stats'),
    (Icons.shopping_bag_outlined, 'Shop'),
    (Icons.pets_rounded, 'Pups'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: FP.surface,
        borderRadius: BorderRadius.circular(FP.rLg),
        boxShadow: const [BoxShadow(color: FP.floatShadow, blurRadius: 32, offset: Offset(0, 12))],
      ),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                label: _items[i].$2,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTap(i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: i == index ? FP.blueSoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_items[i].$1, size: 24, color: i == index ? FP.blueInk : FP.ink),
                        const SizedBox(height: 2),
                        Text(_items[i].$2,
                            style: FP.text(10,
                                color: i == index ? FP.blueInk : FP.ink,
                                weight: i == index ? FontWeight.w800 : FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Paw glyph used for the logo and chips.
class PawIcon extends StatelessWidget {
  const PawIcon({super.key, this.size = 20, this.color = FP.ink});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _PawPainter(color));
}

class _PawPainter extends CustomPainter {
  _PawPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s, s);
    final p = Paint()..color = color;
    for (final o in const [Offset(6.5, 9), Offset(10, 5.4), Offset(14, 5.4), Offset(17.5, 9)]) {
      canvas.drawCircle(o, 2.3, p);
    }
    canvas.drawOval(Rect.fromCenter(center: const Offset(12, 16), width: 12.5, height: 9.5), p);
  }

  @override
  bool shouldRepaint(_PawPainter old) => old.color != color;
}

/// Small white card with the chunky edge.
class FPCard extends StatelessWidget {
  const FPCard({super.key, required this.child, this.padding = const EdgeInsets.all(12), this.radius = FP.rMd, this.color = FP.surface});
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [BoxShadow(color: Color(0x142A211B), offset: Offset(0, 4))],
        ),
        child: child,
      );
}

/// Segmented control (Toys / Treats / Outfits, Week / Month / Year).
class Segmented extends StatelessWidget {
  const Segmented({super.key, required this.labels, required this.index, required this.onChanged, this.height = 40, this.expand = true});
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    Widget seg(int i) {
      final sel = i == index;
      final child = Semantics(
        button: true,
        selected: sel,
        label: labels[i],
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(i);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: sel ? FP.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              boxShadow: sel ? const [BoxShadow(color: Color(0x1A2A211B), offset: Offset(0, 2))] : const [],
            ),
            child: Text(labels[i], style: FP.text(height > 36 ? 15 : 14, color: sel ? FP.ink : FP.inkMuted, weight: FontWeight.w800)),
          ),
        ),
      );
      return expand ? Expanded(child: child) : child;
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: FP.surfaceWarm, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, children: [
        for (var i = 0; i < labels.length; i++) seg(i),
      ]),
    );
  }
}
