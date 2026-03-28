import 'expense_category.dart';

enum TransactionType { expense, income, saving }

class Transaction {
  static const int maxRawInputLength = 100;
  static const int maxDescriptionLength = 80;
  static const double maxAmount = 9999999.0;
  static const double minAmount = 0.01;

  final String id;
  final String description;
  final double amount;
  final DateTime time;
  final ExpenseCategory category;
  final TransactionType type;
  final String? note;

  const Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.time,
    required this.category,
    this.type = TransactionType.expense,
    this.note,
  });

  // ── Parsing ─────────────────────────────────────────────────────────────

  /// Parses a free-form string like "café 45" into a Transaction.
  static Transaction? parse(String raw) {
    if (raw.isEmpty || raw.length > maxRawInputLength) return null;

    final trimmed = raw.trim();
    final match = RegExp(r'(\d+(?:[.,]\d{1,2})?)').firstMatch(trimmed);
    if (match == null) return null;

    final amountStr = match.group(1)!.replaceAll(',', '.');
    final amount = double.tryParse(amountStr);
    if (amount == null || amount < minAmount || amount > maxAmount) return null;

    final descRaw = trimmed.replaceFirst(match.group(0)!, '').trim();
    final description = _sanitize(descRaw.isEmpty ? 'Gasto' : descRaw);
    if (description.isEmpty) return null;

    final id = DateTime.now().microsecondsSinceEpoch.toString();

    return Transaction(
      id: id,
      description: description,
      amount: amount,
      time: DateTime.now(),
      category: ExpenseCategory.other,
    );
  }

  static String _sanitize(String raw) {
    return raw
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .substring(0, raw.length.clamp(0, maxDescriptionLength));
  }

  // ── Serialization ────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
        'id': id,
        'description': description,
        'amount': amount,
        'time': time.millisecondsSinceEpoch,
        'category': category.name,
        'type': type.name,
        if (note != null) 'note': note,
      };

  factory Transaction.fromMap(Map<dynamic, dynamic> map) {
    final rawAmount = (map['amount'] as num?)?.toDouble() ?? 0.0;
    final typeName = map['type'] as String?;
    return Transaction(
      id: (map['id'] as String?) ?? DateTime.now().microsecondsSinceEpoch.toString(),
      description: (map['description'] as String?) ?? 'Gasto',
      amount: rawAmount.clamp(minAmount, maxAmount),
      time: map['time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['time'] as int)
          : DateTime.now(),
      category: ExpenseCategory.fromName(map['category'] as String?),
      type: TransactionType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => TransactionType.expense,
      ),
      note: map['note'] as String?,
    );
  }

  Transaction copyWith({
    String? description,
    double? amount,
    DateTime? time,
    ExpenseCategory? category,
    TransactionType? type,
    String? note,
  }) {
    return Transaction(
      id: id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      time: time ?? this.time,
      category: category ?? this.category,
      type: type ?? this.type,
      note: note ?? this.note,
    );
  }
}
