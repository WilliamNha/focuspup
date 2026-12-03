import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/dog.dart';

class _Slot {
  const _Slot(this.x, this.y, this.w, {this.wander = false, this.period = 9});
  final double x, y, w; // fractions of width / height, width in px
  final bool wander;
  final double period;
}

class ParkScreen extends StatefulWidget {
  const ParkScreen({super.key});

  @override
  State<ParkScreen> createState() => _ParkScreenState();
}

class _ParkScreenState extends State<ParkScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 117))..repeat();
  String? _picked;
  int _seenVisits = -1;

  static const _slots = [
    _Slot(0.38, 0.69, 150), // newest arrival, front and centre
    _Slot(0.06, 0.55, 118, wander: true, period: 9),
    _Slot(0.60, 0.49, 104),
    _Slot(0.52, 0.80, 96, wander: true, period: 13),
    _Slot(0.04, 0.75, 92),
    _Slot(0.64, 0.38, 80, wander: true, period: 13),
    _Slot(0.22, 0.44, 84),
  ];

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final size = MediaQuery.of(context).size;
    final pad = MediaQuery.of(context).padding;

    // Newest visitor first, then older ones, then friends.
    final visits = app.parkVisits.reversed.toList();
    final dogs = <(Pup, String)>[
      for (final v in visits)
        (app.pupById(v.pupId), _ago(v.at)),
      for (final f in app.friends) (f, '${f.walks} walks · a park regular'),
    ].take(_slots.length).toList();

    // Auto-show the bubble for a newly arrived pup.
    if (_seenVisits != app.parkVisits.length) {
      _seenVisits = app.parkVisits.length;
      if (visits.isNotEmpty && DateTime.now().difference(visits.first.at).inMinutes < 5) {
        _picked = visits.first.pupId;
      }
    }

    return Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _ParkPainter())),
      Positioned(
        left: 20,
        right: 20,
        top: pad.top + 8,
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('The park', style: FP.display(30)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: FP.surface, borderRadius: BorderRadius.circular(999)),
            child: Text('${dogs.length + 5} pups this week', style: FP.text(14, weight: FontWeight.w800)),
          ),
        ]),
      ),
      for (var i = 0; i < dogs.length; i++) _dog(i, dogs[i].$1, dogs[i].$2, size, isNewest: i == 0 && visits.isNotEmpty),
      if (_picked != null) _bubble(dogs, size),
    ]);
  }

  String _ago(DateTime at) {
    final d = DateTime.now().difference(at);
    if (d.inMinutes < 5) return 'Arrived just now';
    if (d.inHours < 24) return 'Here since ${d.inHours}h ago';
    return 'Visited ${d.inDays}d ago';
  }

  Widget _dog(int i, Pup pup, String meta, Size size, {required bool isNewest}) {
    final s = _slots[i];
    return Positioned(
      left: s.x * size.width,
      top: s.y * size.height,
      child: AnimatedBuilder(
      animation: _clock,
      builder: (_, child) {
        double dx = 0, flip = 1;
        if (s.wander) {
          final t = (_clock.value * 117 / s.period) % 1.0;
          if (t < 0.5) {
            dx = 70 * Curves.easeInOut.transform(t / 0.5);
          } else {
            dx = 70 * (1 - Curves.easeInOut.transform((t - 0.5) / 0.5));
            flip = -1;
          }
        }
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(flip, 1, 1),
            child: child,
          ),
        );
      },
      child: Semantics(
        button: true,
        label: pup.name,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _picked = _picked == pup.id ? null : pup.id);
          },
          child: DogView(
            pup: pup,
            width: s.w,
            mode: isNewest ? DogMode.happy : (s.wander ? DogMode.walk : DogMode.stand),
          ),
        ),
      ),
      ),
    );
  }

  Widget _bubble(List<(Pup, String)> dogs, Size size) {
    final i = dogs.indexWhere((d) => d.$1.id == _picked);
    if (i < 0) return const SizedBox.shrink();
    final s = _slots[i];
    final (pup, meta) = dogs[i];
    final cx = (s.x * size.width + s.w / 2).clamp(100.0, size.width - 100).toDouble();
    return Positioned(
      left: cx - 100,
      width: 200,
      top: s.y * size.height - 62,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(_picked),
          tween: Tween(begin: 0.6, end: 1),
          duration: const Duration(milliseconds: 320),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, alignment: Alignment.bottomCenter, child: child),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: FP.surface,
                borderRadius: BorderRadius.circular(FP.rMd),
                boxShadow: const [BoxShadow(color: FP.pressShadow, offset: Offset(0, 4))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(pup.name, style: FP.display(18)),
                Text(meta, style: FP.text(13, color: FP.inkMuted, weight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _ParkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint();
    canvas.drawRect(Offset.zero & size, p..color = FP.sky);
    canvas.drawCircle(Offset(w * 0.77, h * 0.22), 44, p..color = FP.yellow);
    // clouds
    p.color = FP.surface;
    void cloud(double x, double y, double s) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 96 * s, 30 * s), Radius.circular(15 * s)), p);
      canvas.drawCircle(Offset(x + 32 * s, y), 18 * s, p);
      canvas.drawCircle(Offset(x + 60 * s, y - 4 * s), 22 * s, p);
    }
    cloud(w * 0.08, h * 0.18, 1);
    cloud(w * 0.52, h * 0.13, 0.8);
    // hills
    canvas.drawPath(
        Path()
          ..moveTo(-20, h * 0.39)
          ..cubicTo(w * 0.2, h * 0.31, w * 0.56, h * 0.32, w + 20, h * 0.36)
          ..lineTo(w + 20, h)
          ..lineTo(-20, h)
          ..close(),
        p..color = const Color(0xFF3CC66F));
    canvas.drawPath(
        Path()
          ..moveTo(-20, h * 0.45)
          ..cubicTo(w * 0.3, h * 0.39, w * 0.66, h * 0.40, w + 20, h * 0.43)
          ..lineTo(w + 20, h)
          ..lineTo(-20, h)
          ..close(),
        p..color = FP.green);
    // path
    canvas.drawPath(
        Path()
          ..moveTo(w, h * 0.52)
          ..cubicTo(w * 0.77, h * 0.62, w * 0.46, h * 0.69, w * 0.31, h * 0.78)
          ..cubicTo(w * 0.2, h * 0.85, w * 0.15, h * 0.94, w * 0.1, h)
          ..lineTo(w * 0.31, h)
          ..cubicTo(w * 0.36, h * 0.94, w * 0.44, h * 0.86, w * 0.54, h * 0.81)
          ..cubicTo(w * 0.69, h * 0.72, w * 0.87, h * 0.66, w, h * 0.62)
          ..close(),
        p..color = FP.canvas);
    // pond
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.78, h * 0.66), width: 140, height: 44), p..color = FP.blue);
    p.color = const Color(0xCCFFFFFF);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.70, h * 0.655, 26, 5), const Radius.circular(2.5)), p);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.79, h * 0.667, 18, 5), const Radius.circular(2.5)), p);
    // trees
    void tree(double x, double y, double r) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 6, y, 12, r * 1.7), const Radius.circular(6)), p..color = FP.pupBrown);
      canvas.drawCircle(Offset(x, y - 6), r, p..color = FP.greenDeep);
    }
    tree(w * 0.12, h * 0.34, 40);
    canvas.drawCircle(Offset(w * 0.05, h * 0.37), 24, p..color = FP.greenDeep);
    tree(w * 0.92, h * 0.29, 30);
    // dog house
    final hx = w * 0.06, hy = h * 0.63;
    canvas.drawPath(Path()..moveTo(hx, hy)..lineTo(hx + 40, hy - 32)..lineTo(hx + 80, hy)..close(), p..color = FP.blue);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(hx + 6, hy - 2, 68, 50), const Radius.circular(6)), p..color = FP.orange);
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(hx + 30, hy + 20, 20, 28), topLeft: const Radius.circular(10), topRight: const Radius.circular(10)),
        p..color = FP.ink);
    // ball + bowl
    canvas.drawCircle(Offset(w * 0.2, h * 0.51), 7, p..color = FP.yellow);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.82, h * 0.88), width: 32, height: 16), p..color = FP.orange);
    // little flowers
    final r = math.Random(3);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(Offset(r.nextDouble() * w, h * (0.47 + r.nextDouble() * 0.45)), 2.5, p..color = FP.surface);
    }
  }

  @override
  bool shouldRepaint(_ParkPainter old) => false;
}
