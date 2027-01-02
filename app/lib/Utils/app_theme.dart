import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'constants.dart';

class AppTheme {
  static Color get appAccent => Constants.appAccent;

  /// [color] for text and icons: made darker (light mode) or lighter (dark
  /// mode) only as far as needed to read it easily. Fills, bars and buttons
  /// keep the original colour.
  static Color readable(ThemeData theme, Color color) {
    final dark = theme.brightness == Brightness.dark;
    final back = (dark ? Constants.cardDarkColor : Colors.white).computeLuminance() + 0.05;
    final toward = dark ? Colors.white : Colors.black;
    var result = color;
    for (var t = 0.0; t < 0.8; t += 0.04) {
      result = Color.lerp(color, toward, t)!;
      final front = result.computeLuminance() + 0.05;
      if ((front > back ? front / back : back / front) >= 4.8) break;
    }
    return result;
  }

  /// The brand colour for text, links and icons.
  static Color accentText(BuildContext context) {
    final theme = Theme.of(context);
    return readable(theme, theme.colorScheme.primary);
  }

  /// =========================
  /// LIGHT THEME
  /// =========================
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: appAccent,
      brightness: Brightness.light,
      primary: appAccent,
      onPrimary: Colors.white,
      secondary: appAccent.withValues(alpha: 0.85),
      onSecondary: Colors.white,

      surface: const Color(0xFFF7F8FA),
      onSurface: const Color(0xFF282E3E),

      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF2F4F7),
      surfaceContainer: const Color(0xFFEFF2F6),
      surfaceContainerHigh: const Color(0xFFE6EAF0),
      surfaceContainerHighest: const Color(0xFFDDE3EA),

      error: Colors.redAccent,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Hurme',
      // Root font family enforcement
      splashFactory: InkRipple.splashFactory,
      scaffoldBackgroundColor: const Color(0xFFF9F9FB), // light background

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),

      colorScheme: colorScheme,

      // --- APP BAR ---
      appBarTheme: AppBarTheme(
        backgroundColor: appAccent.withValues(alpha: 0.95),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          fontFamily: 'Hurme',
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: appAccent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),

      // --- CARDS & SHEETS ---
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFFFFFFFF), // light cards
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: Colors.black.withValues(alpha: 0.04),
            width: 1,
          ),
        ),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFFF7F8FA),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),

      // --- LIST TILES ---
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        iconColor: colorScheme.onSurfaceVariant,
        textColor: colorScheme.onSurface,
      ),

      // --- BUTTONS ---
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Hurme',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          shadowColor: appAccent.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Hurme',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: colorScheme.outlineVariant),
          textStyle: const TextStyle(
            fontFamily: 'Hurme',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      // --- INPUT FIELDS ---
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Colors.black.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: appAccent, width: 1.5),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: Colors.black.withValues(alpha: 0.06),
        thickness: 1,
        space: 1,
      ),

      // --- SNACKBARS (match the app's toasts) ---
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF282E3E),
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentTextStyle: const TextStyle(
          fontFamily: 'Hurme',
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: const Color(0xFF8C9BFF),
      ),

      // --- TYPOGRAPHY ---
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'Hurme',
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: Color(0xFF282E3E),
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Hurme',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Color(0xFF282E3E),
        ),
        titleLarge: TextStyle(
          fontFamily: 'Hurme',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Color(0xFF282E3E),
        ),
        titleMedium: TextStyle(
          fontFamily: 'Hurme',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF282E3E),
        ),
        bodyLarge: TextStyle(fontFamily: 'Hurme', fontSize: 15, color: Color(0xFF282E3E)),
        bodyMedium: TextStyle(fontFamily: 'Hurme', fontSize: 13, color: Color(0xFF586380)),
        headlineSmall: TextStyle(fontSize: 20),
        labelLarge: TextStyle(fontSize: 13),
      ),
    );
  }

  /// =========================
  /// DARK THEME (QUIZLET STYLE)
  /// =========================
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: appAccent,
      brightness: Brightness.dark,

      primary: appAccent,
      onPrimary: Colors.white,

      secondary: appAccent.withValues(alpha: 0.85),
      onSecondary: Colors.white,

      // Quizlet-inspired dark surfaces
      surface: const Color(0xFF191C32),
      onSurface: const Color(0xFFF9FAFB),

      surfaceContainerLowest: const Color(0xFF06031A),
      surfaceContainerLow: Constants.bgColor,
      surfaceContainer: const Color(0xFF191C32),
      surfaceContainerHigh: const Color(0xFF232742),
      surfaceContainerHighest: const Color(0xFF2E3354),

      error: Colors.redAccent,
      onError: Colors.white,
    );

    final accentText = readable(ThemeData(brightness: Brightness.dark), appAccent);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Hurme',
      // Root font family enforcement
      splashFactory: InkRipple.splashFactory,

      scaffoldBackgroundColor: Constants.bgColor,

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),

      colorScheme: colorScheme,

      // --- APP BAR ---
      appBarTheme: AppBarTheme(
        backgroundColor: Constants.bgColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          fontFamily: 'Hurme',
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Constants.bgColor,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),

      // --- CARDS & SHEETS ---
      cardTheme: CardThemeData(
        elevation: 0,
        color: Constants.cardDarkColor,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF2E3856), width: 1),
        ),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFF191C32),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF191C32),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
      ),

      // --- LIST TILES ---
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        iconColor: colorScheme.onSurfaceVariant,
        textColor: colorScheme.onSurface,
      ),

      // --- BUTTONS ---
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Hurme',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Hurme',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      // Brand blue is hard to read on navy, so blue text is lighter here.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: accentText),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentText,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
          textStyle: const TextStyle(
            fontFamily: 'Hurme',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      // --- INPUT FIELDS ---
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF191C32),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: appAccent, width: 1.5),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: Colors.white.withValues(alpha: 0.12),
        thickness: 1,
        space: 1,
      ),

      // --- SNACKBARS (match the app's toasts) ---
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2E3856),
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentTextStyle: const TextStyle(
          fontFamily: 'Hurme',
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: const Color(0xFF8C9BFF),
      ),

      // --- TYPOGRAPHY ---
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'Hurme',
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Hurme',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Hurme',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Hurme',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFFF9FAFB),
        ),
        bodyLarge: TextStyle(fontFamily: 'Hurme', fontSize: 15, color: Color(0xFFE2E8F0)),
        bodyMedium: TextStyle(fontFamily: 'Hurme', fontSize: 13, color: Color(0xFFB6BAD4)),
        headlineSmall: TextStyle(fontSize: 20),
        labelLarge: TextStyle(fontSize: 13),
      ),
    );
  }
}
