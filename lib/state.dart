import 'package:flutter/material.dart';

class Pup {
  Pup({
    required this.id,
    required this.name,
    required this.coat,
    required this.shade,
    required this.collar,
    this.long = false,
    this.spots = false,
    this.walks = 0,
    this.priceBones,
    this.unlockMinutes,
    this.unlocked = true,
  });

  final String id;
  final String name;
  final Color coat;
  final Color shade;
  final Color collar;
  final bool long;
  final bool spots;
  int walks;
  final int? priceBones;
  final int? unlockMinutes;
  bool unlocked;

  /// Walks needed per growth stage ("grow a big dog").
  static const walksPerStage = 6;
  int get stageProgress => walks % walksPerStage;
  int get walksToGrow => walksPerStage - stageProgress;
}

class ShopItem {
  const ShopItem(this.id, this.name, this.price, this.category, {this.sale = false});
  final String id;
  final String name;
  final int price;
  final String category;
  final bool sale;
}

class ParkVisit {
  ParkVisit(this.pupId, this.at);
  final String pupId;
  final DateTime at;
}

class AppState extends ChangeNotifier {
  AppState() {
    final today = DateTime.now().weekday - 1; // Mon = 0
    const sample = [45, 75, 25, 100, 50, 125, 75];
    weekMinutes = List.generate(7, (i) => i < today ? sample[i] : 0);
  }

  // ---- Currency & navigation
  int bones = 240;
  int tab = 0; // 0 Focus, 1 Park, 2 Stats, 3 Shop, 4 Pups
  bool sessionActive = false;
  bool demoSpeed = false; // when on, 1s = 30s so a walk takes ~50s while testing

  void setTab(int i) {
    tab = i;
    notifyListeners();
  }

  void setSessionActive(bool v) {
    if (sessionActive == v) return;
    sessionActive = v;
    notifyListeners();
  }

  void toggleDemo() {
    demoSpeed = !demoSpeed;
    notifyListeners();
  }

  // ---- Onboarding preferences
  int dailyGoalWalks = 4;
  bool walkReminder = true;

  void setDailyGoal(int walks) {
    dailyGoalWalks = walks;
    notifyListeners();
  }

  void setWalkReminder(bool v) {
    walkReminder = v;
    notifyListeners();
  }

  // ---- Pups
  final List<Pup> pups = [
    Pup(id: 'biscuit', name: 'Biscuit', coat: const Color(0xFFF5A03C), shade: const Color(0xFFD9832A), collar: const Color(0xFF2A211B), walks: 7),
    Pup(id: 'wiener', name: 'Wiener', coat: const Color(0xFF93592E), shade: const Color(0xFF6E3F1E), collar: const Color(0xFF1F5BFF), long: true, walks: 4),
    Pup(id: 'bruno', name: 'Bruno', coat: const Color(0xFFC9A27A), shade: const Color(0xFF8A6343), collar: const Color(0xFFD93A2B), spots: true),
    Pup(id: 'maple', name: 'Maple', coat: const Color(0xFFF2D3A8), shade: const Color(0xFF2A211B), collar: const Color(0xFF12A150), spots: true),
    Pup(id: 'domino', name: 'Domino', coat: const Color(0xFFFFFFFF), shade: const Color(0xFF2A211B), collar: const Color(0xFFF26B1D), spots: true, priceBones: 300, unlocked: false),
    Pup(id: 'pepper', name: 'Pepper', coat: const Color(0xFF3A2F28), shade: const Color(0xFF5A4A3E), collar: const Color(0xFFFFC21A), long: true, unlockMinutes: 600, unlocked: false),
  ];
  String selectedId = 'biscuit';
  Pup get selected => pups.firstWhere((p) => p.id == selectedId);
  Pup pupById(String id) => pups.firstWhere((p) => p.id == id, orElse: () => friends.firstWhere((p) => p.id == id));

  void select(String id) {
    final p = pups.firstWhere((p) => p.id == id);
    if (!p.unlocked) return;
    selectedId = id;
    notifyListeners();
  }

  /// Returns null on success, or a reason it can't unlock.
  String? unlock(Pup p) {
    if (p.unlocked) return null;
    if (p.priceBones != null) {
      if (bones < p.priceBones!) return 'You need ${p.priceBones! - bones} more bones.';
      bones -= p.priceBones!;
    } else if (p.unlockMinutes != null) {
      if (totalMinutes < p.unlockMinutes!) {
        final left = p.unlockMinutes! - totalMinutes;
        return 'Focus ${left ~/ 60}h ${left % 60}m more to meet ${p.name}.';
      }
    }
    p.unlocked = true;
    selectedId = p.id;
    notifyListeners();
    return null;
  }

  // Other people's dogs that hang out in the park.
  final List<Pup> friends = [
    Pup(id: 'mochi', name: 'Mochi', coat: const Color(0xFFFFFFFF), shade: const Color(0xFFE3D9CC), collar: const Color(0xFFF26B1D), walks: 4),
    Pup(id: 'pepper-f', name: 'Pip', coat: const Color(0xFF2A211B), shade: const Color(0xFF5A4A3E), collar: const Color(0xFFFFC21A), long: true, walks: 6),
  ];

  // ---- Sessions & stats
  late List<int> weekMinutes;
  int walksDone = 20;
  int streak = 3;
  int bestStreak = 9;
  int bonesEarned = 200;
  int totalMinutesBase = 540;
  int get totalMinutes => totalMinutesBase + weekMinutes.fold(0, (a, b) => a + b);

  static const sessionMinutes = 25;
  static const rewardBones = 10;

  void completeSession() {
    final p = selected;
    p.walks += 1;
    walksDone += 1;
    bones += rewardBones;
    bonesEarned += rewardBones;
    weekMinutes[DateTime.now().weekday - 1] += sessionMinutes;
    notifyListeners();
  }

  // ---- Park
  final List<ParkVisit> parkVisits = [
    ParkVisit('bruno', DateTime.now().subtract(const Duration(days: 2))),
    ParkVisit('maple', DateTime.now().subtract(const Duration(days: 1))),
  ];

  void sendToPark(String pupId) {
    parkVisits.removeWhere((v) => v.pupId == pupId);
    parkVisits.add(ParkVisit(pupId, DateTime.now()));
    tab = 1;
    notifyListeners();
  }

  // ---- Shop
  static const shopItems = [
    ShopItem('bone', 'Squeaky bone', 48, 'toys', sale: true),
    ShopItem('frisbee', 'Frisbee', 90, 'toys'),
    ShopItem('ball', 'Tennis ball', 40, 'toys'),
    ShopItem('rope', 'Rope tug', 75, 'toys'),
    ShopItem('jar', 'Biscuit jar', 30, 'treats'),
    ShopItem('pb', 'Peanut butter', 50, 'treats'),
    ShopItem('treat', 'Chewy stick', 20, 'treats'),
    ShopItem('cake', 'Pup cake', 120, 'treats'),
    ShopItem('hat', 'Party hat', 150, 'outfits'),
    ShopItem('bandana', 'Bandana', 80, 'outfits'),
    ShopItem('shades', 'Sunglasses', 300, 'outfits'),
    ShopItem('coat', 'Rain coat', 220, 'outfits'),
  ];
  final Set<String> owned = {'ball'};

  bool buy(ShopItem item) {
    if (owned.contains(item.id) || bones < item.price) return false;
    bones -= item.price;
    owned.add(item.id);
    notifyListeners();
    return true;
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

String formatMinutes(int m) {
  if (m < 60) return '${m}m';
  final h = m ~/ 60, r = m % 60;
  return r == 0 ? '${h}h' : '${h}h ${r}m';
}

String formatThousands(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}
