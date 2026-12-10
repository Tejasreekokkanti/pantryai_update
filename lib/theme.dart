import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kPrimary = Color(0xFF9C4A32);
const kPrimaryLight = Color(0xFFF3DED5);
const kBackground = Color(0xFFF7F1E7);
const kText = Color(0xFF33231D);
const kMuted = Color(0xFF75665E);
const kWarn = Color(0xFFB45309);
const kWarnLight = Color(0xFFFEF3C7);
const kBorder = Color(0xFFE5E7EB);
const kError = Color(0xFFB91C1C);
const kErrorLight = Color(0xFFFEE2E2);

ThemeData buildTheme() {
  final textTheme = GoogleFonts.manropeTextTheme(
    ThemeData.light().textTheme,
  ).copyWith(
    headlineMedium: GoogleFonts.cormorantGaramond(
      color: kText,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    headlineSmall: GoogleFonts.cormorantGaramond(
      color: kText,
      fontWeight: FontWeight.w700,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kPrimary,
      primary: kPrimary,
      surface: kBackground,
    ),
    scaffoldBackgroundColor: kBackground,
    textTheme: textTheme,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.94),
      hintStyle: const TextStyle(color: kMuted),
      prefixIconColor: kPrimary,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kBorder),
      ),
    ),
  );
}
