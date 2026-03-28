import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/grove_colors.dart';
import '../models/transaction.dart';
import '../models/expense_category.dart';
import 'category_icon.dart';

/// Sheet unificado para AGREGAR y EDITAR gastos.
///
/// Uso para agregar nuevo:
///   EditTransactionSheet.show(context, onSave: (tx) => hive.addTransaction(tx));
///
/// Uso para editar existente:
///   EditTransactionSheet.show(context, existing: tx, onSave: (tx) => hive.updateTransaction(tx));
class EditTransactionSheet extends StatefulWidget {
  /// null = modo agregar. non-null = modo editar con campos pre-llenados.
  final Transaction? existing;
  final Future<void> Function(Transaction) onSave;

  const EditTransactionSheet._({
    required this.existing,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    Transaction? existing,
    required Future<void> Function(Transaction) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // Evita que el modal se cierre solo al tocar fuera mientras se guarda
      isDismissible: true,
      builder: (_) => EditTransactionSheet._(
        existing: existing,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditTransactionSheet> createState() => _EditTransactionSheetState();
}

class _EditTransactionSheetState extends State<EditTransactionSheet> {
  late final TextEditingController _descCtrl;
  late final TextEditingController _amountCtrl;
  late ExpenseCategory? _category;
  late DateTime _date;

  bool _saving = false;
  String? _descError;
  String? _amountError;
  bool _showCategoryError = false;

  bool get _isAdd => widget.existing == null;

  @override
  void initState() {
    super.initState();
    _descCtrl = TextEditingController(
      text: widget.existing?.description ?? '',
    );
    _amountCtrl = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.amount.toStringAsFixed(2)
          : '',
    );
    _category = widget.existing?.category;
    // Para nuevo gasto: siempre arranca en HOY (no en DateTime.now() con hora,
    // sino en medianoche del día actual para que los chips Hoy/Ayer/Antier
    // comparen correctamente).
    final now = DateTime.now();
    _date = widget.existing?.time ??
        DateTime(now.year, now.month, now.day, now.hour, now.minute);
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  // ── Validación y guardado ─────────────────────────────────────────────────

  Future<void> _save() async {
    // 1. Validar descripción
    final desc = _descCtrl.text.trim();
    if (desc.isEmpty) {
      setState(() => _descError = 'Ingresa una descripción');
      return;
    }

    // 2. Validar monto
    final rawAmount = _amountCtrl.text.trim().replaceAll(',', '.');
    final amount = double.tryParse(rawAmount);
    if (amount == null || amount < 0.01 || amount > 9999999) {
      setState(() => _amountError = 'Ingresa un monto válido (ej: 45.50)');
      return;
    }

    // 3. Validar categoría
    if (_category == null) {
      setState(() => _showCategoryError = true);
      HapticFeedback.mediumImpact();
      return;
    }

    // 4. Guardar
    setState(() {
      _saving = true;
      _descError = null;
      _amountError = null;
      _showCategoryError = false;
    });

    final tx = Transaction(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      description: desc,
      amount: amount,
      time: _date,
      category: _category!,
    );

    try {
      await widget.onSave(tx);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      // Hive u otro error: desbloquear el botón y mostrar mensaje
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
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // viewInsets.bottom = altura del teclado. Se recalcula en cada rebuild
    // porque MediaQuery propaga cambios a sus descendientes.
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: GroveColors.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      // SingleChildScrollView resuelve el overflow cuando el teclado está abierto.
      // La clave es: isScrollControlled: true en showModalBottomSheet (ya puesto)
      // + padding bottom = altura del teclado.
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + keyboardHeight),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: GroveColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Título
            Text(
              _isAdd ? 'Nuevo gasto' : 'Editar gasto',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: GroveColors.text,
              ),
            ),
            const SizedBox(height: 24),

            // ── Descripción ────────────────────────────────────────────────
            _Label('Descripción'),
            const SizedBox(height: 6),
            _TextField(
              controller: _descCtrl,
              hint: 'Ej: Café, Taxi, Renta...',
              error: _descError,
              capitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_descError != null) setState(() => _descError = null);
              },
            ),
            const SizedBox(height: 16),

            // ── Monto ──────────────────────────────────────────────────────
            _Label('Monto'),
            const SizedBox(height: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: GroveColors.cream,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _amountError != null
                          ? GroveColors.errorOrange
                          : GroveColors.border,
                      width: _amountError != null ? 1.5 : 1.0,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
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
                          controller: _amountCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                          ],
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                            color: GroveColors.text,
                          ),
                          decoration: InputDecoration(
                            hintText: '0.00',
                            hintStyle: GoogleFonts.cormorantGaramond(
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                              color: GroveColors.textSoft,
                            ),
                            border: InputBorder.none,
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
                ),
                if (_amountError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _amountError!,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: GroveColors.errorText,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // ── Categoría ──────────────────────────────────────────────────
            _Label('Categoría'),
            if (_showCategoryError) ...[
              const SizedBox(height: 4),
              Text(
                'Selecciona una categoría',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: GroveColors.errorText,
                ),
              ),
            ],
            const SizedBox(height: 8),
            _CategoryGrid(
              selected: _category,
              onSelected: (c) => setState(() {
                _category = c;
                _showCategoryError = false;
              }),
            ),
            const SizedBox(height: 20),

            // ── Fecha ──────────────────────────────────────────────────────
            _Label('Fecha'),
            const SizedBox(height: 8),
            _DateChips(
              selected: _date,
              onSelected: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 28),

            // ── Botón guardar ──────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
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
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        _isAdd ? 'Guardar gasto' : 'Guardar cambios',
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

// ── Category Grid ─────────────────────────────────────────────────────────────

class _CategoryGrid extends StatelessWidget {
  final ExpenseCategory? selected;
  final ValueChanged<ExpenseCategory> onSelected;

  const _CategoryGrid({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.80,
      ),
      itemCount: ExpenseCategory.values.length,
      itemBuilder: (_, i) {
        final cat = ExpenseCategory.values[i];
        final isSel = selected == cat;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onSelected(cat);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: isSel ? const Color(0xFFb8e6c8) : GroveColors.cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSel ? const Color(0xFF3da666) : GroveColors.border,
                width: isSel ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  CategoryIcon.iconPath(cat),
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    isSel ? GroveColors.darkGreen : const Color(0xFF3da666),
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  cat.label,
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight:
                        isSel ? FontWeight.w600 : FontWeight.w400,
                    color: isSel
                        ? GroveColors.darkGreen
                        : GroveColors.textMid,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Date Chips ────────────────────────────────────────────────────────────────

class _DateChips extends StatelessWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  const _DateChips({required this.selected, required this.onSelected});

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final dayBefore = DateTime(now.year, now.month, now.day - 2);

    final isToday = _sameDay(selected, today);
    final isYesterday = _sameDay(selected, yesterday);
    final isDayBefore = _sameDay(selected, dayBefore);
    final isCustom = !isToday && !isYesterday && !isDayBefore;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(
          label: 'Hoy',
          selected: isToday,
          onTap: () => onSelected(today),
        ),
        _Chip(
          label: 'Ayer',
          selected: isYesterday,
          onTap: () => onSelected(yesterday),
        ),
        _Chip(
          label: 'Antier',
          selected: isDayBefore,
          onTap: () => onSelected(dayBefore),
        ),
        _Chip(
          label: isCustom
              ? DateFormat('d MMM', 'es').format(selected)
              : 'Elegir fecha',
          selected: isCustom,
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: selected,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              builder: (ctx, child) => Theme(
                data: ThemeData(
                  colorScheme: const ColorScheme.light(
                    primary: GroveColors.darkGreen,
                    onPrimary: Colors.white,
                    surface: GroveColors.bg,
                    onSurface: GroveColors.text,
                  ),
                ),
                child: child!,
              ),
            );
            if (picked != null) {
              onSelected(DateTime(
                picked.year,
                picked.month,
                picked.day,
                now.hour,
                now.minute,
              ));
            }
          },
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFb8e6c8) : GroveColors.cream,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF3da666) : GroveColors.border,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? GroveColors.darkGreen : GroveColors.textMid,
          ),
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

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

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? error;
  final TextCapitalization capitalization;
  final ValueChanged<String>? onChanged;

  const _TextField({
    required this.controller,
    required this.hint,
    this.error,
    this.capitalization = TextCapitalization.none,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: GroveColors.cream,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: error != null ? GroveColors.errorOrange : GroveColors.border,
              width: error != null ? 1.5 : 1.0,
            ),
          ),
          child: TextField(
            controller: controller,
            textCapitalization: capitalization,
            onChanged: onChanged,
            style: GoogleFonts.outfit(
              fontSize: 15,
              color: GroveColors.text,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.outfit(
                fontSize: 15,
                color: GroveColors.textSoft,
              ),
              contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              border: InputBorder.none,
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 4),
          Text(
            error!,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: GroveColors.errorText,
            ),
          ),
        ],
      ],
    );
  }
}
