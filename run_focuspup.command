#!/bin/bash
# FocusPup: set up the iOS project and run it in the Simulator.
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/flutter/bin:$HOME/fvm/default/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
flutter create --platforms=ios --org com.focuspup --project-name focuspup .
flutter pub get
flutter analyze
open -a Simulator
sleep 5
flutter run
