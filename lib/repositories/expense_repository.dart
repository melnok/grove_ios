import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/expense.dart';

/// Abstracts all Hive read/write operations for expenses.
///
/// Uses `box.put(expense.id, map)` (string key) instead of `box.add(map)`
/// (sequential integer key) so that individual deletes are O(1).
class ExpenseRepository {
  static const String _boxName = 'expenses';

  Box get _box => Hive.box(_boxName);

  /// Reactive listenable — rebuild widgets when data changes.
  ValueListenable<Box<dynamic>> get listenable => _box.listenable();

  // ── Read ──────────────────────────────────────────────────────────────────

  /// Returns all stored expenses, skipping corrupt entries.
  List<Expense> getAll() {
    return _box.values
        .whereType<Map<dynamic, dynamic>>()
        .map((map) {
          try {
            return Expense.fromMap(map);
          } catch (_) {
            return null; // Skip corrupt entries
          }
        })
        .whereType<Expense>()
        .toList();
  }

  /// Returns expenses for [date], sorted newest-first.
  List<Expense> getForDate(DateTime date) {
    return getAll()
        .where(
          (e) =>
              e.time.year == date.year &&
              e.time.month == date.month &&
              e.time.day == date.day,
        )
        .toList()
      ..sort((a, b) => b.time.compareTo(a.time));
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Persists a new expense. Uses ID as the box key for O(1) future deletes.
  Future<void> add(Expense expense) =>
      _box.put(expense.id, expense.toMap());

  /// Deletes an expense by its ID.
  ///
  /// Handles both new format (ID key) and old format (integer key) so
  /// data written before the migration still deletes correctly.
  Future<void> delete(Expense expense) async {
    if (_box.containsKey(expense.id)) {
      await _box.delete(expense.id);
      return;
    }
    // Fallback: scan by 'id' field (pre-migration integer-keyed entries)
    final key = _box.keys.cast<dynamic>().firstWhere(
      (k) {
        try {
          return (_box.get(k) as Map?)?['id'] == expense.id;
        } catch (_) {
          return false;
        }
      },
      orElse: () => null,
    );
    if (key != null) await _box.delete(key);
  }

  /// Removes every stored expense.
  Future<void> clearAll() => _box.clear();

  // ── Migration ─────────────────────────────────────────────────────────────

  /// One-time migration: converts integer-keyed entries (written by `add()`)
  /// to string-keyed entries (written by `put(id, ...)`).
  ///
  /// Safe to call on every startup — does nothing if already migrated.
  Future<void> migrate() async {
    final intKeys = _box.keys.whereType<int>().toList();
    if (intKeys.isEmpty) return;

    final toMigrate = <Expense>[];
    for (final key in intKeys) {
      try {
        final map = _box.get(key);
        if (map is Map) toMigrate.add(Expense.fromMap(map));
      } catch (_) {
        // Skip corrupt entry
      }
    }

    await _box.deleteAll(intKeys);
    for (final e in toMigrate) {
      await _box.put(e.id, e.toMap());
    }
  }
}
