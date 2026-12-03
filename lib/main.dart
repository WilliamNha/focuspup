import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/park.dart';
import 'screens/pups.dart';
import 'screens/shop.dart';
import 'screens/stats.dart';
import 'screens/timer.dart';
import 'screens/welcome.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(FocusPupApp(state: AppState()));
}

class FocusPupApp extends StatelessWidget {
  const FocusPupApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'FocusPup',
        debugShowCheckedModeBanner: false,
        theme: FP.theme(),
        home: const WelcomeScreen(),
      ),
    );
  }
}

/// Main app shell: five tabs with the floating tab bar.
/// The tab bar hides while a walk (focus session) is running.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: app.tab,
              children: const [
                TimerScreen(),
                ParkScreen(),
                StatsScreen(),
                ShopScreen(),
                PupsScreen(),
              ],
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            left: 16,
            right: 16,
            bottom: app.sessionActive ? -110 : MediaQuery.of(context).padding.bottom + 8,
            child: FloatingTabBar(index: app.tab, onTap: app.setTab),
          ),
        ],
      ),
    );
  }
}
