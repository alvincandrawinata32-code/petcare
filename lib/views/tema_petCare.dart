import 'package:flutter/material.dart';

const Color _utama = Color(0xFFC2255C);
const Color _latar = Color(0xFFFFF3F7);
const Color _teksGelap = Color(0xFF3B1F2B);

ThemeData temaPetCare(){
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: _utama, primary: _utama),
    scaffoldBackgroundColor: _latar,
    appBarTheme: const AppBarTheme(
      backgroundColor: _latar,
      foregroundColor: _teksGelap,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _utama,
        foregroundColor: Colors.white,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _utama,
        side: const BorderSide(color: _utama),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _utama
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _utama,
      foregroundColor: Colors.white,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> s) => s.contains(WidgetState.selected) ? _utama : null,
      ),
      side: const BorderSide(color: _utama, width: 2),
    ),
  );
}