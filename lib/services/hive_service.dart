import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction.dart';
import '../models/goal.dart';
import '../models/user_profile.dart';
import '../models/expense_category.dart';

class HiveService {
  static const String _transactionsBox = 'transactions';
  static const String _goalsBox = 'goals';
  static const String _profileBox = 'profile';
  static const String _profileKey = 'user_profile';
  static const String _onboardingKey = 'onboarding_complete';

  // ── Init ──────────────────────────────────────────────────────────────────

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(_transactionsBox),
      Hive.openBox(_goalsBox),
      Hive.openBox(_profileBox),
    ]);
  }

  // ── Boxes ─────────────────────────────────────────────────────────────────

  Box get _txBox => Hive.box(_transactionsBox);
  Box get _goalBox => Hive.box(_goalsBox);
  Box get _profileBoxRef => Hive.box(_profileBox);

  // ── Reactivity ────────────────────────────────────────────────────────────

  ValueListenable<Box<dynamic>> get transactionsListenable =>
      _txBox.listenable();

  ValueListenable<Box<dynamic>> get goalsListenable =>
      _goalBox.listenable();

  // ── Transactions — Lecturas ────────────────────────────────────────────────

  List<Transaction> getAllTransactions() {
    try {
      return _txBox.values
          .whereType<Map<dynamic, dynamic>>()
          .map((map) {
            try {
              return Transaction.fromMap(map);
            } catch (_) {
              return null;
            }
          })
          .whereType<Transaction>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  List<Transaction> getTransactionsForDate(DateTime date) {
    try {
      return getAllTransactions()
          .where((t) =>
              t.time.year == date.year &&
              t.time.month == date.month &&
              t.time.day == date.day)
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));
    } catch (_) {
      return [];
    }
  }

  List<Transaction> getTransactionsForMonth(DateTime month) {
    try {
      return getAllTransactions()
          .where((t) =>
              t.time.year == month.year && t.time.month == month.month)
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));
    } catch (_) {
      return [];
    }
  }

  // ── Transactions — Escrituras ──────────────────────────────────────────────

  /// Lanza [Exception] si Hive falla. El caller debe manejarla.
  Future<void> addTransaction(Transaction t) async {
    try {
      await _txBox.put(t.id, t.toMap());
    } catch (e) {
      throw Exception('No se pudo guardar el gasto: $e');
    }
  }

  Future<void> updateTransaction(Transaction t) async {
    try {
      await _txBox.put(t.id, t.toMap());
    } catch (e) {
      throw Exception('No se pudo actualizar el gasto: $e');
    }
  }

  Future<void> deleteTransaction(Transaction t) async {
    try {
      if (_txBox.containsKey(t.id)) {
        await _txBox.delete(t.id);
        return;
      }
      // Fallback: buscar por campo 'id' dentro del mapa (datos migrados)
      dynamic fallbackKey;
      for (final k in _txBox.keys) {
        try {
          if ((_txBox.get(k) as Map?)?.cast<String, dynamic>()['id'] == t.id) {
            fallbackKey = k;
            break;
          }
        } catch (_) {}
      }
      if (fallbackKey != null) await _txBox.delete(fallbackKey);
    } catch (e) {
      throw Exception('No se pudo eliminar el gasto: $e');
    }
  }

  Future<void> clearAllTransactions() async {
    try {
      await _txBox.clear();
    } catch (_) {}
  }

  // ── Goals ─────────────────────────────────────────────────────────────────

  List<Goal> getAllGoals() {
    try {
      return _goalBox.values
          .whereType<Map<dynamic, dynamic>>()
          .map((map) {
            try {
              return Goal.fromMap(map);
            } catch (_) {
              return null;
            }
          })
          .whereType<Goal>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addGoal(Goal goal) async {
    try {
      await _goalBox.put(goal.id, goal.toMap());
    } catch (e) {
      throw Exception('No se pudo guardar la meta: $e');
    }
  }

  Future<void> updateGoal(Goal goal) async {
    try {
      await _goalBox.put(goal.id, goal.toMap());
    } catch (e) {
      throw Exception('No se pudo actualizar la meta: $e');
    }
  }

  Future<void> deleteGoal(Goal goal) async {
    try {
      await _goalBox.delete(goal.id);
    } catch (e) {
      throw Exception('No se pudo eliminar la meta: $e');
    }
  }

  // ── User Profile ──────────────────────────────────────────────────────────

  UserProfile getProfile() {
    try {
      final map = _profileBoxRef.get(_profileKey);
      if (map is Map) return UserProfile.fromMap(map);
    } catch (_) {}
    return const UserProfile();
  }

  Future<void> saveProfile(UserProfile profile) async {
    try {
      await _profileBoxRef.put(_profileKey, profile.toMap());
    } catch (e) {
      throw Exception('No se pudo guardar el perfil: $e');
    }
  }

  bool get isOnboardingComplete =>
      (_profileBoxRef.get(_onboardingKey) as bool?) ?? false;

  Future<void> setOnboardingComplete() async {
    try {
      await _profileBoxRef.put(_onboardingKey, true);
    } catch (_) {}
  }

  // ── Analytics ─────────────────────────────────────────────────────────────

  Map<ExpenseCategory, double> categoryTotalsForMonth(DateTime month) {
    try {
      final totals = <ExpenseCategory, double>{};
      for (final t in getTransactionsForMonth(month)) {
        totals[t.category] = (totals[t.category] ?? 0.0) + t.amount;
      }
      return totals;
    } catch (_) {
      return {};
    }
  }

  List<double> monthlyTotals({int months = 6}) {
    try {
      final now = DateTime.now();
      return List.generate(months, (i) {
        final month = DateTime(now.year, now.month - (months - 1 - i));
        return getTransactionsForMonth(month)
            .fold(0.0, (sum, t) => sum + t.amount);
      });
    } catch (_) {
      return List.filled(months, 0.0);
    }
  }

  List<DateTime> getAvailableMonths() {
    try {
      final seen = <String>{};
      final months = <DateTime>[];
      for (final t in getAllTransactions()) {
        final key = '${t.time.year}-${t.time.month}';
        if (seen.add(key)) {
          months.add(DateTime(t.time.year, t.time.month));
        }
      }
      months.sort((a, b) => b.compareTo(a));
      return months;
    } catch (_) {
      return [];
    }
  }

  int bestDayOfWeek(DateTime month) {
    try {
      final txs = getTransactionsForMonth(month);
      if (txs.isEmpty) return -1;

      final totals = List.filled(7, 0.0);
      final counts = List.filled(7, 0);
      for (final t in txs) {
        final day = (t.time.weekday - 1).clamp(0, 6);
        totals[day] += t.amount;
        counts[day]++;
      }

      double minAvg = double.infinity;
      int bestDay = -1;
      for (int i = 0; i < 7; i++) {
        if (counts[i] == 0) continue;
        final avg = totals[i] / counts[i];
        if (avg < minAvg) {
          minAvg = avg;
          bestDay = i;
        }
      }
      return bestDay;
    } catch (_) {
      return -1;
    }
  }

  // ── Migración ─────────────────────────────────────────────────────────────

  Future<void> migrateFromExpenses() async {
    try {
      if (!Hive.isBoxOpen('expenses')) {
        await Hive.openBox('expenses');
      }
      final oldBox = Hive.box('expenses');
      if (oldBox.isEmpty) return;

      for (final value in oldBox.values) {
        if (value is Map) {
          try {
            final t = Transaction.fromMap(value);
            await addTransaction(t);
          } catch (_) {}
        }
      }
      await oldBox.clear();
    } catch (_) {
      // Migración no crítica — si falla, la app sigue funcionando
    }
  }
}
