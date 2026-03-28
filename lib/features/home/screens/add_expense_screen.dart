import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../models/transaction.dart';
import '../../../models/expense_category.dart';
import '../../../services/hive_service.dart';
import '../../../services/sound_service.dart';
import '../../../widgets/category_icon.dart';

// Maps add-screen type to the model's TransactionType
TransactionType _toModelType(_TxType t) => switch (t) {
  _TxType.expense => TransactionType.expense,
  _TxType.income  => TransactionType.income,
  _TxType.saving  => TransactionType.saving,
};

/// Pantalla completa para agregar un nuevo gasto (Item 1).
class AddExpenseScreen extends StatefulWidget {
  final HiveService hive;

  const AddExpenseScreen({super.key, required this.hive});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

enum _TxType { expense, income, saving }

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _amountFocus = FocusNode();

  _TxType _type = _TxType.expense;
  ExpenseCategory? _category;
  late DateTime _date;
  bool _saving = false;
  String? _amountError;
  String? _descError;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _amountFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  String get _descHint => switch (_type) {
    _TxType.expense => '¿En qué lo gastaste?',
    _TxType.income  => '¿De dónde viene?',
    _TxType.saving  => '¿Para qué estás ahorrando?',
  };

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _save() async {
    final rawAmount = _amountCtrl.text.trim().replaceAll(',', '.');
    final amount = double.tryParse(rawAmount);
    if (amount == null || amount < 0.01 || amount > 9999999) {
      setState(() => _amountError = 'Ingresa un monto válido');
      HapticFeedback.lightImpact();
      return;
    }

    final desc = _descCtrl.text.trim();
    if (desc.isEmpty) {
      setState(() => _descError = 'Agrega una descripción');
      HapticFeedback.lightImpact();
      return;
    }

    setState(() {
      _saving = true;
      _amountError = null;
      _descError = null;
    });

    final tx = Transaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      description: desc,
      amount: amount,
      time: _date,
      category: _category ?? ExpenseCategory.other,
      type: _toModelType(_type),
    );

    try {
      await widget.hive.addTransaction(tx);
      SoundService().playCoin();
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      _showLeafExplosion(onDone: () {
        if (mounted) Navigator.of(context).pop();
      });
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo guardar. Intenta de nuevo.',
              style: GoogleFonts.outfit(fontSize: 14),
            ),
            backgroundColor: GroveColors.text,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _showLeafExplosion({required VoidCallback onDone}) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _LeafExplosion(
        onDone: () {
          try {
            entry.remove();
          } catch (_) {}
          onDone();
        },
      ),
    );
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final dayBefore = DateTime(now.year, now.month, now.day - 2);

    return Scaffold(
      backgroundColor: GroveColors.darkGreen,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Scrollable content ────────────────────────────────────────
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Close button
                  Align(
                    alignment: Alignment.topLeft,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  // ── Amount ────────────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '\$',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(width: 2),
                      IntrinsicWidth(
                        child: TextField(
                          controller: _amountCtrl,
                          focusNode: _amountFocus,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                          ],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 72,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText: '0',
                            hintStyle: GoogleFonts.cormorantGaramond(
                              fontSize: 72,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: true,
                            fillColor: Colors.transparent,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) {
                            if (_amountError != null) {
                              setState(() => _amountError = null);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_amountError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _amountError!,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // ── Description ───────────────────────────────────────────
                  TextField(
                    controller: _descCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                    decoration: InputDecoration(
                      hintText: _descHint,
                      hintStyle: GoogleFonts.outfit(
                        fontSize: 18,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: true,
                      fillColor: Colors.transparent,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onChanged: (_) {
                      if (_descError != null) setState(() => _descError = null);
                    },
                  ),
                  if (_descError != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _descError!,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),

                  // ── Type selector ─────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _TypePill(
                          label: 'Gasto',
                          selected: _type == _TxType.expense,
                          onTap: () => setState(() => _type = _TxType.expense),
                        ),
                        _TypePill(
                          label: 'Ingreso',
                          selected: _type == _TxType.income,
                          onTap: () => setState(() => _type = _TxType.income),
                        ),
                        _TypePill(
                          label: 'Ahorro',
                          selected: _type == _TxType.saving,
                          onTap: () => setState(() => _type = _TxType.saving),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Category chips ────────────────────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Categoría',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 46,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ExpenseCategory.values.map((cat) {
                        final isSel = _category == cat;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _category = isSel ? null : cat);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? GroveColors.lightGreen
                                  : Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  CategoryIcon.iconPath(cat),
                                  width: 16,
                                  height: 16,
                                  colorFilter: ColorFilter.mode(
                                    isSel
                                        ? GroveColors.darkGreen
                                        : Colors.white,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat.label,
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: isSel
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSel
                                        ? GroveColors.darkGreen
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Date pills ────────────────────────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Fecha',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _DatePill(
                        label: 'Hoy',
                        selected: _sameDay(_date, today),
                        onTap: () => setState(() => _date = today),
                      ),
                      const SizedBox(width: 8),
                      _DatePill(
                        label: 'Ayer',
                        selected: _sameDay(_date, yesterday),
                        onTap: () => setState(() => _date = yesterday),
                      ),
                      const SizedBox(width: 8),
                      _DatePill(
                        label: 'Antier',
                        selected: _sameDay(_date, dayBefore),
                        onTap: () => setState(() => _date = dayBefore),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── FAB ───────────────────────────────────────────────────────
            Positioned(
              bottom: 32,
              right: 24,
              child: GestureDetector(
                onTap: _saving ? null : _save,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: GroveColors.lightGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: GroveColors.lightGreen.withValues(alpha: 0.45),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: _saving
                      ? const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation(GroveColors.darkGreen),
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.check_rounded,
                          color: GroveColors.darkGreen,
                          size: 34,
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

// ── Type Pill ──────────────────────────────────────────────────────────────────

class _TypePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? GroveColors.lightGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? GroveColors.darkGreen : Colors.white,
          ),
        ),
      ),
    );
  }
}

// ── Date Pill ──────────────────────────────────────────────────────────────────

class _DatePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DatePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? GroveColors.lightGreen
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? GroveColors.darkGreen : Colors.white,
          ),
        ),
      ),
    );
  }
}

// ── Leaf Explosion (Item 3) ────────────────────────────────────────────────────

class _LeafData {
  final double angle;
  final double speed;
  final double distance;
  final double size;

  const _LeafData({
    required this.angle,
    required this.speed,
    required this.distance,
    required this.size,
  });
}

class _LeafExplosion extends StatefulWidget {
  final VoidCallback onDone;

  const _LeafExplosion({required this.onDone});

  @override
  State<_LeafExplosion> createState() => _LeafExplosionState();
}

class _LeafExplosionState extends State<_LeafExplosion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final List<_LeafData> _leaves = [];

  @override
  void initState() {
    super.initState();
    // Seeded Random per leaf → stable values across frames, no flicker
    for (int i = 0; i < 40; i++) {
      final rng = math.Random(i * 31 + 7);
      _leaves.add(_LeafData(
        angle: (i / 40) * 2 * math.pi + rng.nextDouble() * 0.8,
        speed: 1.0 + rng.nextDouble() * 1.5,
        distance: 200.0 + rng.nextDouble() * 300.0,
        size: 6.0 + rng.nextDouble() * 14.0,
      ));
    }
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward().then((_) {
        if (mounted) widget.onDone();
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          final t = _ctrl.value;
          final fade = t < 0.65 ? 1.0 : (1.0 - (t - 0.65) / 0.35).clamp(0.0, 1.0);

          return Opacity(
            opacity: fade,
            child: Stack(
              children: List.generate(_leaves.length, (i) {
                final leaf = _leaves[i];
                final eased = Curves.easeOut.transform(t);
                final x = centerX +
                    math.cos(leaf.angle) * leaf.distance * eased * leaf.speed;
                final y = centerY +
                    math.sin(leaf.angle) * leaf.distance * eased * leaf.speed -
                    120 * t * t * leaf.speed;
                final rotation = leaf.angle + t * math.pi * 3;

                return Positioned(
                  left: x - leaf.size / 2,
                  top: y - leaf.size / 2,
                  child: Transform.rotate(
                    angle: rotation,
                    child: Icon(
                      Icons.eco_rounded,
                      color: i.isEven
                          ? GroveColors.lightGreen
                          : GroveColors.paleGreen,
                      size: leaf.size,
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}
