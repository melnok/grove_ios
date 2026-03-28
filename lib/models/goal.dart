class Goal {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final DateTime? targetDate;
  final String emoji;
  final bool isCompleted;

  const Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0.0,
    this.targetDate,
    this.emoji = '🌿',
    this.isCompleted = false,
  });

  double get progress =>
      targetAmount <= 0 ? 0.0 : (currentAmount / targetAmount).clamp(0.0, 1.0);

  double get remaining => (targetAmount - currentAmount).clamp(0.0, targetAmount);

  bool get isOverdue =>
      targetDate != null &&
      !isCompleted &&
      targetDate!.isBefore(DateTime.now());

  // ── Serialization ────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        if (targetDate != null) 'targetDate': targetDate!.millisecondsSinceEpoch,
        'emoji': emoji,
        'isCompleted': isCompleted,
      };

  factory Goal.fromMap(Map<dynamic, dynamic> map) {
    return Goal(
      id: (map['id'] as String?) ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: (map['name'] as String?) ?? 'Meta',
      targetAmount: ((map['targetAmount'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 9999999.0),
      currentAmount: ((map['currentAmount'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 9999999.0),
      targetDate: map['targetDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['targetDate'] as int)
          : null,
      emoji: (map['emoji'] as String?) ?? '🌿',
      isCompleted: (map['isCompleted'] as bool?) ?? false,
    );
  }

  Goal copyWith({
    String? name,
    double? targetAmount,
    double? currentAmount,
    DateTime? targetDate,
    String? emoji,
    bool? isCompleted,
  }) {
    return Goal(
      id: id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      emoji: emoji ?? this.emoji,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
