import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';

/// Central theme builder. Reads color tokens from [AppColors] and wires
/// real fonts (via google_fonts): Inter as the clean, SF-like system face,
/// plus a handwritten script reserved for the few tender details.
class AppTheme {
  AppTheme._();

  /// Base style for headings (large titles). Screens apply
  /// `.copyWith(fontSize:, color:, ...)` on top of this.
  static TextStyle get headingFont => GoogleFonts.inter(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.15,
        color: AppColors.darkText,
      );

  /// Handwritten accent — only for special touches ("lo bueno", signature,
  /// letter title). Don't use it for body text.
  static TextStyle get scriptFont => GoogleFonts.dancingScript(
        fontWeight: FontWeight.w600,
        height: 1.1,
      );

  /// Marker-style graffiti face — section titles only, never body text.
  static TextStyle get graffitiFont => GoogleFonts.permanentMarker(
        color: AppColors.deepBlue,
        height: 1.15,
        letterSpacing: 0.2,
      );

  /// Hand-marker face for the letter written on the wall (readable at
  /// length, unlike [graffitiFont]).
  static TextStyle get handFont => GoogleFonts.caveat(
        color: AppColors.deepBlue,
        fontWeight: FontWeight.w500,
        height: 1.35,
      );

  /// Body copy style (17pt, iOS body size).
  static TextStyle get body => GoogleFonts.inter(
        fontSize: 17,
        height: 1.55,
        letterSpacing: -0.2,
        color: AppColors.darkText,
      );

  /// Secondary / caption copy.
  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 13,
        height: 1.35,
        color: AppColors.secondaryText,
      );

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.accentBlue,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.accentBlue,
      secondary: AppColors.brightBlue,
      surface: AppColors.surface,
      onSurface: AppColors.darkText,
    );

    final textTheme = GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.darkText, displayColor: AppColors.darkText)
        .copyWith(
          displayLarge: headingFont.copyWith(fontSize: 34),
          displayMedium: headingFont.copyWith(fontSize: 28),
          titleLarge: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
            color: AppColors.darkText,
          ),
          bodyLarge: body,
          bodyMedium: body.copyWith(fontSize: 15),
          bodySmall: caption,
        );

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      primaryColor: AppColors.accentBlue,
      textTheme: textTheme,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
