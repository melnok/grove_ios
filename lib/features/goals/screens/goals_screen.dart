import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/goal.dart';
import '../../../services/hive_service.dart';

class GoalsScreen extends StatelessWidget {
  final HiveService hive;

  const GoalsScreen({super.key, required this.hive});

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _GoalSheet(hive: hive),
    );
  }

  void _showEditSheet(BuildContext context, Goal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _GoalSheet(hive: hive, existing: goal),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Goal goal) async {
    HapticFeedback.lightImpact();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GroveColors.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '¿Eliminar esta meta?',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: GroveColors.text,
          ),
        ),
        content: Text(
          goal.name,
          style: GoogleFonts.outfit(fontSize: 14, color: GroveColors.textSoft),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancelar',
              style: GoogleFonts.outfit(fontSize: 15, color: GroveColors.textMid),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Eliminar',
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: GroveColors.terracotta,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      HapticFeedback.mediumImpact();
      try {
        await hive.deleteGoal(goal);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GroveColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.goalsTitle,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        color: GroveColors.text,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _showAddSheet(context);
                    },
                    icon: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: GroveColors.darkGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: hive.goalsListenable,
                builder: (context, _, box) {
                  final goals = hive.getAllGoals();
                  if (goals.isEmpty) {
                    return _EmptyGoals(onAdd: () => _showAddSheet(context));
                  }
                  return Column(
                    children: [
                      _TotalSavingsCard(goals: goals),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
                          physics: const ClampingScrollPhysics(),
                          itemCount: goals.length,
                          itemBuilder: (context, i) {
                            return _GoalCard(
                              goal: goals[i],
                              onEdit: () => _showEditSheet(context, goals[i]),
                              onDelete: () => _confirmDelete(context, goals[i]),
                              onAddFunds: (amount) async {
                                final newAmount = (goals[i].currentAmount + amount)
                                    .clamp(0.0, goals[i].targetAmount);
                                final updated = goals[i].copyWith(
                                  currentAmount: newAmount,
                                  isCompleted: newAmount >= goals[i].targetAmount,
                                );
                                await hive.updateGoal(updated);
                              },
                            )
                                .animate(delay: (i * 80).ms)
                                .fadeIn(duration: 350.ms)
                                .slideY(begin: 0.12, curve: Curves.easeOut);
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Goal Card ─────────────────────────────────────────────────────────────────

class _GoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Future<void> Function(double) onAddFunds;

  const _GoalCard({
    required this.goal,
    required this.onEdit,
    required this.onDelete,
    required this.onAddFunds,
  });

  @override
  Widget build(BuildContext context) {
    final pct = goal.progress;
    final isComplete = pct >= 1.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isComplete ? GroveColors.brightGreen : GroveColors.border,
          width: isComplete ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ────────────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFe8f5ee),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/icons/piggy-bank.svg',
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF3da666),
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: GroveColors.text,
                      ),
                    ),
                    if (goal.targetDate != null)
                      Text(
                        DateFormat('d MMM yyyy', 'es').format(goal.targetDate!),
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: goal.isOverdue
                              ? GroveColors.errorText
                              : GroveColors.textSoft,
                        ),
                      ),
                  ],
                ),
              ),
              // Complete badge
              if (isComplete)
                Container(
                  margin: const EdgeInsets.only(right: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: GroveColors.paleGreen,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '✓ Lista',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: GroveColors.darkGreen,
                    ),
                  ),
                ),
              // Edit button
              _SmallIconBtn(
                icon: Icons.edit_outlined,
                color: GroveColors.textMid,
                onTap: onEdit,
              ),
              // Delete button
              _SmallIconBtn(
                icon: Icons.delete_outline_rounded,
                color: GroveColors.terracotta,
                onTap: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Progress row ──────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$${NumberFormat('#,##0.00').format(goal.currentAmount)} / \$${NumberFormat('#,##0.00').format(goal.targetAmount)}',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: GroveColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: pct),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOut,
                        builder: (_, v, child) => LinearProgressIndicator(
                          value: v,
                          minHeight: 8,
                          backgroundColor: GroveColors.border,
                          valueColor: AlwaysStoppedAnimation(
                            isComplete ? GroveColors.brightGreen : GroveColors.midGreen,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${(pct * 100).round()}% · \$${NumberFormat('#,##0.00').format(goal.remaining)} ${AppStrings.goalsRemaining}',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: GroveColors.textSoft,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isComplete) ...[
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _showAddFundsSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: GroveColors.darkGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '+ Abonar',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showAddFundsSheet(BuildContext context) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: GroveColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: GroveColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Abonar a "${goal.name}"',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 22, fontWeight: FontWeight.w600, color: GroveColors.text,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: GroveColors.cream,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: GroveColors.border),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Text(
                    '\$',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: GroveColors.textMid,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 32, fontWeight: FontWeight.w600, color: GroveColors.text,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: '0.00',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: GroveColors.darkGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  final v = double.tryParse(
                    ctrl.text.trim().replaceAll(',', '.'),
                  ) ?? 0.0;
                  if (v > 0) {
                    await onAddFunds(v);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
                child: Text(
                  AppStrings.confirm,
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small icon button ─────────────────────────────────────────────────────────

class _SmallIconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SmallIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 19, color: color),
      ),
    );
  }
}

// ── Goal Sheet (agregar + editar) ─────────────────────────────────────────────

class _GoalSheet extends StatefulWidget {
  final HiveService hive;
  /// null = agregar. non-null = editar con datos pre-llenados.
  final Goal? existing;

  const _GoalSheet({required this.hive, this.existing});

  @override
  State<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<_GoalSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _targetCtrl;
  late final TextEditingController _savedCtrl;
  DateTime? _targetDate;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final g = widget.existing;
    _nameCtrl = TextEditingController(text: g?.name ?? '');
    _targetCtrl = TextEditingController(
      text: g != null ? g.targetAmount.toStringAsFixed(2) : '',
    );
    _savedCtrl = TextEditingController(
      text: g != null ? g.currentAmount.toStringAsFixed(2) : '',
    );
    _targetDate = g?.targetDate;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    _savedCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final target = double.tryParse(
      _targetCtrl.text.trim().replaceAll(',', '.'),
    ) ?? 0.0;
    if (name.isEmpty || target <= 0) return;

    final savedRaw = double.tryParse(
      _savedCtrl.text.trim().replaceAll(',', '.'),
    ) ?? 0.0;
    final saved = savedRaw.clamp(0.0, target);

    setState(() => _saving = true);

    try {
      if (_isEdit) {
        final updated = widget.existing!.copyWith(
          name: name,
          targetAmount: target.clamp(0.01, 9999999.0),
          currentAmount: saved,
          targetDate: _targetDate,
          isCompleted: saved >= target,
        );
        await widget.hive.updateGoal(updated);
      } else {
        final goal = Goal(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          targetAmount: target.clamp(0.01, 9999999.0),
          currentAmount: saved,
          targetDate: _targetDate,
          isCompleted: saved >= target,
        );
        await widget.hive.addGoal(goal);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: GroveColors.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24, 0, 24, MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: GroveColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text(
              _isEdit ? 'Editar meta' : AppStrings.goalsAdd,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 26, fontWeight: FontWeight.w600, color: GroveColors.text,
              ),
            ),
            const SizedBox(height: 20),

            // ── Nombre ──────────────────────────────────────────────────────
            _SheetLabel('Nombre'),
            const SizedBox(height: 6),
            _SheetField(
              controller: _nameCtrl,
              hint: AppStrings.goalsNameHint,
              capitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 14),

            // ── Meta ────────────────────────────────────────────────────────
            _SheetLabel('Meta (objetivo)'),
            const SizedBox(height: 6),
            _AmountField(
              controller: _targetCtrl,
              hint: '0.00',
            ),
            const SizedBox(height: 14),

            // ── Ahorrado ────────────────────────────────────────────────────
            _SheetLabel('Ya ahorrado'),
            const SizedBox(height: 6),
            _AmountField(
              controller: _savedCtrl,
              hint: '0.00',
            ),
            const SizedBox(height: 14),

            // ── Fecha objetivo ──────────────────────────────────────────────
            _SheetLabel('Fecha objetivo (opcional)'),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () async {
                final initial = _targetDate ??
                    DateTime.now().add(const Duration(days: 30));
                final picked = await showDatePicker(
                  context: context,
                  initialDate: initial,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: GroveColors.darkGreen,
                        surface: GroveColors.cream,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _targetDate = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: GroveColors.cream,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: GroveColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: GroveColors.textMid,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _targetDate != null
                          ? DateFormat('d MMM yyyy', 'es').format(_targetDate!)
                          : AppStrings.goalsDateHint,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        color: _targetDate != null
                            ? GroveColors.text
                            : GroveColors.textSoft,
                      ),
                    ),
                    if (_targetDate != null) ...[
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _targetDate = null),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: GroveColors.textSoft,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Guardar ─────────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: GroveColors.darkGreen,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      GroveColors.darkGreen.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(
                        _isEdit ? 'Guardar cambios' : AppStrings.goalsSave,
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sheet helpers ─────────────────────────────────────────────────────────────

class _SheetLabel extends StatelessWidget {
  final String text;
  const _SheetLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.outfit(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: GroveColors.textMid,
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextCapitalization capitalization;

  const _SheetField({
    required this.controller,
    required this.hint,
    this.capitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GroveColors.border),
      ),
      child: TextField(
        controller: controller,
        textCapitalization: capitalization,
        style: GoogleFonts.outfit(fontSize: 15, color: GroveColors.text),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.outfit(fontSize: 15, color: GroveColors.textSoft),
          contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _AmountField({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GroveColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Text(
            '\$',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: GroveColors.textMid,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
              style: GoogleFonts.cormorantGaramond(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: GroveColors.text,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: GroveColors.textSoft,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyGoals extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyGoals({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFe8f5ee),
              borderRadius: BorderRadius.circular(16),
            ),
            child: SvgPicture.asset(
              'assets/icons/piggy-bank.svg',
              width: 36,
              height: 36,
              colorFilter: const ColorFilter.mode(
                Color(0xFF3da666),
                BlendMode.srcIn,
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 0, end: -8, duration: 2400.ms, curve: Curves.easeInOut),
          const SizedBox(height: 20),
          Text(
            AppStrings.goalsEmpty,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 22, fontWeight: FontWeight.w500, color: GroveColors.textMid,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.goalsEmptySubtitle,
            style: GoogleFonts.outfit(fontSize: 14, color: GroveColors.textSoft),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                color: GroveColors.darkGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                AppStrings.goalsAdd,
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }
}

// ── Total Savings Card ────────────────────────────────────────────────────────

class _TotalSavingsCard extends StatelessWidget {
  final List<Goal> goals;

  const _TotalSavingsCard({required this.goals});

  @override
  Widget build(BuildContext context) {
    final total = goals.fold(0.0, (sum, g) => sum + g.currentAmount);
    final count = goals.length;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      decoration: BoxDecoration(
        color: GroveColors.darkGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total ahorrado',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${NumberFormat('#,##0.00').format(total)}',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'en $count ${count == 1 ? 'meta activa' : 'metas activas'}',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: SvgPicture.asset(
              'assets/icons/piggy-bank.svg',
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
