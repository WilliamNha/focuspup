import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// FocusPup design tokens (mirrors the FocusPup Design System).
class FP {
  static const canvas = Color(0xFFFFF8E8);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceWarm = Color(0xFFF5F0E8);
  static const line = Color(0xFFE8DFD2);
  static const ink = Color(0xFF2A211B);
  static const inkMuted = Color(0xFF6B5E53);
  static const onColor = Color(0xFFFFFFFF);
  static const blue = Color(0xFF1F5BFF);
  static const blueSoft = Color(0xFFE6EDFF);
  static const blueInk = Color(0xFF1747CC);
  static const yellow = Color(0xFFFFC21A);
  static const yellowSoft = Color(0xFFFFE7A3);
  static const green = Color(0xFF12A150);
  static const greenDeep = Color(0xFF0B7A3B);
  static const greenSoft = Color(0xFFE7F6EC);
  static const sky = Color(0xFF4DB2FF);
  static const orange = Color(0xFFF26B1D);
  static const pupTan = Color(0xFFF5A03C);
  static const pupBrown = Color(0xFF93592E);
  static const danger = Color(0xFFD93A2B);

  static const pressShadow = Color(0x2E2A211B); // ink @ 18%
  static const floatShadow = Color(0x292A211B); // ink @ 16%

  static const rSm = 10.0, rMd = 18.0, rLg = 28.0;

  static TextStyle display(double size,
          {Color color = ink, FontWeight weight = FontWeight.w600, double? height}) =>
      GoogleFonts.fredoka(fontSize: size, fontWeight: weight, color: color, height: height);

  static TextStyle text(double size,
          {Color color = ink, FontWeight weight = FontWeight.w700, double? height}) =>
      GoogleFonts.nunito(fontSize: size, fontWeight: weight, color: color, height: height);

  static ThemeData theme() => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue, surface: surface),
        textTheme: GoogleFonts.nunitoTextTheme(),
        splashFactory: NoSplash.splashFactory,
      );
}
