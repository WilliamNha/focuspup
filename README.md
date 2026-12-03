# FocusPup

A Pomodoro timer for iOS where every 25-minute focus session walks a dog. Built with Flutter from the FocusPup design system.

## Run it

```bash
cd "~/Flutter Project/focuspup"
flutter create --platforms=ios --org com.focuspup --project-name focuspup .   # adds the ios/ folder, keeps lib/ and test/
flutter pub get
open -a Simulator
flutter run
```

Or double-click `run_focuspup.command`, which runs the same steps.

The only package is `google_fonts` (Fredoka and Nunito), which downloads the fonts on first launch, so the Simulator needs internet.

## Screens

| Tab / route | File | What it does |
| --- | --- | --- |
| Welcome | `lib/screens/welcome.dart` | Blue onboarding screen with a walking pup |
| Focus | `lib/screens/timer.dart` | Start a walk, see the countdown, pause, and "slide to give up" with a confirm sheet. The tab bar hides while a walk runs |
| Success | `lib/screens/success.dart` | A 2.4 s celebration: ring bloom, medal drop, confetti, pup hops in, minutes and bones count up with haptics, "Replay celebration" |
| Park | `lib/screens/park.dart` | Drawn park scene with wandering pups; tap a pup for its name bubble; a newly sent pup arrives happy |
| Stats | `lib/screens/stats.dart` | Week/Month/Year, tappable bar chart, streak and bones tiles, pup growth progress |
| Shop | `lib/screens/shop.dart` | Toys/Treats/Outfits; buying spends bones, then shows "Owned" or "Need X more" |
| Pups | `lib/screens/pups.dart` | Choose your walking pup; adopt Domino for 300 bones, Pepper unlocks at 10 focus hours |

Shared pieces live in `lib/widgets/`: the animated `DogView` (stand, walk and happy poses) and the buttons, tab bar, bone balance and segmented control. `lib/theme.dart` mirrors the design-system tokens, and `lib/state.dart` holds app state (a `ChangeNotifier` provided through an `InheritedNotifier`).

## Testing tips

- On the Focus tab, the **Demo speed** switch (on by default) runs 25 minutes in about 50 seconds. Turn it off for real sessions.
- You start with 240 bones, and each finished walk adds 10.
- `flutter test` runs the state tests in `test/widget_test.dart`.

## Not built yet

Data isn't saved between launches. Notifications, background timing and sounds aren't implemented.
