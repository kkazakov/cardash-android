import 'package:flutter/material.dart';

/// Curated automotive accent signals. Storage keys are preserved; display
/// names follow the current palette (green key is shown as Mint).
enum AccentChoice {
  green(
    'Mint',
    lightAccent: Color(0xFF0B7A5C),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFD9F3EB),
    darkAccent: Color(0xFF38E5B8),
    darkInk: Color(0xFF041C16),
    darkSoft: Color(0xFF0F2D27),
  ),
  blue(
    'Sky',
    lightAccent: Color(0xFF1D62E8),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFDEE9FF),
    darkAccent: Color(0xFF60A5FA),
    darkInk: Color(0xFF06162E),
    darkSoft: Color(0xFF11233D),
  ),
  amber(
    'Amber',
    lightAccent: Color(0xFFB45E00),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFFAE8C8),
    darkAccent: Color(0xFFFBBF24),
    darkInk: Color(0xFF261402),
    darkSoft: Color(0xFF32230E),
  ),
  rose(
    'Rose',
    lightAccent: Color(0xFFC0265B),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFFCE0E9),
    darkAccent: Color(0xFFFB7185),
    darkInk: Color(0xFF2B0712),
    darkSoft: Color(0xFF351621),
  ),
  violet(
    'Violet',
    lightAccent: Color(0xFF633CE0),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFEBE4FF),
    darkAccent: Color(0xFFA78BFA),
    darkInk: Color(0xFF140B33),
    darkSoft: Color(0xFF231B3E),
  ),
  teal(
    'Teal',
    lightAccent: Color(0xFF097570),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFD6F1EE),
    darkAccent: Color(0xFF2DD4BF),
    darkInk: Color(0xFF041C1A),
    darkSoft: Color(0xFF0F2C2A),
  );

  const AccentChoice(
    this.label, {
    required this.lightAccent,
    required this.lightInk,
    required this.lightSoft,
    required this.darkAccent,
    required this.darkInk,
    required this.darkSoft,
  });

  final String label;
  final Color lightAccent;
  final Color lightInk;
  final Color lightSoft;
  final Color darkAccent;
  final Color darkInk;
  final Color darkSoft;

  Color accentFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkAccent : lightAccent;
  }

  Color inkFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkInk : lightInk;
  }

  Color softFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkSoft : lightSoft;
  }

  String get storageValue => name;

  static AccentChoice fromStorage(String? value) {
    for (final choice in values) {
      if (choice.name == value) return choice;
    }
    return AccentChoice.green;
  }
}
