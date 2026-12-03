import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dog.dart';

/// 4-step onboarding: hero → how it works → rewards → daily goal.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  static const _bgs = [FP.blue, FP.yellow, FP.green, FP.canvas];

  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat(reverse: true);
  late final AnimationController _float =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
  late final AnimationController _scroll =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  int _step = 0;

  @override
  void dispose() {
    _pulse.dispose();
    _float.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _go(int s) {
    HapticFeedback.selectionClick();
    setState(() => _step = s.clamp(0, 3));
  }

  void _finish(int tab) {
    final app = AppScope.read(context);
    app.setTab(tab);
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, __, ___) => const HomeShell(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    final onDark = _step == 0 || _step == 2;
    final chromeBg = const [Color(0xFF1747CC), Color(0x8CFFFFFF), FP.greenDeep, FP.surfaceWarm][_step];
    final chromeFg = onDark ? FP.onColor : FP.ink;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: _bgs[_step],
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0.07, 0), end: Offset.zero).animate(a),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(key: ValueKey(_step), child: _stepBody(context, pad)),
              ),
            ),
            // Top chrome
            Positioned(
              left: 16,
              right: 16,
              top: pad.top + 8,
              height: 44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_step > 0)
                    _CircleBtn(icon: Icons.chevron_left_rounded, label: 'Back', bg: chromeBg, fg: chromeFg, onTap: () => _go(_step - 1))
                  else
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Row(children: [
                        const PawIcon(size: 26, color: FP.pupTan),
                        const SizedBox(width: 8),
                        Text('FocusPup', style: FP.display(22, color: FP.onColor)),
                      ]),
                    ),
                  if (_step < 3)
                    GestureDetector(
                      onTap: () => _go(3),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: chromeBg, borderRadius: BorderRadius.circular(999)),
                        child: Text('Skip', style: FP.text(15, color: chromeFg, weight: FontWeight.w800)),
                      ),
                    ),
                ],
              ),
            ),
            // Bottom: dots + CTA
            Positioned(
              left: 24,
              right: 24,
              bottom: pad.bottom + 16,
              child: _bottom(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottom() {
    final dotInactive = (_step == 0 || _step == 3) ? FP.line : const Color(0x99FFFFFF);
    final isLast = _step == 3;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < 4; i++)
          Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: i == _step ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(color: i == _step ? FP.ink : dotInactive, borderRadius: BorderRadius.circular(4)),
            ),
          ),
      ]),
      const SizedBox(height: 14),
      if (isLast)
        ChunkyButton(
          label: 'Choose my first pup',
          background: FP.blue,
          edge: FP.blueInk,
          trailing: const Icon(Icons.arrow_forward_rounded, color: FP.onColor, size: 20),
          onTap: () => _finish(4),
        )
      else
        ChunkyButton(
          label: _step == 0 ? 'Get started' : 'Next',
          background: _step == 2 ? FP.surface : FP.ink,
          foreground: _step == 2 ? FP.ink : FP.onColor,
          edge: _step == 2 ? FP.greenDeep : const Color(0x592A211B),
          onTap: () => _go(_step + 1),
        ),
      if (_step == 0)
        TextButton(
          onPressed: () => _finish(0),
          child: Text('I already have a pup', style: FP.text(15, color: FP.inkMuted, weight: FontWeight.w800)),
        )
      else
        const SizedBox(height: 48),
    ]);
  }

  Widget _stepBody(BuildContext context, EdgeInsets pad) {
    switch (_step) {
      case 0:
        return _hero(context, pad);
      case 1:
        return _how(context, pad);
      case 2:
        return _rewards(context, pad);
      default:
        return _goal(context, pad);
    }
  }

  // ---------- shared bits
  Widget _pill(String text, {Color bg = FP.surface, Color fg = FP.ink, Color shadow = const Color(0x2E2A211B), Widget? trailing, Widget? leading}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999), boxShadow: [BoxShadow(color: shadow, offset: const Offset(0, 4))]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (leading != null) ...[leading, const SizedBox(width: 6)],
          Text(text, style: FP.text(14, color: fg, weight: FontWeight.w800)),
          if (trailing != null) ...[const SizedBox(width: 4), trailing],
        ]),
      );

  Widget _floaty(Widget child, {double phase = 0}) => AnimatedBuilder(
        animation: _float,
        builder: (_, c) {
          final v = (_float.value + phase) % 1.0;
          return Transform.translate(offset: Offset(0, -8 * v), child: c);
        },
        child: child,
      );

  Widget _circle(double d, Color c, {bool pulse = false}) => AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) => Transform.scale(scale: pulse ? 1 + 0.04 * _pulse.value : 1, child: child),
        child: Container(width: d, height: d, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
      );

  Widget _heading(String t, {Color color = FP.ink}) => Text(t, style: FP.display(32, color: color, height: 1.12));

  Widget _iconChip(Color bg, Widget icon) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: icon,
      );

  Widget _row(Color chip, Widget icon, String bold, String rest) => Row(children: [
        _iconChip(chip, icon),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: bold, style: FP.text(15, weight: FontWeight.w800, height: 1.33)),
              TextSpan(text: ' $rest', style: FP.text(15, height: 1.33)),
            ]),
          ),
        ),
      ]);

  Widget _card(Color edge, List<Widget> rows) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: FP.surface, borderRadius: BorderRadius.circular(FP.rLg), boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 4))]),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < rows.length; i++) ...[if (i > 0) const SizedBox(height: 12), rows[i]],
        ]),
      );

  // ---------- Step 1: hero
  Widget _hero(BuildContext context, EdgeInsets pad) {
    final app = AppScope.of(context);
    final size = MediaQuery.of(context).size;
    final hillTop = size.height * 0.70;
    return Stack(children: [
      Positioned(left: size.width / 2 - 310, top: hillTop - 160, child: _circle(620, const Color(0xFF3A70FF), pulse: true)),
      Positioned(left: size.width / 2 - 230, top: hillTop - 90, child: _circle(460, const Color(0xFF5584FF), pulse: true)),
      Positioned(left: size.width / 2 - 150, top: hillTop - 20, child: _circle(300, const Color(0xFF7B9FFF))),
      Positioned(left: size.width / 2 - 110, top: hillTop - 172, child: DogView(pup: app.pups.first, mode: DogMode.walk, width: 220)),
      Positioned(
        left: 36,
        top: hillTop - 274,
        child: _floaty(_pill('25:00', leading: const Icon(Icons.timer_outlined, size: 16, color: FP.ink))),
      ),
      Positioned(
        right: 34,
        top: hillTop - 232,
        child: _floaty(_pill('+10', bg: FP.orange, fg: FP.onColor, trailing: const BoneIcon(size: 16, color: FP.onColor)), phase: 0.5),
      ),
      Positioned(
        left: -40,
        right: -40,
        top: hillTop,
        bottom: 0,
        child: Container(
          decoration: const BoxDecoration(color: FP.surface, borderRadius: BorderRadius.vertical(top: Radius.elliptical(260, 60))),
        ),
      ),
      Positioned(
        left: 24,
        right: 24,
        top: pad.top + 64,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Focus and grow a '),
              TextSpan(text: 'big dog.', style: FP.display(42, color: FP.yellow, height: 1.1)),
            ]),
            style: FP.display(42, color: FP.onColor, height: 1.1),
          ),
          const SizedBox(height: 12),
          Text(
            '25 minutes at a time. Put your phone down, and your pup goes for a walk.',
            style: FP.text(17, color: FP.onColor, height: 1.4),
          ),
        ]),
      ),
    ]);
  }

  // ---------- Step 2: how it works
  Widget _how(BuildContext context, EdgeInsets pad) {
    final app = AppScope.of(context);
    final top = pad.top + 60;
    return Stack(children: [
      Positioned(
        left: 0,
        right: 0,
        top: top,
        height: 280,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 214, height: 66, child: Container(color: const Color(0xFFF5B400))),
          Positioned(
            left: 0,
            right: 0,
            top: 240,
            height: 6,
            child: AnimatedBuilder(
              animation: _scroll,
              builder: (_, __) => CustomPaint(painter: _RoadDashes(_scroll.value)),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(color: FP.surface, borderRadius: BorderRadius.circular(999), boxShadow: const [BoxShadow(color: FP.pressShadow, offset: Offset(0, 4))]),
                child: Text('24:59', style: FP.display(26, height: 1.2).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
              ),
            ),
          ),
          Positioned(left: 0, right: 0, top: 54, child: Center(child: DogView(pup: app.pups[1], mode: DogMode.walk, width: 280))),
        ]),
      ),
      Positioned(
        left: 24,
        right: 24,
        top: top + 296,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('How it works', style: FP.text(14, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          _heading('Every focus session is a walk'),
        ]),
      ),
      Positioned(
        left: 20,
        right: 20,
        top: top + 396,
        child: _card(const Color(0x1F2A211B), [
          _row(FP.yellowSoft, const Icon(Icons.play_arrow_rounded, size: 22, color: FP.ink), 'Start a 25-minute walk', 'with the pup you choose.'),
          _row(FP.blueSoft, const Icon(Icons.smartphone_rounded, size: 20, color: FP.blueInk), 'Phone down, pup walks.', 'Stay focused until the timer ends.'),
          _row(FP.surfaceWarm, const Icon(Icons.arrow_forward_rounded, size: 20, color: FP.ink), 'Slide to give up', 'if you must — your pup just heads home early.'),
        ]),
      ),
    ]);
  }

  // ---------- Step 3: rewards
  Widget _rewards(BuildContext context, EdgeInsets pad) {
    final app = AppScope.of(context);
    final top = pad.top + 56;
    final w = MediaQuery.of(context).size.width;
    return Stack(children: [
      Positioned(
        left: 0,
        right: 0,
        top: top,
        height: 300,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: w / 2 - 130, top: 30, child: _circle(260, const Color(0xFF3CC66F))),
          Positioned(left: w / 2 - 52, top: 0, child: _floaty(CustomPaint(size: const Size(104, 120), painter: _RosettePainter()))),
          Positioned(left: 30, top: 150, child: DogView(pup: app.pups.first, mode: DogMode.happy, width: 150)),
          Positioned(left: w - 30 - 150 - 4, top: 160, child: DogView(pup: app.pups[2], mode: DogMode.happy, width: 150)),
          Positioned(
            left: 34,
            top: 74,
            child: _floaty(_pill('+10 bones', fg: FP.greenDeep, shadow: const Color(0x800B7A3B)), phase: 0.67),
          ),
          Positioned(
            right: 30,
            top: 96,
            child: _floaty(_pill('3-day streak', shadow: const Color(0x800B7A3B)), phase: 0.33),
          ),
        ]),
      ),
      Positioned(left: 24, right: 24, top: top + 312, child: _heading('Earn bones, grow your pack', color: FP.onColor)),
      Positioned(
        left: 20,
        right: 20,
        top: top + 404,
        child: _card(FP.greenDeep, [
          _row(const Color(0xFFFFE3D3), const BoneIcon(size: 20), '10 bones per walk', 'to spend on toys, treats and outfits.'),
          _row(FP.greenSoft, const Icon(Icons.park_outlined, size: 20, color: FP.greenDeep), 'Send pups to the park', 'to play with everyone’s dogs.'),
          _row(FP.blueSoft, const PawIcon(size: 20, color: FP.blueInk), 'Unlock new pups', 'and watch them grow into big dogs.'),
        ]),
      ),
    ]);
  }

  // ---------- Step 4: daily goal
  Widget _goal(BuildContext context, EdgeInsets pad) {
    final app = AppScope.of(context);
    const defs = [
      (2, 'Easy start', '2 walks · 50 min a day', false),
      (4, 'Steady focus', '4 walks · 1h 40m a day', true),
      (6, 'Deep work', '6 walks · 2h 30m a day', false),
    ];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, pad.top + 48, 20, pad.bottom + 150),
      child: Column(children: [
        DogView(pup: app.pups.first, mode: DogMode.happy, width: 160),
        const SizedBox(height: 8),
        _heading('Set a daily goal'),
        const SizedBox(height: 6),
        Text('How many walks a day? You can change this anytime.',
            textAlign: TextAlign.center, style: FP.text(15, color: FP.inkMuted, height: 1.4)),
        const SizedBox(height: 20),
        for (final d in defs) ...[
          _GoalOption(
            walks: d.$1,
            title: d.$2,
            sub: d.$3,
            popular: d.$4,
            selected: app.dailyGoalWalks == d.$1,
            onTap: () {
              HapticFeedback.selectionClick();
              app.setDailyGoal(d.$1);
            },
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        Semantics(
          toggled: app.walkReminder,
          button: true,
          label: 'Remind me to walk at 9:00 AM',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              app.setWalkReminder(!app.walkReminder);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: FP.surfaceWarm, borderRadius: BorderRadius.circular(FP.rMd)),
              child: Row(children: [
                const Icon(Icons.notifications_none_rounded, size: 22, color: FP.ink),
                const SizedBox(width: 12),
                Expanded(child: Text('Remind me to walk at 9:00 AM', style: FP.text(15, weight: FontWeight.w800))),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 50,
                  height: 30,
                  decoration: BoxDecoration(color: app.walkReminder ? FP.green : const Color(0xFFD9D3CB), borderRadius: BorderRadius.circular(999)),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 150),
                    alignment: app.walkReminder ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(color: FP.onColor, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.label, required this.bg, required this.fg, required this.onTap});
  final IconData icon;
  final String label;
  final Color bg, fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 28, color: fg),
          ),
        ),
      );
}

class _GoalOption extends StatelessWidget {
  const _GoalOption({required this.walks, required this.title, required this.sub, required this.popular, required this.selected, required this.onTap});
  final int walks;
  final String title, sub;
  final bool popular, selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$title, $sub${popular ? ', popular' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          decoration: BoxDecoration(
            color: selected ? FP.blueSoft : FP.surface,
            borderRadius: BorderRadius.circular(FP.rMd),
            border: Border.all(color: selected ? FP.blue : FP.line, width: 2),
            boxShadow: [BoxShadow(color: selected ? const Color(0x401F5BFF) : const Color(0x0F2A211B), offset: const Offset(0, 4))],
          ),
          child: Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: selected ? FP.blue : FP.surfaceWarm, borderRadius: BorderRadius.circular(14)),
              alignment: Alignment.center,
              child: Text('$walks', style: FP.display(22, color: selected ? FP.onColor : FP.ink)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: FP.display(18, height: 1.2)),
                Text(sub, style: FP.text(13, color: FP.inkMuted)),
              ]),
            ),
            if (popular)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: FP.yellow, borderRadius: BorderRadius.circular(FP.rSm)),
                child: Text('Popular', style: FP.text(12, weight: FontWeight.w800)),
              ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: FP.surface,
                shape: BoxShape.circle,
                border: Border.all(color: selected ? FP.blue : FP.line, width: selected ? 7 : 2),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Scrolling white dashes on the road.
class _RoadDashes extends CustomPainter {
  _RoadDashes(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white;
    for (var x = -52.0 - t * 52; x < size.width; x += 52) {
      canvas.drawRect(Rect.fromLTWH(x + 52, 0, 28, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_RoadDashes old) => old.t != t;
}

/// Medal with ribbons and a bone-ish paw glyph (rewards step).
class _RosettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Source art is a 200×230 viewBox scaled to 104×120.
    canvas.scale(104 / 200, 120 / 230);
    Paint p(Color c) => Paint()..color = c;
    canvas.drawPath(
        Path()
          ..moveTo(62, 140)
          ..lineTo(40, 228)
          ..lineTo(72, 210)
          ..lineTo(92, 236)
          ..lineTo(106, 150)
          ..close(),
        p(FP.blue));
    canvas.drawPath(
        Path()
          ..moveTo(138, 140)
          ..lineTo(160, 228)
          ..lineTo(128, 210)
          ..lineTo(108, 236)
          ..lineTo(94, 150)
          ..close(),
        p(FP.blueInk));
    canvas.drawCircle(const Offset(100, 100), 86, p(FP.yellow));
    canvas.drawCircle(const Offset(100, 100), 66, p(FP.surface));
    canvas.drawCircle(const Offset(100, 100), 54, p(FP.orange));
    canvas.save();
    canvas.translate(70, 70);
    canvas.scale(2.5, 2.5);
    final w = p(FP.onColor);
    for (final o in const [Offset(6.5, 9), Offset(10, 5.4), Offset(14, 5.4), Offset(17.5, 9)]) {
      canvas.drawCircle(o, 2.3, w);
    }
    canvas.drawOval(Rect.fromCenter(center: const Offset(12, 16), width: 12.5, height: 9.5), w);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
