import 'expense_category.dart';

/// An immutable expense record.
class Expense {
  // ── Security bounds ───────────────────────────────────────────────────────

  /// Maximum characters allowed in raw input (UI enforcement).
  static const int maxRawInputLength = 100;

  /// Maximum characters stored in description.
  static const int maxDescriptionLength = 80;

  /// Upper bound on any single expense amount.
  static const double maxAmount = 9_999_999.0;

  /// Minimum meaningful amount.
  static const double minAmount = 0.01;

  // ── Fields ────────────────────────────────────────────────────────────────

  final String id;
  final String description;
  final double amount;
  final DateTime time;
  final ExpenseCategory category;

  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.time,
    required this.category,
  });

  // ── Parsing ───────────────────────────────────────────────────────────────

  /// Parses free-form text like "café 45" or "200 taxi" into an [Expense].
  /// Returns `null` if the input is invalid or contains no valid amount.
  static Expense? parse(String raw) {
    final trimmed = raw.trim();

    // Length guard
    if (trimmed.isEmpty || trimmed.length > maxRawInputLength) return null;

    // Extract first valid monetary number (supports $, €, £, ¥, ₱)
    final numMatch =
        RegExp(r'[\$€£¥₱]?\s*(\d{1,7}(?:[.,]\d{1,2})?)')
            .firstMatch(trimmed);
    if (numMatch == null) return null;

    final amountStr = numMatch.group(1)!.replaceAll(',', '.');
    final amount = double.tryParse(amountStr);

    // Amount bounds
    if (amount == null || amount < minAmount || amount > maxAmount) return null;

    // Sanitize description: strip number, collapse whitespace, cap length
    var desc = trimmed
        .replaceFirst(numMatch.group(0)!, '')
        .trim()
        .replaceAll(RegExp(r'\s{2,}'), ' ');

    if (desc.isEmpty) desc = 'Gasto';
    if (desc.length > maxDescriptionLength) {
      desc = desc.substring(0, maxDescriptionLength).trim();
    }

    return Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      description: desc,
      amount: amount,
      time: DateTime.now(),
      category: ExpenseCategory.other,
    );
  }

  // ── Serialization ─────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
        'id': id,
        'description': description,
        'amount': amount,
        'time': time.toIso8601String(),
        'category': category.name,
      };

  /// Defensive factory — handles corrupt or missing fields gracefully.
  factory Expense.fromMap(Map<dynamic, dynamic> map) {
    final id = map['id'] as String? ??
        DateTime.now().microsecondsSinceEpoch.toString();

    final description =
        (map['description'] as String?)?.trim().isNotEmpty == true
            ? map['description'] as String
            : 'Gasto';

    final amount =
        ((map['amount'] as num?)?.toDouble() ?? 0.0).clamp(0.0, maxAmount);

    final time =
        DateTime.tryParse(map['time'] as String? ?? '') ?? DateTime.now();

    final category = ExpenseCategory.fromName(map['category'] as String?);

    return Expense(
      id: id,
      description: description,
      amount: amount,
      time: time,
      category: category,
    );
  }

  // ── Formatting ────────────────────────────────────────────────────────────

  String get formattedAmount {
    if (amount == amount.truncateToDouble()) {
      return '\$${amount.toInt()}';
    }
    return '\$${amount.toStringAsFixed(2)}';
  }

  String get formattedTime {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
