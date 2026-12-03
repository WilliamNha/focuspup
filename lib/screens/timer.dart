import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dog.dart';
import 'success.dart';

enum _Phase { idle, running, paused }

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const total = AppState.sessionMinutes * 60;
  int _left = total;
  // Wall-clock bookkeeping: remaining seconds at the last (re)start, and when that was.
  double _leftAtResume = total.toDouble();
  DateTime? _resumedAt;
  _Phase _phase = _Phase.idle;
  Timer? _ticker;
  String? _note;

  late final AnimationController _ground =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  double get _speed => AppScope.read(context).demoSpeed ? 30 : 1;

  /// Seconds left right now, from real elapsed time (survives backgrounding).
  int _remaining() {
    final at = _resumedAt;
    if (at == null) return _left;
    final elapsed = DateTime.now().difference(at).inMilliseconds / 1000 * _speed;
    return (_leftAtResume - elapsed).ceil().clamp(0, total).toInt();
  }

  void _markResume() {
    _leftAtResume = _left.toDouble();
    _resumedAt = DateTime.now();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _ground.dispose();
    super.dispose();
  }

  void _start() {
    HapticFeedback.mediumImpact();
    setState(() {
      _phase = _Phase.running;
      _note = null;
    });
    AppScope.read(context).setSessionActive(true);
    _ground.repeat();
    _markResume();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    if (_phase != _Phase.running) return;
    final left = _remaining();
    if (left != _left) setState(() => _left = left);
    if (_left == 0) _finish();
  }

  void _togglePause() {
    HapticFeedback.selectionClick();
    if (_phase == _Phase.running) {
      _left = _remaining(); // freeze the clock
      _resumedAt = null;
    } else {
      _markResume();
    }
    setState(() => _phase = _phase == _Phase.running ? _Phase.paused : _Phase.running);
    _phase == _Phase.running ? _ground.repeat() : _ground.stop();
  }

  void _reset() {
    _ticker?.cancel();
    _ground.stop();
    _resumedAt = null;
    setState(() {
      _phase = _Phase.idle;
      _left = total;
    });
    AppScope.read(context).setSessionActive(false);
  }

  Future<void> _finish() async {
    final app = AppScope.read(context);
    final pup = app.selected;
    _reset();
    app.completeSession();
    HapticFeedback.heavyImpact();
    await Navigator.of(context).push(PageRouteBuilder(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, __, ___) => SuccessScreen(pup: pup),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  Future<void> _askGiveUp() async {
    final app = AppScope.read(context);
    final name = app.selected.name;
    final wasRunning = _phase == _Phase.running;
    if (wasRunning) _togglePause();
    HapticFeedback.mediumImpact();
    final end = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: FP.surface,
      barrierColor: const Color(0x732A211B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(FP.rLg))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('End $name’s walk?', style: FP.display(26)),
              const SizedBox(height: 12),
              Text('$name will head home without bones this time. You can start a new walk whenever you’re ready.',
                  style: FP.text(16, color: FP.inkMuted, weight: FontWeight.w600, height: 1.4)),
              const SizedBox(height: 20),
              ChunkyButton(label: 'Keep walking', onTap: () => Navigator.pop(ctx, false)),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                child: Text('End walk', style: FP.text(16, color: FP.danger, weight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (end == true) {
      _reset();
      setState(() => _note = '$name had a short walk today. Ready when you are.');
    } else if (wasRunning && _phase == _Phase.paused) {
      _togglePause();
    }
  }

  String get _clock =>
      '${(_left ~/ 60).toString().padLeft(2, '0')}:${(_left % 60).toString().padLeft(2, '0')}';

  String _mood(String name) {
    if (_phase == _Phase.idle) return _note ?? '$name is waiting at the door';
    if (_phase == _Phase.paused) return '$name is sitting patiently';
    final frac = 1 - _left / total;
    const moods = [
      'is off on a sniff adventure',
      'has their nose to the ground',
      'is halfway there — keep it up',
      'can see the park from here',
      'is on the last stretch',
    ];
    return '$name ${moods[(frac * 5).floor().clamp(0, 4).toInt()]}';
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final pup = app.selected;
    final pad = MediaQuery.of(context).padding;
    final w = MediaQuery.of(context).size.width;
    final idle = _phase == _Phase.idle;
    final todayWalks = app.weekMinutes[DateTime.now().weekday - 1] ~/ AppState.sessionMinutes;

    return Container(
      color: FP.yellow,
      child: Stack(
        children: [
          Positioned(
            left: 20,
            right: 20,
            top: pad.top + 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: FP.yellowSoft, borderRadius: BorderRadius.circular(999)),
                  child: Row(children: [
                    const PawIcon(size: 16),
                    const SizedBox(width: 6),
                    Text(idle ? 'Walking ${pup.name}' : 'Walking ${pup.name}', style: FP.text(14, weight: FontWeight.w800)),
                  ]),
                ),
                Text('Walk ${todayWalks + 1} today', style: FP.text(14, weight: FontWeight.w800)),
              ],
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: pad.top + 70,
            child: Text(_mood(pup.name),
                textAlign: TextAlign.center, style: FP.display(22, height: 1.25)),
          ),
          // Ground + dog
          Positioned(
            left: 0,
            right: 0,
            top: pad.top + 150,
            height: 260,
            child: Stack(children: [
              Positioned(left: 0, right: 0, top: 196, height: 64, child: Container(color: const Color(0xFFF5B400))),
              Positioned(
                left: 0,
                right: 0,
                top: 222,
                height: 6,
                child: AnimatedBuilder(
                  animation: _ground,
                  builder: (_, __) => CustomPaint(painter: _DashPainter(_ground.value)),
                ),
              ),
              Positioned(
                left: (w - 310) / 2,
                top: 0,
                child: DogView(
                  pup: pup,
                  width: 310,
                  mode: _phase == _Phase.running ? DogMode.walk : DogMode.stand,
                ),
              ),
            ]),
          ),
          // Clock + controls
          Positioned(
            left: 0,
            right: 0,
            top: pad.top + 432,
            child: Column(children: [
              Semantics(
                label: 'Time left $_clock',
                child: Text(_clock,
                    style: FP.display(84, height: 1).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
              ),
              const SizedBox(height: 16),
              Container(
                width: 240,
                height: 8,
                decoration: BoxDecoration(color: FP.yellowSoft, borderRadius: BorderRadius.circular(4)),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: (1 - _left / total).clamp(0.0, 1.0).toDouble(),
                  child: Container(decoration: BoxDecoration(color: FP.ink, borderRadius: BorderRadius.circular(4))),
                ),
              ),
              const SizedBox(height: 20),
              if (!idle)
                Semantics(
                  button: true,
                  label: _phase == _Phase.running ? 'Pause walk' : 'Resume walk',
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: _togglePause,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: FP.surface,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: FP.pressShadow, offset: Offset(0, 4))],
                      ),
                      child: Icon(_phase == _Phase.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          size: 30, color: FP.ink),
                    ),
                  ),
                ),
            ]),
          ),
          // Bottom: start or slide to give up
          Positioned(
            left: 20,
            right: 20,
            bottom: idle ? pad.bottom + 92 : pad.bottom + 20,
            child: idle
                ? Column(children: [
                    GestureDetector(
                      onTap: app.toggleDemo,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('Demo speed (25 min in 50 s)', style: FP.text(14, weight: FontWeight.w800)),
                        const SizedBox(width: 8),
                        Switch.adaptive(
                          value: app.demoSpeed,
                          onChanged: (_) => app.toggleDemo(),
                          activeTrackColor: FP.ink,
                        ),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    ChunkyButton(label: 'Start walk', onTap: _start),
                  ])
                : SlideToGiveUp(onComplete: _askGiveUp),
          ),
        ],
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = FP.surface;
    const dash = 28.0, gap = 24.0, period = dash + gap;
    var x = -t * period;
    while (x < size.width) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 0, dash, size.height), const Radius.circular(3)),
        p,
      );
      x += period;
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.t != t;
}

/// "Slide to give up" — a session can't be ended by an accidental tap.
class SlideToGiveUp extends StatefulWidget {
  const SlideToGiveUp({super.key, required this.onComplete});
  final VoidCallback onComplete;

  @override
  State<SlideToGiveUp> createState() => _SlideToGiveUpState();
}

class _SlideToGiveUpState extends State<SlideToGiveUp> with SingleTickerProviderStateMixin {
  double _x = 0;
  late final AnimationController _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 260))
    ..addListener(() => setState(() => _x = _from * (1 - Curves.easeOutBack.transform(_back.value))));
  double _from = 0;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final max = c.maxWidth - 56;
      final frac = (_x / max).clamp(0.0, 1.0).toDouble();
      return Semantics(
        button: true,
        label: 'Give up this walk',
        onTap: widget.onComplete,
        excludeSemantics: true,
        child: Container(
          height: 56,
          decoration: BoxDecoration(color: FP.yellowSoft, borderRadius: BorderRadius.circular(999)),
          child: Stack(children: [
            Center(
              child: Opacity(
                opacity: (1 - frac * 1.4).clamp(0.0, 1.0).toDouble(),
                child: Text('Slide to give up', style: FP.text(15, weight: FontWeight.w800)),
              ),
            ),
            Positioned(
              left: 4 + _x,
              top: 4,
              child: GestureDetector(
                onHorizontalDragUpdate: (d) {
                  _back.stop();
                  setState(() => _x = (_x + d.delta.dx).clamp(0, max).toDouble());
                },
                onHorizontalDragEnd: (_) {
                  if (_x / max > 0.85) {
                    setState(() => _x = 0);
                    widget.onComplete();
                  } else {
                    _from = _x;
                    _back.forward(from: 0);
                  }
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(color: FP.ink, shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_forward_rounded, color: FP.onColor),
                ),
              ),
            ),
          ]),
        ),
      );
    });
  }
}
