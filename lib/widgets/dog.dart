import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state.dart';

enum DogMode { stand, walk, happy }

/// The FocusPup character: flat vector pup drawn in a 220×170 space, facing right.
class DogView extends StatefulWidget {
  const DogView({
    super.key,
    required this.pup,
    this.mode = DogMode.stand,
    this.width = 220,
    this.greyed = false,
  });

  final Pup pup;
  final DogMode mode;
  final double width;
  final bool greyed;

  @override
  State<DogView> createState() => _DogViewState();
}

class _DogViewState extends State<DogView> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return SizedBox(
      width: widget.width,
      height: widget.width * 170 / 220,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(
            painter: _DogPainter(
              pup: widget.pup,
              mode: widget.mode,
              t: reduce ? 0.0 : _c.value,
              greyed: widget.greyed,
            ),
          ),
        ),
      ),
    );
  }
}

class _DogPainter extends CustomPainter {
  _DogPainter({required this.pup, required this.mode, required this.t, required this.greyed});

  final Pup pup;
  final DogMode mode;
  final double t;
  final bool greyed;

  static const _greyCoat = Color(0xFFD9D3CB);
  static const _greyShade = Color(0xFFA39A90);
  static const _nose = Color(0xFF1A1410);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 220;
    canvas.scale(s, s);

    final coat = greyed ? _greyCoat : pup.coat;
    final shade = greyed ? _greyShade : pup.shade;
    final collar = greyed ? _greyShade : pup.collar;
    final long = pup.long;

    final bodyX = long ? 22.0 : 44.0;
    final bodyW = long ? 152.0 : 104.0;
    final headX = bodyX + bodyW - 30;

    final twoPi = 2 * math.pi;
    final walk = mode == DogMode.walk;
    final happy = mode == DogMode.happy;
    final legA = walk ? math.sin(twoPi * t) * 18 * math.pi / 180 : 0.0;
    final bob = walk
        ? -4 * (0.5 - 0.5 * math.cos(twoPi * 2 * t))
        : happy
            ? -5 * (0.5 - 0.5 * math.cos(twoPi * t))
            : 0.0;
    final tailFreq = (walk || happy) ? 3 : 1;
    final tailA = math.sin(twoPi * tailFreq * t) * 15 * math.pi / 180;

    final fill = Paint()..isAntiAlias = true;

    // Ground shadow (does not bob)
    final shadowCx = (bodyX + headX + 40) / 2;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(shadowCx, 158), width: bodyW + 44, height: 14),
      fill..color = const Color(0x262A211B),
    );

    canvas.save();
    canvas.translate(0, bob);

    // Tail
    final tx = bodyX + 6;
    canvas.save();
    canvas.translate(tx, 84);
    canvas.rotate(-tailA);
    final tail = Path()
      ..moveTo(0, 0)
      ..cubicTo(-18, -6, -22, -24, -14, -38);
    canvas.drawPath(
      tail,
      Paint()
        ..color = coat
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    void leg(double x, double y, double h, Color c, double angle) {
      canvas.save();
      canvas.translate(x + 7.5, y + 5);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(-7.5, -5, 15, h), const Radius.circular(7.5)),
        fill..color = c,
      );
      canvas.restore();
    }

    // Far legs (shade)
    leg(bodyX + 10, 98, 54, shade, legA);
    leg(bodyX + bodyW - 44, 98, 54, shade, -legA);

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(bodyX, 68, bodyW, 48), const Radius.circular(24)),
      fill..color = coat,
    );
    if (pup.spots) {
      canvas.drawOval(Rect.fromCenter(center: Offset(bodyX + 34, 84), width: 32, height: 22), fill..color = shade);
      canvas.drawOval(Rect.fromCenter(center: Offset(bodyX + bodyW - 40, 100), width: 20, height: 14), fill..color = shade);
    }

    // Near legs (coat)
    leg(bodyX + 26, 100, 52, coat, -legA);
    leg(bodyX + bodyW - 28, 100, 52, coat, legA);

    // Head
    canvas.save();
    canvas.translate(headX, 0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 20, 58, 56), const Radius.circular(27)),
      fill..color = coat,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(40, 44, 36, 26), const Radius.circular(13)),
      fill..color = coat,
    );
    canvas.drawOval(Rect.fromCenter(center: const Offset(73, 50), width: 13, height: 11), fill..color = _nose);

    final line = Paint()
      ..color = _nose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    if (happy) {
      canvas.drawPath(Path()..moveTo(38, 40)..quadraticBezierTo(44, 34, 50, 40), line);
    } else {
      canvas.drawCircle(const Offset(44, 39), 4.8, fill..color = _nose);
      canvas.drawCircle(const Offset(45.6, 37.4), 1.4, fill..color = Colors.white);
    }
    canvas.drawPath(Path()..moveTo(58, 66)..quadraticBezierTo(64.5, 71, 71, 66), line..strokeWidth = 2.5);
    if (mode != DogMode.stand) {
      canvas.drawOval(Rect.fromCenter(center: const Offset(65, 72), width: 10, height: 12), fill..color = const Color(0xFFFF7A8A));
    }

    // Ear
    final ear = Path()
      ..moveTo(12, 22)
      ..cubicTo(-6, 30, -4, 60, 10, 66)
      ..cubicTo(22, 62, 24, 40, 20, 24)
      ..close();
    canvas.drawPath(ear, fill..color = shade);

    // Collar + tag
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(2, 66, 34, 10), const Radius.circular(5)),
      fill..color = collar,
    );
    canvas.drawCircle(const Offset(20, 80), 4.5, fill..color = greyed ? _greyShade : const Color(0xFFFFC21A));
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(_DogPainter old) =>
      old.t != t || old.mode != mode || old.pup != pup || old.greyed != greyed;
}
