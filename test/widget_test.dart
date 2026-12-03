import 'package:flutter_test/flutter_test.dart';
import 'package:focuspup/state.dart';

void main() {
  test('completing a walk pays bones and grows the pup', () {
    final app = AppState();
    final before = app.bones;
    final walks = app.selected.walks;
    app.completeSession();
    expect(app.bones, before + AppState.rewardBones);
    expect(app.selected.walks, walks + 1);
  });

  test('shop purchase spends bones once', () {
    final app = AppState();
    final item = AppState.shopItems.firstWhere((i) => i.id == 'frisbee');
    expect(app.buy(item), isTrue);
    expect(app.bones, 240 - item.price);
    expect(app.buy(item), isFalse);
  });

  test('locked pup needs enough bones', () {
    final app = AppState();
    final domino = app.pups.firstWhere((p) => p.id == 'domino');
    expect(app.unlock(domino), isNotNull);
    app.bones = 400;
    expect(app.unlock(domino), isNull);
    expect(app.selectedId, 'domino');
  });

  test('sending a pup to the park switches to the Park tab', () {
    final app = AppState();
    app.sendToPark('biscuit');
    expect(app.tab, 1);
    expect(app.parkVisits.last.pupId, 'biscuit');
  });
}
