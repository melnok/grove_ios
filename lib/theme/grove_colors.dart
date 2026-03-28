import 'package:flutter/material.dart';

/// Single source of truth for the Grove color palette.
abstract final class GroveColors {
  static const Color bg = Color(0xFFf0ebe0);
  static const Color bgWarm = Color(0xFFe8e0d0);
  static const Color cream = Color(0xFFfaf7f2);

  static const Color darkGreen = Color(0xFF1a5c3a);
  static const Color midGreen = Color(0xFF2d7a4f);
  static const Color brightGreen = Color(0xFF3da666);
  static const Color lightGreen = Color(0xFF6fcf8e);
  static const Color paleGreen = Color(0xFFb8e6c8);

  static const Color gold = Color(0xFFc9a84c);
  static const Color goldLight = Color(0xFFe8c96a);

  static const Color text = Color(0xFF1c1a16);
  static const Color textMid = Color(0xFF5a5040);
  static const Color textSoft = Color(0xFF9a8e7a);
  static const Color border = Color(0xFFd9cebb);

  static const Color errorOrange = Color(0xFFf4a882);
  static const Color errorText = Color(0xFFc47a55);
  static const Color errorBg = Color(0xFFfce8e0);
}
