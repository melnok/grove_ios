import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'grove_colors.dart';

abstract final class GroveTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: GroveColors.darkGreen,
        secondary: GroveColors.brightGreen,
        surface: GroveColors.bg,
        onSurface: GroveColors.text,
        error: GroveColors.errorText,
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor: GroveColors.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,

      // ── Texto ─────────────────────────────────────────────────────────────
      textTheme: TextTheme(
        displayLarge: GoogleFonts.cormorantGaramond(
          fontSize: 52, fontWeight: FontWeight.w600, color: GroveColors.text,
        ),
        displayMedium: GoogleFonts.cormorantGaramond(
          fontSize: 40, fontWeight: FontWeight.w600, color: GroveColors.text,
        ),
        displaySmall: GoogleFonts.cormorantGaramond(
          fontSize: 32, fontWeight: FontWeight.w500, color: GroveColors.text,
        ),
        headlineLarge: GoogleFonts.cormorantGaramond(
          fontSize: 28, fontWeight: FontWeight.w600, color: GroveColors.text,
        ),
        headlineMedium: GoogleFonts.cormorantGaramond(
          fontSize: 24, fontWeight: FontWeight.w500, color: GroveColors.text,
        ),
        headlineSmall: GoogleFonts.cormorantGaramond(
          fontSize: 20, fontWeight: FontWeight.w500, color: GroveColors.text,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 18, fontWeight: FontWeight.w600, color: GroveColors.text,
        ),
        titleMedium: GoogleFonts.outfit(
          fontSize: 16, fontWeight: FontWeight.w500, color: GroveColors.text,
        ),
        titleSmall: GoogleFonts.outfit(
          fontSize: 14, fontWeight: FontWeight.w500, color: GroveColors.text,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 16, fontWeight: FontWeight.w400, color: GroveColors.text,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 14, fontWeight: FontWeight.w400, color: GroveColors.text,
        ),
        bodySmall: GoogleFonts.outfit(
          fontSize: 12, fontWeight: FontWeight.w400, color: GroveColors.textSoft,
        ),
        labelLarge: GoogleFonts.outfit(
          fontSize: 14, fontWeight: FontWeight.w500, color: GroveColors.text,
        ),
        labelMedium: GoogleFonts.outfit(
          fontSize: 12, fontWeight: FontWeight.w500, color: GroveColors.textMid,
        ),
        labelSmall: GoogleFonts.outfit(
          fontSize: 11, fontWeight: FontWeight.w400, color: GroveColors.textSoft,
        ),
      ),

      // ── Cards ─────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: GroveColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: GroveColors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Input ─────────────────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: GroveColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: GroveColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: GroveColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: GroveColors.darkGreen, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        hintStyle: GoogleFonts.outfit(color: GroveColors.textSoft),
      ),

      // ── Chips ─────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: GroveColors.surface,
        selectedColor: GroveColors.darkGreen,
        side: const BorderSide(color: GroveColors.border),
        labelStyle: GoogleFonts.outfit(fontSize: 13, color: GroveColors.textMid),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      // ── AppBar: verde profundo con texto beige ────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: GroveColors.darkGreen,
        foregroundColor: GroveColors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: GroveColors.darkGreen,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: GoogleFonts.cormorantGaramond(
          fontSize: 22, fontWeight: FontWeight.w600, color: GroveColors.bg,
        ),
        // Botón de regreso en beige sobre verde
        iconTheme: const IconThemeData(color: GroveColors.bg),
        actionsIconTheme: const IconThemeData(color: GroveColors.bg),
      ),

      // ── Bottom Sheet ──────────────────────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: GroveColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        elevation: 0,
      ),

      // ── Divider ───────────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: GroveColors.divider,
        space: 1,
        thickness: 1,
      ),

      // ── Elevated Button ───────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: GroveColors.darkGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
          textStyle: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
