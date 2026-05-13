import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const Color background = Color(0xFF070A12);
  static const Color surface = Color(0xFF101522);
  static const Color surfaceHigh = Color(0xFF171E2E);
  static const Color border = Color(0xFF263149);
  static const Color cyan = Color(0xFF5EEAD4);
  static const Color blue = Color(0xFF60A5FA);
  static const Color amber = Color(0xFFFBBF24);
  static const Color rose = Color(0xFFFB7185);

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: cyan,
      brightness: Brightness.dark,
      background: background,
      surface: surface,
      primary: cyan,
      secondary: blue,
      tertiary: amber,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      fontFamily: 'SF Pro Display',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(height: 1.45),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: surface.withOpacity(0.92),
        indicatorColor: cyan.withOpacity(0.16),
        labelTextStyle: MaterialStateProperty.resolveWith(
          (states) => TextStyle(
            color:
                states.contains(MaterialState.selected) ? cyan : Colors.white60,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
    );
  }
}
