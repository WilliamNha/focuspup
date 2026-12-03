import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dog.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int _cat = 0;
  static const _cats = ['toys', 'treats', 'outfits'];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final pad = MediaQuery.of(context).padding;
    final items = AppState.shopItems.where((i) => i.category == _cats[_cat]).toList();

    return Container(
      color: FP.canvas,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, pad.top + 8, 20, pad.bottom + 100),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Toy shop', style: FP.display(30)),
            BoneBalance(bones: app.bones),
          ]),
          const SizedBox(height: 16),
          _banner(app),
          const SizedBox(height: 16),
          Segmented(labels: const ['Toys', 'Treats', 'Outfits'], index: _cat, onChanged: (i) => setState(() => _cat = i)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.92,
            children: [for (final it in items) _tile(app, it)],
          ),
        ],
      ),
    );
  }

  Widget _banner(AppState app) {
    return Container(
      height: 128,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: FP.blue, borderRadius: BorderRadius.circular(FP.rLg)),
      child: Stack(children: [
        Positioned(
          right: -30,
          bottom: -60,
          child: Container(width: 200, height: 200, decoration: const BoxDecoration(color: Color(0xFF3A70FF), shape: BoxShape.circle)),
        ),
        Positioned(right: 6, bottom: 6, child: DogView(pup: app.pups.first, mode: DogMode.happy, width: 150)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            width: 180,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: FP.yellow, borderRadius: BorderRadius.circular(FP.rSm)),
                child: Text('Toy of the week', style: FP.text(12, weight: FontWeight.w800)),
              ),
              const SizedBox(height: 4),
              Text('Squeaky bone, 20% off', style: FP.display(22, color: FP.onColor, height: 1.15)),
              const SizedBox(height: 2),
              Text('Biscuit can’t stop squeaking', style: FP.text(14, color: FP.onColor)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _tile(AppState app, ShopItem it) {
    final owned = app.owned.contains(it.id);
    final afford = app.bones >= it.price;
    late final Widget button;
    if (owned) {
      button = _pill('Owned', FP.greenSoft, FP.greenDeep, null, semantic: '${it.name}, owned');
    } else if (afford) {
      button = _pill('${it.price}', FP.ink, FP.onColor, () {
        if (app.buy(it)) HapticFeedback.mediumImpact();
      }, bone: true, semantic: 'Buy ${it.name} for ${it.price} bones');
    } else {
      button = _pill('Need ${it.price - app.bones} more', FP.surfaceWarm, FP.inkMuted, null,
          semantic: '${it.name}: need ${it.price - app.bones} more bones');
    }
    return FPCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: Stack(children: [
            Container(
              decoration: BoxDecoration(color: FP.surfaceWarm, borderRadius: BorderRadius.circular(14)),
              alignment: Alignment.center,
              child: CustomPaint(size: const Size(72, 72), painter: ToyPainter(it.id)),
            ),
            if (it.sale)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: FP.orange, borderRadius: BorderRadius.circular(FP.rSm)),
                  child: Text('−20%', style: FP.text(12, weight: FontWeight.w800)),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 8),
        Text(it.name, style: FP.display(17)),
        const SizedBox(height: 8),
        button,
      ]),
    );
  }

  Widget _pill(String label, Color bg, Color fg, VoidCallback? onTap, {bool bone = false, required String semantic}) {
    return Semantics(
      button: onTap != null,
      label: semantic,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            boxShadow: onTap != null ? const [BoxShadow(color: Color(0x4D2A211B), offset: Offset(0, 3))] : const [],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (bone) ...[const BoneIcon(size: 16), const SizedBox(width: 4)],
            Text(label, style: FP.text(15, color: fg, weight: FontWeight.w800)),
          ]),
        ),
      ),
    );
  }
}

/// Simple flat illustrations for shop items, drawn in an 80×80 space.
class ToyPainter extends CustomPainter {
  ToyPainter(this.id);
  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 80;
    canvas.scale(s, s);
    final p = Paint();
    RRect rr(double x, double y, double w, double h, double r) => RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    switch (id) {
      case 'ball':
        canvas.drawCircle(const Offset(40, 40), 26, p..color = const Color(0xFFC8E62E));
        stroke
          ..color = FP.surface
          ..strokeWidth = 4;
        canvas.drawPath(Path()..moveTo(18, 28)..cubicTo(32, 34, 32, 46, 18, 52), stroke);
        canvas.drawPath(Path()..moveTo(62, 28)..cubicTo(48, 34, 48, 46, 62, 52), stroke);
      case 'bone':
        canvas.save();
        canvas.translate(40, 42);
        canvas.rotate(-0.6);
        p.color = FP.surface;
        canvas.drawRRect(rr(-22, -7, 44, 14, 7), p);
        for (final o in const [Offset(-23, -8), Offset(-23, 8), Offset(23, -8), Offset(23, 8)]) {
          canvas.drawCircle(o, 9, p);
        }
        canvas.restore();
        canvas.drawCircle(const Offset(60, 20), 6, p..color = FP.orange);
      case 'frisbee':
        canvas.drawOval(Rect.fromCenter(center: const Offset(40, 44), width: 60, height: 28), p..color = FP.blue);
        canvas.drawOval(Rect.fromCenter(center: const Offset(40, 40), width: 60, height: 28), p..color = const Color(0xFF5584FF));
        canvas.drawOval(Rect.fromCenter(center: const Offset(40, 40), width: 28, height: 12), p..color = FP.blue);
      case 'rope':
        stroke
          ..color = FP.danger
          ..strokeWidth = 10;
        canvas.drawPath(Path()..moveTo(14, 54)..cubicTo(30, 20, 50, 60, 66, 26), stroke);
        canvas.drawCircle(const Offset(14, 56), 8, p..color = FP.yellow);
        canvas.drawCircle(const Offset(66, 24), 8, p..color = FP.yellow);
      case 'jar':
        canvas.drawRRect(rr(20, 22, 40, 44, 10), p..color = FP.blueSoft);
        canvas.drawRRect(rr(18, 14, 44, 12, 6), p..color = FP.orange);
        canvas.drawCircle(const Offset(34, 44), 6, p..color = const Color(0xFFC98A4B));
        canvas.drawCircle(const Offset(47, 52), 5, p);
      case 'pb':
        canvas.drawRRect(rr(22, 24, 36, 42, 8), p..color = const Color(0xFFC98A4B));
        canvas.drawRRect(rr(20, 16, 40, 12, 5), p..color = FP.ink);
        canvas.drawRRect(rr(26, 36, 28, 16, 4), p..color = FP.canvas);
      case 'treat':
        canvas.drawRRect(rr(16, 30, 48, 22, 11), p..color = FP.pupBrown);
        p.color = FP.canvas;
        for (final o in const [Offset(30, 41), Offset(42, 38), Offset(52, 44)]) {
          canvas.drawCircle(o, 3, p);
        }
      case 'cake':
        canvas.drawRRect(rr(18, 38, 44, 26, 8), p..color = FP.yellow);
        canvas.drawRRect(rr(18, 34, 44, 10, 5), p..color = FP.surface);
        canvas.drawRRect(rr(38, 18, 4, 16, 2), p..color = FP.blue);
        canvas.drawCircle(const Offset(40, 16), 4, p..color = FP.orange);
      case 'hat':
        canvas.drawPath(Path()..moveTo(40, 10)..lineTo(62, 62)..lineTo(18, 62)..close(), p..color = FP.blue);
        canvas.drawPath(Path()..moveTo(30, 36)..lineTo(50, 36)..lineTo(54, 46)..lineTo(26, 46)..close(), p..color = FP.yellow);
        canvas.drawCircle(const Offset(40, 10), 6, p..color = FP.orange);
      case 'bandana':
        canvas.drawPath(Path()..moveTo(12, 26)..lineTo(68, 26)..lineTo(40, 62)..close(), p..color = FP.danger);
        p.color = FP.surface;
        for (final o in const [Offset(30, 34), Offset(48, 34), Offset(40, 46)]) {
          canvas.drawCircle(o, 3, p);
        }
      case 'shades':
        p.color = FP.ink;
        canvas.drawRRect(rr(10, 30, 26, 18, 8), p);
        canvas.drawRRect(rr(44, 30, 26, 18, 8), p);
        canvas.drawRRect(rr(34, 34, 12, 4, 2), p);
        canvas.drawRRect(rr(15, 34, 8, 4, 2), p..color = const Color(0x99FFFFFF));
      case 'coat':
        canvas.drawPath(Path()..moveTo(20, 26)..lineTo(40, 18)..lineTo(60, 26)..lineTo(62, 62)..lineTo(18, 62)..close(), p..color = FP.yellow);
        canvas.drawRect(const Rect.fromLTWH(38, 24, 4, 38), p..color = const Color(0xFFF5B400));
        canvas.drawCircle(const Offset(32, 38), 3, p..color = FP.ink);
        canvas.drawCircle(const Offset(32, 50), 3, p);
    }
  }

  @override
  bool shouldRepaint(ToyPainter old) => old.id != id;
}
