import 'package:flutter/material.dart';

const _darkBackground = Color(0xFF10111C);
const _darkSurface = Color(0xFF191A28);
const _darkCard = Color(0xFF202131);
const _brandPurple = Color(0xFF8A62FF);
const _brandBlue = Color(0xFF3D9BFF);

final ThemeData darkMode = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    surface: _darkBackground,
    primary: _brandPurple,
    onPrimary: _darkCard,
    secondary: _brandBlue,
    tertiary: Color(0xFFB29AFF),
    inversePrimary: Color(0xFFB8A4FF),
    primaryFixed: Color(0xFF4B3C78),
    surfaceBright: Color(0xFF303145),
    surfaceContainerLowest: Color(0xFF12131F),
    surfaceContainerLow: _darkSurface,
    surfaceContainer: _darkCard,
    surfaceContainerHigh: Color(0xFF292A3B),
    surfaceContainerHighest: Color(0xFF343549),
    onSurface: Color(0xFFF6F4FF),
    onSurfaceVariant: Color(0xFFB5B3C8),
    outline: Color(0xFF77758D),
    outlineVariant: Color(0xFF3A3B50),
  ),
  scaffoldBackgroundColor: _darkBackground,
  appBarTheme: const AppBarTheme(
    backgroundColor: _darkBackground,
    foregroundColor: Color(0xFFF6F4FF),
    elevation: 0,
    centerTitle: false,
  ),
  cardTheme: const CardThemeData(color: _darkCard, elevation: 0),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _darkSurface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF3A3B50)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF3A3B50)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _brandPurple, width: 2),
    ),
    hintStyle: const TextStyle(color: Color(0xFF9795AC)),
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) {
      return states.contains(WidgetState.selected)
          ? Colors.white
          : const Color(0xFFB5B3C8);
    }),
    trackColor: WidgetStateProperty.resolveWith((states) {
      return states.contains(WidgetState.selected)
          ? _brandPurple
          : const Color(0xFF3A3B50);
    }),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _brandPurple,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
);
