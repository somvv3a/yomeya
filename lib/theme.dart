import 'package:flutter/material.dart';

/// Design system for «يومية».
///
/// One palette, one type scale, one spacing scale, one radius family and one
/// shadow family. Every screen reads from here so the product stays coherent.
class YColors {
  static const ink = Color(0xFF10201C);
  static const primary = Color(0xFF0E5B4C);
  static const primaryDark = Color(0xFF093F35);
  static const primarySoft = Color(0xFFE4EFEB);
  static const accent = Color(0xFFE09B2D);
  static const accentSoft = Color(0xFFFCF1DF);
  static const bg = Color(0xFFF7F5F0);
  static const card = Color(0xFFFFFFFF);
  static const muted = Color(0xFF6E7B77);
  static const border = Color(0xFFE5E1D8);
  static const success = Color(0xFF14795D);
  static const successSoft = Color(0xFFE3F2EC);
  static const danger = Color(0xFFB3261E);
  static const dangerSoft = Color(0xFFFBEAE8);
}

class YSpace {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

class YRadius {
  static const input = 14.0;
  static const card = 18.0;
  static const sheet = 26.0;
  static const pill = 999.0;
}

class YShadow {
  static const soft = [
    BoxShadow(color: Color(0x0F10201C), blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const lifted = [
    BoxShadow(color: Color(0x1A10201C), blurRadius: 28, offset: Offset(0, 10)),
  ];
}

class YText {
  static const display = TextStyle(
      fontSize: 26, fontWeight: FontWeight.w800, height: 1.25, color: YColors.ink);
  static const h1 = TextStyle(
      fontSize: 20, fontWeight: FontWeight.w700, height: 1.3, color: YColors.ink);
  static const h2 = TextStyle(
      fontSize: 17, fontWeight: FontWeight.w700, height: 1.35, color: YColors.ink);
  static const body = TextStyle(
      fontSize: 14.5, fontWeight: FontWeight.w400, height: 1.65, color: YColors.ink);
  static const bodyStrong = TextStyle(
      fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.6, color: YColors.ink);
  static const label = TextStyle(
      fontSize: 13, fontWeight: FontWeight.w600, height: 1.4, color: YColors.muted);
  static const micro = TextStyle(
      fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.3, color: YColors.muted);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: YColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: YColors.primary,
      primary: YColors.primary,
      secondary: YColors.accent,
      surface: YColors.card,
      error: YColors.danger,
    ),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Cairo',
      bodyColor: YColors.ink,
      displayColor: YColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: YColors.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: YText.h1,
      iconTheme: IconThemeData(color: YColors.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: YColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFCFD6D2),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: YSpace.xl),
        textStyle: const TextStyle(
            fontFamily: 'Cairo', fontSize: 15.5, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(YRadius.input)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: YColors.primary,
        minimumSize: const Size(0, 54),
        side: const BorderSide(color: YColors.border, width: 1.4),
        textStyle: const TextStyle(
            fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(YRadius.input)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: YColors.primary,
        textStyle: const TextStyle(
            fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: YColors.card,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: YSpace.l, vertical: 18),
      hintStyle: YText.body.copyWith(color: const Color(0xFF9AA5A1)),
      labelStyle: YText.label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(YRadius.input),
        borderSide: const BorderSide(color: YColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(YRadius.input),
        borderSide: const BorderSide(color: YColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(YRadius.input),
        borderSide: const BorderSide(color: YColors.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(YRadius.input),
        borderSide: const BorderSide(color: YColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(YRadius.input),
        borderSide: const BorderSide(color: YColors.danger, width: 1.6),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: YColors.card,
      selectedColor: YColors.primary,
      side: const BorderSide(color: YColors.border),
      labelStyle: const TextStyle(
          fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w600),
      shape: const StadiumBorder(),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: YColors.ink,
      contentTextStyle:
          const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YRadius.input)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: YColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(YRadius.sheet)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: YColors.border, thickness: 1),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: YColors.primary),
    splashFactory: InkSparkle.splashFactory,
  );
}
