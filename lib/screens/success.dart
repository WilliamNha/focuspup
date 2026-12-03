import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dog.dart';

/// Success celebration (~2.4 s): bloom → medal drop → confetti → pup hops in →
/// counters tick up → CTA slides up. Tap "Replay celebration" to run it again.
class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key, required this.pup});
  final Pup pup;

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> with TickerProviderStateMixin {
  static const _ms = 2400.0;
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..addListener(_haptics);
  late final AnimationController _breathe =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..repeat(reverse: true);
  late final List<_Confetto> _confetti = _Confetto.burst(28, math.Random(7));
  bool _landed = false;
  int _lastBones = 0;

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    _breathe.dispose();
    super.dispose();
  }

  double _iv(double fromMs, double toMs, [Curve curve = Curves.linear]) {
    final v = ((_c.value * _ms - fromMs) / (toMs - fromMs)).clamp(0.0, 1.0).toDouble();
    return curve.transform(v);
  }

  int get _mins => (_iv(1050, 1600) * AppState.sessionMinutes).round();
  int get _bones => (_iv(1650, 2200) * AppState.rewardBones).floor();

  void _haptics() {
    if (!_landed && _c.value * _ms > 1250) {
      _landed = true;
      HapticFeedback.lightImpact();
    }
    final b = _bones;
    if (b != _lastBones) {
      _lastBones = b;
      HapticFeedback.selectionClick();
    }
  }

  void _replay() {
    _landed = false;
    _lastBones = 0;
    _c.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final pup = widget.pup;
    final pad = MediaQuery.of(context).padding;
    final w = MediaQuery.of(context).size.width;
    final medalTop = pad.top + 130;

    return Scaffold(
      backgroundColor: FP.green,
      body: AnimatedBuilder(
        animation: Listenable.merge([_c, _breathe]),
        builder: (context, _) {
          final bloom = _iv(0, 900, Curves.easeOutCubic);
          final drop = _iv(200, 900, Curves.elasticOut);
          final dropIn = _iv(200, 400);
          final core = _iv(450, 1050, Curves.easeOutBack);
          final hop = _iv(700, 1350);
          final title = _iv(300, 800, Curves.easeOutBack);
          final sub = _iv(500, 1000, Curves.easeOutBack);
          final card = _iv(1000, 1500, Curves.easeOutBack);
          final cta = _iv(1600, 2100, Curves.easeOutBack);
          final confetti = _iv(450, 1950);
          final breathe = _c.isCompleted ? 1 + 0.03 * _breathe.value : 1.0;

          Widget pop(double v, Widget child) => Opacity(
                opacity: v.clamp(0.0, 1.0).toDouble(),
                child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child),
              );

          return Stack(children: [
            Positioned(
              left: 24,
              right: 24,
              top: pad.top + 24,
              child: Column(children: [
                Transform.scale(scale: 0.6 + 0.4 * title, child: Opacity(opacity: title.clamp(0.0, 1.0).toDouble(), child: Text('Great job!', style: FP.display(40, color: FP.onColor)))),
                const SizedBox(height: 6),
                Opacity(
                  opacity: sub.clamp(0.0, 1.0).toDouble(),
                  child: Text('${pup.name} walked all ${AppState.sessionMinutes} minutes with you.',
                      textAlign: TextAlign.center, style: FP.text(19, color: FP.onColor, weight: FontWeight.w800, height: 1.3)),
                ),
              ]),
            ),
            // Bloom ring
            Positioned(
              left: w / 2 - 140,
              top: medalTop - 40,
              child: IgnorePointer(
                child: Opacity(
                  opacity: (0.9 * (1 - bloom)).clamp(0.0, 1.0).toDouble(),
                  child: Transform.scale(
                    scale: 0.2 + 1.3 * bloom,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: FP.onColor, width: 18)),
                    ),
                  ),
                ),
              ),
            ),
            // Confetti
            Positioned(
              left: w / 2,
              top: medalTop + 100,
              child: IgnorePointer(child: CustomPaint(painter: _ConfettiPainter(_confetti, confetti))),
            ),
            // Medal
            Positioned(
              left: w / 2 - 100,
              top: medalTop,
              child: Semantics(
                label: 'Walk complete medal',
                child: Opacity(
                  opacity: dropIn,
                  child: Transform.rotate(
                    angle: (-14 * (1 - drop)) * math.pi / 180,
                    child: Transform.scale(
                      scale: (0.3 + 0.7 * drop) * breathe,
                      child: CustomPaint(size: const Size(200, 236), painter: _MedalPainter(core)),
                    ),
                  ),
                ),
              ),
            ),
            // Pup hops in
            Positioned(
              left: w / 2 - 100 + (-300 * (1 - Curves.easeOut.transform(hop))),
              top: medalTop + 236 - 46 * math.sin(math.pi * hop),
              child: Opacity(
                opacity: hop > 0 ? 1 : 0,
                child: DogView(pup: pup, mode: DogMode.happy, width: 200),
              ),
            ),
            // Reward card
            Positioned(
              left: 24,
              right: 24,
              bottom: pad.bottom + 132,
              child: pop(card, Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                decoration: BoxDecoration(
                  color: FP.surface,
                  borderRadius: BorderRadius.circular(FP.rLg),
                  boxShadow: const [BoxShadow(color: Color(0x29000000), blurRadius: 32, offset: Offset(0, 12))],
                ),
                child: IntrinsicHeight(
                  child: Row(children: [
                    _stat('$_mins min', 'focused'),
                    const VerticalDivider(color: FP.line, width: 1, thickness: 1),
                    Expanded(
                      child: Column(children: [
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('+$_bones', style: FP.display(26, color: FP.greenDeep).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                          const SizedBox(width: 4),
                          AnimatedScale(
                            scale: _bones > 0 && _bones < AppState.rewardBones ? 1.25 : 1,
                            duration: const Duration(milliseconds: 90),
                            child: const BoneIcon(size: 22),
                          ),
                        ]),
                        Text('bones earned', style: FP.text(13, color: FP.inkMuted, weight: FontWeight.w600)),
                      ]),
                    ),
                    const VerticalDivider(color: FP.line, width: 1, thickness: 1),
                    _stat('${app.streak} days', 'walk streak'),
                  ]),
                ),
              )),
            ),
            // CTA
            Positioned(
              left: 24,
              right: 24,
              bottom: pad.bottom + 12,
              child: pop(cta, Column(children: [
                ChunkyButton(
                  label: 'Send ${pup.name} to the park',
                  background: FP.surface,
                  foreground: FP.ink,
                  edge: FP.greenDeep,
                  onTap: () {
                    app.sendToPark(pup.id);
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: _replay,
                  child: Text('Replay celebration',
                      style: FP.text(15, color: FP.onColor, weight: FontWeight.w800).copyWith(decoration: TextDecoration.underline, decorationColor: FP.onColor)),
                ),
              ])),
            ),
          ]);
        },
      ),
    );
  }

  Widget _stat(String big, String small) => Expanded(
        child: Column(children: [
          Text(big, style: FP.display(26).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          Text(small, style: FP.text(13, color: FP.inkMuted, weight: FontWeight.w600)),
        ]),
      );
}

class _MedalPainter extends CustomPainter {
  _MedalPainter(this.core);
  final double core;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    // Ribbons
    canvas.drawPath(Path()..moveTo(62, 140)..lineTo(40, 228)..lineTo(72, 210)..lineTo(92, 236)..lineTo(106, 150)..close(), p..color = FP.blue);
    canvas.drawPath(Path()..moveTo(138, 140)..lineTo(160, 228)..lineTo(128, 210)..lineTo(108, 236)..lineTo(94, 150)..close(), p..color = FP.blueInk);
    // Rosette
    const c = Offset(100, 100);
    for (var i = 0; i < 14; i++) {
      final a = i * math.pi / 7;
      canvas.drawCircle(c + Offset(70 * math.cos(a), 70 * math.sin(a)), 22, p..color = FP.yellow);
    }
    canvas.drawCircle(c, 74, p..color = FP.yellow);
    canvas.drawCircle(c, 60, p..color = FP.surface);
    // Core spins in
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-math.pi * (1 - core));
    canvas.scale(core.clamp(0.0, 1.2).toDouble());
    canvas.drawCircle(Offset.zero, 50, p..color = FP.orange);
    // Bone glyph
    canvas.rotate(-math.pi / 4);
    final w = Paint()..color = FP.surface;
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-20, -6, 40, 12), const Radius.circular(6)), w);
    for (final o in const [Offset(-21, -7.5), Offset(-21, 7.5), Offset(21, -7.5), Offset(21, 7.5)]) {
      canvas.drawCircle(o, 8.5, w);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MedalPainter old) => old.core != core;
}

class _Confetto {
  _Confetto(this.dx, this.dy, this.rot, this.color, this.kind, this.delay);
  final double dx, dy, rot, delay;
  final Color color;
  final int kind;

  static List<_Confetto> burst(int n, math.Random r) {
    const colors = [FP.yellow, FP.orange, FP.blue, FP.surface];
    return List.generate(n, (i) {
      final a = i % 3 == 0 ? r.nextDouble() * 2 * math.pi : -math.pi * (0.05 + 0.9 * r.nextDouble());
      final d = 90 + r.nextDouble() * 100;
      return _Confetto(math.cos(a) * d, math.sin(a) * d, (r.nextBool() ? 1 : -1) * (3 + r.nextDouble() * 6),
          colors[i % 4], i % 3, r.nextDouble() * 0.08);
    });
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);
  final List<_Confetto> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    for (final c in pieces) {
      final p = ((t - c.delay) / (1 - c.delay)).clamp(0.0, 1.0).toDouble();
      if (p <= 0) continue;
      double x, y, o;
      if (p < 0.35) {
        final q = Curves.easeOutCubic.transform(p / 0.35);
        x = c.dx * q;
        y = c.dy * q;
        o = 1;
      } else {
        final q = Curves.easeIn.transform((p - 0.35) / 0.65);
        x = c.dx + c.dx * 0.25 * q;
        y = c.dy + 300 * q;
        o = 1 - q;
      }
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(c.rot * p);
      final paint = Paint()..color = c.color.withAlpha((255 * o).round());
      switch (c.kind) {
        case 0:
          canvas.drawCircle(Offset.zero, 5, paint);
        case 1:
          canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -8, 8, 16), const Radius.circular(3)), paint);
        default:
          canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-7, -3, 14, 6), const Radius.circular(3)), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
