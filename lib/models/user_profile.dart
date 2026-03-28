import 'expense_category.dart';

class UserProfile {
  final String name;
  final String currency;
  final double monthlyIncome;
  final List<ExpenseCategory> favoriteCategories;
  final double savingsGoalPercent;

  const UserProfile({
    this.name = '',
    this.currency = 'MXN',
    this.monthlyIncome = 0.0,
    this.favoriteCategories = const [],
    this.savingsGoalPercent = 20.0,
  });

  double get monthlyBudget => monthlyIncome * (1 - savingsGoalPercent / 100);
  double get monthlySavings => monthlyIncome * (savingsGoalPercent / 100);

  // ── Serialization ────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
        'name': name,
        'currency': currency,
        'monthlyIncome': monthlyIncome,
        'favoriteCategories': favoriteCategories.map((c) => c.name).toList(),
        'savingsGoalPercent': savingsGoalPercent,
      };

  factory UserProfile.fromMap(Map<dynamic, dynamic> map) {
    final rawCategories = map['favoriteCategories'];
    final categories = rawCategories is List
        ? rawCategories
            .whereType<String>()
            .map(ExpenseCategory.fromName)
            .toList()
        : <ExpenseCategory>[];

    return UserProfile(
      name: (map['name'] as String?) ?? '',
      currency: (map['currency'] as String?) ?? 'MXN',
      monthlyIncome: ((map['monthlyIncome'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 9999999.0),
      favoriteCategories: categories,
      savingsGoalPercent:
          ((map['savingsGoalPercent'] as num?)?.toDouble() ?? 20.0).clamp(0.0, 100.0),
    );
  }

  UserProfile copyWith({
    String? name,
    String? currency,
    double? monthlyIncome,
    List<ExpenseCategory>? favoriteCategories,
    double? savingsGoalPercent,
  }) {
    return UserProfile(
      name: name ?? this.name,
      currency: currency ?? this.currency,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
      savingsGoalPercent: savingsGoalPercent ?? this.savingsGoalPercent,
    );
  }
}
