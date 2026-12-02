import 'package:flutter/material.dart';

class FaceSdkTheme {
  static const brand = Color(0xFF2456EE);
  static const canvas = Color(0xFFFAFAF7);

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          surface: canvas,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: canvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: Color(0xFF141A22),
          elevation: 0,
        ),
      );
}