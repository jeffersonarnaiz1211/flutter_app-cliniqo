import 'package:flutter/material.dart';

/// Colors taken from the web app's stylesheet (mobile/css/app.css).
// WEEK 14 / 17 - Design consistency: every colour is named here once, taken
// from the web app's stylesheet, so screens never invent their own.
abstract final class AppColors {
  static const ink = Color(0xFF2F3A8F);
  static const text = Color(0xFF23274F);
  static const muted = Color(0xFF6B6F85);
  static const line = Color(0xFFD3D4DC);
  static const field = Color(0xFF8D8F9C);
  static const card = Color(0xFFE4E6FA);
  static const soft = Color(0xFFF3F4FC);
  static const okBg = Color(0xFFB6F5B0);
  static const okFg = Color(0xFF14501F);
  static const badBg = Color(0xFFFFD9D9);
  static const badFg = Color(0xFFA3262B);
  static const waitBg = Color(0xFFFFF3C4);
  static const waitFg = Color(0xFF7A5200);
  static const muteBg = Color(0xFFE6E6EA);
  static const muteFg = Color(0xFF555555);
  static const badge = Color(0xFFD12B34);
  static const chipSubOnInk = Color(0xFFD8DCFF);
}

/// Text styles shared across screens.
// Text styles reused by all screens, so headings look the same everywhere.
abstract final class AppText {
  static const h1 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const h2 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const h3 = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const body = TextStyle(fontSize: 15, color: AppColors.text);
  static const sub = TextStyle(fontSize: 13.5, color: AppColors.muted);
}

/// WEEK 14 / 17 - App-wide ThemeData. Setting the look of buttons, fields,
/// the app bar and the bottom bar once here means no screen has to style
/// them again, and a design change is one edit.
ThemeData buildTheme() {
  final radius = BorderRadius.circular(12);
  final buttonShape = RoundedRectangleBorder(borderRadius: radius);
  const buttonText = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );
  OutlineInputBorder border(Color color, [double width = 1.5]) =>
      OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );

  // Start from a generated colour scheme, then pin the key colours to the
  // Cliniqo palette.
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.ink).copyWith(
    primary: AppColors.ink,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.text,
    error: AppColors.badFg,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: Colors.white,
    textTheme: const TextTheme(
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
    ),
    // Buttons: 48 px tall (an easy tap target) with rounded corners.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.ink, width: 1.5),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink,
        textStyle: buttonText.copyWith(decoration: TextDecoration.underline),
      ),
    ),
    // Text fields: rounded outline that turns blue when focused and red on error.
    inputDecorationTheme: InputDecorationThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: border(AppColors.field),
      focusedBorder: border(AppColors.ink, 2),
      errorBorder: border(AppColors.badFg),
      focusedErrorBorder: border(AppColors.badFg, 2),
      hintStyle: const TextStyle(color: AppColors.field),
    ),
    // Bottom navigation: the selected tab is blue and bold.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.card,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w400,
          color: states.contains(WidgetState.selected)
              ? AppColors.ink
              : AppColors.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.ink
              : AppColors.muted,
        ),
      ),
    ),
    // Snackbars float above the bottom bar.
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.text,
    ),
    // Bottom sheets: rounded top corners.
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    ),
  );
}
