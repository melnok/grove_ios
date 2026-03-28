import 'package:flutter/material.dart';

abstract final class GroveColors {
  // ── Fondo ─────────────────────────────────────────────────────────────────
  /// Beige — únicamente para el fondo base del Scaffold
  static const Color bg = Color(0xFFf0ebe0);

  // ── Superficies (verde protagonista) ─────────────────────────────────────
  /// Verde muy pálido — reemplaza beige en cards y campos
  static const Color cream = Color(0xFFe8f5ee);
  static const Color surface = cream;

  /// Wash verde — hover / seleccionado
  static const Color surfaceWash = Color(0xFFd4f0df);

  /// Card activa / progress background
  static const Color cardBg = Color(0xFFd4f0df);

  // ── Verdes ────────────────────────────────────────────────────────────────
  /// Verde profundo — headers, nav bar, botones primarios
  static const Color darkGreen = Color(0xFF1a5c3a);

  /// Verde medio — botones secundarios, iconos
  static const Color midGreen = Color(0xFF2d7a4f);

  /// Verde vibrante — accents, botones activos
  static const Color brightGreen = Color(0xFF3da666);

  /// Verde claro — highlights, chips, tags
  static const Color lightGreen = Color(0xFF6fcf8e);

  /// Verde pálido — fondos de cards activas
  static const Color paleGreen = Color(0xFFb8e6c8);

  // ── Acento ────────────────────────────────────────────────────────────────
  static const Color gold = Color(0xFFc9a84c);
  static const Color goldLight = Color(0xFFe8d4a0);

  /// Terracota — montos de gasto (regla: sin rojo)
  static const Color terracotta = Color(0xFFc4724a);

  // ── Texto (verde profundo, no negro) ─────────────────────────────────────
  /// Texto principal — verde profundo
  static const Color text = Color(0xFF1a5c3a);

  /// Texto secundario
  static const Color textMid = Color(0xFF4a7c59);

  /// Texto suave / placeholder
  static const Color textSoft = Color(0xFF7aab8a);

  // ── Bordes / Divisores ────────────────────────────────────────────────────
  static const Color border = Color(0xFFb8e6c8);
  static const Color divider = Color(0xFFcce8d8);

  // ── Error / Validación ────────────────────────────────────────────────────
  static const Color errorOrange = Color(0xFFf4a882);
  static const Color errorText = Color(0xFFc47a55);
  static const Color errorBg = Color(0xFFfce8e0);

  // ── Tints de categoría ────────────────────────────────────────────────────
  static const Color tintFood = Color(0xFFfce8d8);
  static const Color tintTransport = Color(0xFFdceaf4);
  static const Color tintShopping = Color(0xFFece8f4);
  static const Color tintEntertainment = Color(0xFFf4e8ec);
  static const Color tintHealth = Color(0xFFe4f4eb);
  static const Color tintSubscriptions = Color(0xFFf8f0dc);
  static const Color tintHome = Color(0xFFe8f5ee);
  static const Color tintOther = Color(0xFFe8f0e4);
}
