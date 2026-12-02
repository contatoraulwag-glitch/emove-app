import 'package:flutter/material.dart';

class EmoveTokens {
  static const deepGreen = Color(0xFF003E2F);
  static const electricGreen = Color(0xFF24D995);
  static const lightBackground = Color(0xFFF7FAF8);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceLow = Color(0xFFF1F4F2);
  static const lightBorder = Color(0xFFD7E1DC);
  static const lightSecondaryText = Color(0xFF586A63);
  static const darkBackground = Color(0xFF101613);
  static const darkSurface = Color(0xFF18211D);
  static const darkRaised = Color(0xFF212C27);
  static const darkBorder = Color(0xFF33443C);
  static const darkText = Color(0xFFE8F0EC);
  static const darkSecondaryText = Color(0xFFA9BBB2);

  static ThemeData lightTheme() => _theme(
    brightness: Brightness.light,
    background: lightBackground,
    surface: lightSurface,
    primaryText: const Color(0xFF16352B),
    secondaryText: lightSecondaryText,
    border: lightBorder,
  );

  static ThemeData darkTheme() => _theme(
    brightness: Brightness.dark,
    background: darkBackground,
    surface: darkSurface,
    primaryText: darkText,
    secondaryText: darkSecondaryText,
    border: darkBorder,
  );

  static ThemeData _theme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color primaryText,
    required Color secondaryText,
    required Color border,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: deepGreen,
      onPrimary: Colors.white,
      secondary: electricGreen,
      onSecondary: deepGreen,
      error: const Color(0xFFBA1A1A),
      onError: Colors.white,
      surface: surface,
      onSurface: primaryText,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: 'Plus Jakarta Sans',
      textTheme: ThemeData(
        brightness: brightness,
      ).textTheme.apply(bodyColor: primaryText, displayColor: primaryText),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: primaryText,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: electricGreen.withValues(alpha: .18),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w600, color: secondaryText),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.dark ? darkRaised : lightSurfaceLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: electricGreen, width: 2),
        ),
      ),
    );
  }
}

final ValueNotifier<ThemeMode> emoveThemeMode = ValueNotifier(ThemeMode.light);
