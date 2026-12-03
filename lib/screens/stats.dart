import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dog.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _period = 0;
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final pad = MediaQuery.of(context).padding;
    final todayIdx = DateTime.now().weekday - 1;
    final weekSum = app.weekMinutes.fold(0, (a, b) => a + b);

    late List<String> labels;
    late List<int> mins;
    late int now;
    late String word, delta;
    late int walks, bones;
    switch (_period) {
      case 0:
        labels = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        mins = app.weekMinutes;
        now = todayIdx;
        word = 'this week';
        final diff = weekSum - 425;
        delta = diff >= 0 ? '+${formatMinutes(diff)} vs last week' : '${formatMinutes(-diff)} less than last week';
        walks = app.walksDone;
        bones = app.bonesEarned;
      case 1:
        labels = const ['Wk 1', 'Wk 2', 'Wk 3', 'Wk 4', 'Wk 5'];
        mins = [380, 425, 300, 425, weekSum];
        now = 4;
        word = 'this month';
        delta = '+3h 40m vs last month';
        walks = app.walksDone + 50;
        bones = app.bonesEarned + 500;
      default:
        labels = const ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
        mins = [600, 900, 1250, 1100, 1500, 1350, 900, 1700, 1600, 1900, 2050, 1955 + weekSum];
        now = 11;
        word = 'this year';
        delta = 'Your best year so far';
        walks = app.walksDone + 643;
        bones = app.bonesEarned + 6430;
    }
    final total = mins.fold(0, (a, b) => a + b);
    final maxV = mins.fold(1, (a, b) => b > a ? b : a);
    final growPup = app.selected;

    return Container(
      color: FP.canvas,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, pad.top + 8, 20, pad.bottom + 100),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Stats', style: FP.display(30)),
            Segmented(
              labels: const ['Week', 'Month', 'Year'],
              index: _period,
              height: 32,
              expand: false,
              onChanged: (i) => setState(() {
                _period = i;
                _picked = null;
              }),
            ),
          ]),
          const SizedBox(height: 14),
          // Summary
          Container(
            constraints: const BoxConstraints(minHeight: 108),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: FP.blue, borderRadius: BorderRadius.circular(FP.rLg)),
            child: Stack(children: [
              Positioned(
                right: -40,
                top: -50,
                child: Container(width: 180, height: 180, decoration: const BoxDecoration(color: Color(0xFF3A70FF), shape: BoxShape.circle)),
              ),
              Positioned(right: 4, bottom: 2, child: DogView(pup: app.pups.first, mode: DogMode.walk, width: 140)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Focused $word', style: FP.text(14, color: FP.onColor, weight: FontWeight.w800)),
                  Text(formatMinutes(total), style: FP.display(36, color: FP.onColor, height: 1.15)),
                  Text(delta, style: FP.text(14, color: FP.onColor, weight: FontWeight.w800)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          // Chart
          FPCard(
            radius: FP.rLg,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Minutes focused', style: FP.display(18)),
                Text('Tap a bar', style: FP.text(12, color: FP.inkMuted, weight: FontWeight.w600)),
              ]),
              const SizedBox(height: 10),
              SizedBox(
                height: 150,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < mins.length; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: mins.length > 7 ? 2.5 : 5),
                        child: _Bar(
                          frac: mins[i] / maxV,
                          label: labels[i],
                          value: formatMinutes(mins[i]),
                          color: _picked == i ? FP.ink : (i == now ? FP.orange : FP.blue),
                          labelColor: i == now ? FP.ink : FP.inkMuted,
                          selected: _picked == i,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _picked = _picked == i ? null : i);
                          },
                        ),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _tile(Text(formatThousands(walks), style: FP.display(24)), 'walks done')),
            const SizedBox(width: 10),
            Expanded(child: _tile(Text('${app.streak} days', style: FP.display(24)), 'streak · best ${app.bestStreak}')),
            const SizedBox(width: 10),
            Expanded(
              child: _tile(
                Row(children: [
                  Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(formatThousands(bones), style: FP.display(24, color: FP.greenDeep)))),
                  const SizedBox(width: 4),
                  const BoneIcon(size: 18),
                ]),
                'bones earned',
              ),
            ),
          ]),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => app.setTab(4),
            child: FPCard(
              padding: const EdgeInsets.fromLTRB(8, 10, 14, 10),
              child: Row(children: [
                DogView(pup: growPup, width: 64),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('${growPup.name} is growing', style: FP.text(14, weight: FontWeight.w800)),
                      Text('${growPup.stageProgress} / ${Pup.walksPerStage} walks', style: FP.text(14, color: FP.inkMuted)),
                    ]),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: growPup.stageProgress / Pup.walksPerStage,
                        minHeight: 10,
                        color: FP.green,
                        backgroundColor: FP.surfaceWarm,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text('${growPup.walksToGrow} more walks until ${growPup.name} grows bigger',
                        style: FP.text(12, color: FP.inkMuted, weight: FontWeight.w600)),
                  ]),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(Widget big, String small) => FPCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          big,
          const SizedBox(height: 2),
          Text(small, style: FP.text(12, color: FP.inkMuted, weight: FontWeight.w600)),
        ]),
      );
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.frac,
    required this.label,
    required this.value,
    required this.color,
    required this.labelColor,
    required this.selected,
    required this.onTap,
  });

  final double frac;
  final String label, value;
  final Color color, labelColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label: $value focused',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Expanded(
            child: LayoutBuilder(builder: (context, c) {
              final h = (c.maxHeight - 24) * frac.clamp(0.03, 1.0).toDouble();
              return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(color: FP.ink, borderRadius: BorderRadius.circular(8)),
                    child: FittedBox(child: Text(value, style: FP.text(12, color: FP.onColor, weight: FontWeight.w800))),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  height: h,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(3)),
                  ),
                ),
              ]);
            }),
          ),
          const SizedBox(height: 6),
          FittedBox(child: Text(label, style: FP.text(11, color: labelColor, weight: FontWeight.w800))),
        ]),
      ),
    );
  }
}
