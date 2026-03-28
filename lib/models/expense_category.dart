import 'package:flutter/material.dart';

enum ExpenseCategory {
  food,
  transport,
  home,
  entertainment,
  health,
  clothing,
  education,
  travel,
  work,
  other;

  // ── Display ───────────────────────────────────────────────────────────────

  String get emoji => switch (this) {
        food => '🍔',
        transport => '🚗',
        home => '🏠',
        entertainment => '🎬',
        health => '💊',
        clothing => '👕',
        education => '📚',
        travel => '✈️',
        work => '💼',
        other => '🎁',
      };

  String get label => switch (this) {
        food => 'Comida',
        transport => 'Transporte',
        home => 'Casa',
        entertainment => 'Entrete.',
        health => 'Salud',
        clothing => 'Ropa',
        education => 'Educación',
        travel => 'Viajes',
        work => 'Trabajo',
        other => 'Otros',
      };

  /// Subtle tinted background for the icon container.
  Color get tintColor => switch (this) {
        food => const Color(0xFFfce8d8),
        transport => const Color(0xFFdceaf4),
        home => const Color(0xFFe8f5ee),
        entertainment => const Color(0xFFf4e8ec),
        health => const Color(0xFFe4f4eb),
        clothing => const Color(0xFFece8f4),
        education => const Color(0xFFf8f0dc),
        travel => const Color(0xFFdcf0f8),
        work => const Color(0xFFe8eaf4),
        other => const Color(0xFFe8f0e4),
      };

  // ── Serialization ─────────────────────────────────────────────────────────

  static ExpenseCategory fromName(String? name) {
    if (name == null) return other;
    // Legacy mappings for old enum values
    if (name == 'shopping') return clothing;
    if (name == 'subscriptions') return other;
    try {
      return ExpenseCategory.values.firstWhere((c) => c.name == name);
    } catch (_) {
      return other;
    }
  }
}
