import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dog.dart';

class PupsScreen extends StatelessWidget {
  const PupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final pad = MediaQuery.of(context).padding;

    return Container(
      color: FP.canvas,
      child: Stack(children: [
        ListView(
          padding: EdgeInsets.fromLTRB(20, pad.top + 8, 20, pad.bottom + 170),
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Your pups', style: FP.display(30)),
                  const SizedBox(height: 4),
                  Text('Tap a pup to take it on your next walk.', style: FP.text(15, color: FP.inkMuted, weight: FontWeight.w600)),
                ]),
              ),
              BoneBalance(bones: app.bones),
            ]),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.98,
              children: [for (final p in app.pups) _PupCard(pup: p, selected: p.id == app.selectedId)],
            ),
          ],
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: pad.bottom + 88,
          child: ChunkyButton(
            label: 'Walk with ${app.selected.name}',
            background: FP.blue,
            edge: FP.blueInk,
            trailing: const Icon(Icons.arrow_forward_rounded, color: FP.onColor, size: 20),
            onTap: () => app.setTab(0),
          ),
        ),
      ]),
    );
  }
}

class _PupCard extends StatelessWidget {
  const _PupCard({required this.pup, required this.selected});
  final Pup pup;
  final bool selected;

  Future<void> _tap(BuildContext context) async {
    final app = AppScope.read(context);
    HapticFeedback.selectionClick();
    if (pup.unlocked) {
      app.select(pup.id);
      return;
    }
    final byBones = pup.priceBones != null;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: FP.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(FP.rLg))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: DogView(pup: pup, width: 180, mode: DogMode.happy)),
            const SizedBox(height: 8),
            Text('Meet ${pup.name}', style: FP.display(26)),
            const SizedBox(height: 8),
            Text(
              byBones
                  ? 'Adopt ${pup.name} for ${pup.priceBones} bones. You have ${app.bones}.'
                  : '${pup.name} joins after ${pup.unlockMinutes! ~/ 60} hours of focus. You’re at ${formatMinutes(app.totalMinutes)}.',
              style: FP.text(16, color: FP.inkMuted, weight: FontWeight.w600, height: 1.4),
            ),
            const SizedBox(height: 20),
            ChunkyButton(label: byBones ? 'Adopt for ${pup.priceBones} bones' : 'Unlock ${pup.name}', onTap: () => Navigator.pop(ctx, true)),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text('Not now', style: FP.text(16, color: FP.inkMuted)),
            ),
          ]),
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final err = app.unlock(pup);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: FP.ink,
      content: Text(err ?? '${pup.name} joined your pack!', style: FP.text(15, color: FP.onColor)),
    ));
    if (err == null) HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context) {
    final locked = !pup.unlocked;
    final meta = locked
        ? (pup.priceBones != null ? '${pup.priceBones} bones' : '${pup.unlockMinutes! ~/ 60}h of focus')
        : (pup.walks == 0 ? 'New pup' : '${pup.walks} walks');
    return Semantics(
      button: true,
      selected: selected,
      label: '${pup.name}, $meta${locked ? ', locked' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => _tap(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
          decoration: BoxDecoration(
            color: selected ? FP.blueSoft : FP.surfaceWarm,
            borderRadius: BorderRadius.circular(FP.rMd),
            border: Border.all(color: selected ? FP.blue : Colors.transparent, width: 2),
            boxShadow: const [BoxShadow(color: Color(0x1A2A211B), offset: Offset(0, 4))],
          ),
          child: Stack(children: [
            Column(children: [
              Expanded(child: Opacity(opacity: locked ? 0.6 : 1, child: FittedBox(child: DogView(pup: pup, width: 120, greyed: locked)))),
              Text(pup.name, style: FP.display(19)),
              Text(meta, style: FP.text(13, color: FP.inkMuted, weight: FontWeight.w600)),
            ]),
            if (selected)
              Positioned(
                top: 0,
                right: 2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(color: FP.blue, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, size: 16, color: FP.onColor),
                ),
              ),
            if (locked)
              Positioned(
                top: 0,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: FP.ink, borderRadius: BorderRadius.circular(FP.rSm)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.lock_rounded, size: 12, color: FP.onColor),
                    const SizedBox(width: 4),
                    Text(pup.priceBones != null ? '${pup.priceBones}' : '${pup.unlockMinutes! ~/ 60}h',
                        style: FP.text(12, color: FP.onColor, weight: FontWeight.w800)),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
