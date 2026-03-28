import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../models/expense_category.dart';
import '../../../models/transaction.dart';
import '../../../services/hive_service.dart';
import '../../../widgets/category_icon.dart';
import '../../../widgets/edit_transaction_sheet.dart';

class AnalyticsScreen extends StatelessWidget {
  final HiveService hive;

  const AnalyticsScreen({super.key, required this.hive});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GroveColors.bg,
      body: ValueListenableBuilder(
        valueListenable: hive.transactionsListenable,
        builder: (context, _, box) {
          final now = DateTime.now();

          // ── Datos del mes actual ──────────────────────────────────────────
          final thisMonth = hive.getTransactionsForMonth(now);
          final lastMonth = hive.getTransactionsForMonth(
            DateTime(now.year, now.month - 1),
          );

          final thisTotal = thisMonth.fold(0.0, (s, t) => s + t.amount);
          final lastTotal = lastMonth.fold(0.0, (s, t) => s + t.amount);

          final daysElapsed = now.day;
          final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
          final daysRemaining = daysInMonth - daysElapsed;

          final avgDay = daysElapsed > 0 ? thisTotal / daysElapsed : 0.0;
          final lastDaysInMonth = DateTime(now.year, now.month, 0).day;
          final lastAvgDay = lastDaysInMonth > 0 ? lastTotal / lastDaysInMonth : 0.0;

          final profile = hive.getProfile();
          final budget = profile.monthlyBudget;
          final budgetPct = budget > 0
              ? (thisTotal / budget).clamp(0.0, 2.0)
              : 0.0;

          // ── Categorías ────────────────────────────────────────────────────
          final categoryTotals = hive.categoryTotalsForMonth(now);
          final sortedCategories = categoryTotals.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final top3 = sortedCategories.take(3).toList();

          // ── Mejor día ────────────────────────────────────────────────────
          final bestDay = hive.bestDayOfWeek(now);
          const dayNames = [
            'Lunes', 'Martes', 'Miércoles',
            'Jueves', 'Viernes', 'Sábado', 'Domingo',
          ];

          // ── Historial de meses ────────────────────────────────────────────
          final availableMonths = hive.getAvailableMonths();

          return CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // ── Título ───────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 8),
                  child: Text(
                    'Análisis',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: GroveColors.text,
                    ),
                  ),
                ),
              ),

              // ── Resumen del mes ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: _BudgetSummaryCard(
                    spent: thisTotal,
                    budget: budget,
                    budgetPct: budgetPct,
                    daysRemaining: daysRemaining,
                  )
                      .animate(delay: 80.ms)
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.08),
                ),
              ),

              // ── Top 3 categorías ─────────────────────────────────────────
              if (top3.isNotEmpty) ...[
                _SectionTitle(
                  'Top categorías',
                  delay: 140,
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        if (i >= top3.length) return null;
                        return _Top3Item(
                          rank: i + 1,
                          category: top3[i].key,
                          amount: top3[i].value,
                          total: thisTotal,
                        )
                            .animate(delay: (180 + i * 60).ms)
                            .fadeIn(duration: 250.ms)
                            .slideX(begin: -0.05);
                      },
                      childCount: top3.length,
                    ),
                  ),
                ),
              ],

              // ── Promedio diario + Mejor día ──────────────────────────────
              _SectionTitle('Este mes', delay: 320),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _SmallStatCard(
                          icon: Icons.calendar_today_outlined,
                          iconColor: GroveColors.midGreen,
                          label: 'Promedio diario',
                          value: '\$${NumberFormat('#,##0').format(avgDay)}',
                          subtitle: lastAvgDay > 0
                              ? _compareLabel(avgDay, lastAvgDay)
                              : null,
                          subtitleColor: avgDay <= lastAvgDay
                              ? GroveColors.brightGreen
                              : GroveColors.terracotta,
                        )
                            .animate(delay: 360.ms)
                            .fadeIn(duration: 250.ms)
                            .slideY(begin: 0.1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SmallStatCard(
                          icon: Icons.star_outline_rounded,
                          iconColor: GroveColors.gold,
                          label: 'Mejor día',
                          value: bestDay >= 0
                              ? dayNames[bestDay]
                              : 'Sin datos',
                          subtitle: bestDay >= 0 ? 'gastas menos 🌱' : null,
                          subtitleColor: GroveColors.brightGreen,
                        )
                            .animate(delay: 410.ms)
                            .fadeIn(duration: 250.ms)
                            .slideY(begin: 0.1),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Insight inteligente ──────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: _InsightCard(
                    categoryTotals: categoryTotals,
                    thisTotal: thisTotal,
                    lastTotal: lastTotal,
                  )
                      .animate(delay: 460.ms)
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.08),
                ),
              ),

              // ── Historial por meses ──────────────────────────────────────
              if (availableMonths.isNotEmpty) ...[
                _SectionTitle('Historial', delay: 500),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        if (i >= availableMonths.length) return null;
                        return _MonthExpansionTile(
                          key: ValueKey(
                            '${availableMonths[i].year}_${availableMonths[i].month}',
                          ),
                          month: availableMonths[i],
                          hive: hive,
                        )
                            .animate(delay: (520 + i * 50).ms)
                            .fadeIn(duration: 250.ms)
                            .slideY(begin: 0.06);
                      },
                      childCount: availableMonths.length,
                    ),
                  ),
                ),
              ] else
                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Texto de comparación contra el mes anterior.
  static String _compareLabel(double current, double last) {
    if (last == 0) return '';
    final pct = ((current - last) / last * 100).abs().round();
    return current <= last
        ? '$pct% menos que el mes pasado'
        : '$pct% más que el mes pasado';
  }
}

// ── Section title sliver ──────────────────────────────────────────────────────

class _SectionTitle extends SliverToBoxAdapter {
  _SectionTitle(String title, {int delay = 0})
      : super(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
            child: Text(
              title,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: GroveColors.text,
              ),
            ),
          ).animate(delay: delay.ms).fadeIn(duration: 250.ms),
        );
}

// ── Budget Summary Card ───────────────────────────────────────────────────────

class _BudgetSummaryCard extends StatelessWidget {
  final double spent;
  final double budget;
  final double budgetPct;
  final int daysRemaining;

  const _BudgetSummaryCard({
    required this.spent,
    required this.budget,
    required this.budgetPct,
    required this.daysRemaining,
  });

  Color get _barColor {
    if (budgetPct < 0.8) return GroveColors.brightGreen;
    if (budgetPct <= 1.0) return GroveColors.gold;
    return GroveColors.terracotta;
  }

  @override
  Widget build(BuildContext context) {
    final hasBudget = budget > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GroveColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Resumen del mes',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GroveColors.textMid,
                  letterSpacing: 0.2,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: GroveColors.paleGreen.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$daysRemaining días restantes',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    color: GroveColors.darkGreen,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${NumberFormat('#,##0.00').format(spent)}',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: GroveColors.terracotta,
                ),
              ),
              if (hasBudget) ...[
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '/ \$${NumberFormat('#,##0').format(budget)}',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      color: GroveColors.textSoft,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (hasBudget) ...[
            const SizedBox(height: 12),
            // Barra de progreso animada
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                  begin: 0.0,
                  end: budgetPct.clamp(0.0, 1.0),
                ),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, v, child) => LinearProgressIndicator(
                  value: v,
                  minHeight: 7,
                  backgroundColor: GroveColors.border,
                  valueColor: AlwaysStoppedAnimation(_barColor),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(budgetPct * 100).clamp(0.0, 999.0).round()}% del presupuesto usado',
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: _barColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'Define un presupuesto en Ajustes para ver tu progreso.',
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: GroveColors.textSoft,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Top 3 Category Item ───────────────────────────────────────────────────────

class _Top3Item extends StatelessWidget {
  final int rank;
  final ExpenseCategory category;
  final double amount;
  final double total;

  const _Top3Item({
    required this.rank,
    required this.category,
    required this.amount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (amount / total).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GroveColors.border),
      ),
      child: Row(
        children: [
          // Badge de posición
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: rank == 1
                  ? GroveColors.gold
                  : rank == 2
                      ? GroveColors.paleGreen
                      : GroveColors.divider,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: rank == 1 ? Colors.white : GroveColors.darkGreen,
              ),
            ),
          ),
          const SizedBox(width: 10),
          CategoryIcon(
            category: category,
            size: 16,
            backgroundColor: const Color(0xFFe8f5ee),
            iconColor: const Color(0xFF3da666),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      category.label,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: GroveColors.text,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '\$${NumberFormat('#,##0').format(amount)}',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: GroveColors.text,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${(pct * 100).round()}%',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: GroveColors.textSoft,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: pct),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, child) => LinearProgressIndicator(
                      value: v,
                      minHeight: 4,
                      backgroundColor: GroveColors.border,
                      valueColor: AlwaysStoppedAnimation(category.tintColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small Stat Card ───────────────────────────────────────────────────────────

class _SmallStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String? subtitle;
  final Color? subtitleColor;

  const _SmallStatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.subtitle,
    this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GroveColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: GroveColors.text,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 11,
              color: GroveColors.textSoft,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: subtitleColor ?? GroveColors.textSoft,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Insight Card ──────────────────────────────────────────────────────────────

class _InsightCard extends StatelessWidget {
  final Map<ExpenseCategory, double> categoryTotals;
  final double thisTotal;
  final double lastTotal;

  const _InsightCard({
    required this.categoryTotals,
    required this.thisTotal,
    required this.lastTotal,
  });

  String get _message {
    if (categoryTotals.isEmpty) {
      return 'Cada peso que rastreas es un paso hacia tus metas.';
    }

    // Comparar con mes anterior
    if (lastTotal > 0 && thisTotal < lastTotal) {
      final saved = lastTotal - thisTotal;
      return '¡Este mes gastaste \$${NumberFormat('#,##0').format(saved)} menos que el anterior! Sigue así. 🌱';
    }

    // Categoría dominante
    final top = categoryTotals.entries
        .reduce((a, b) => a.value > b.value ? a : b);
    final pct = thisTotal > 0
        ? (top.value / thisTotal * 100).round()
        : 0;

    if (pct > 40) {
      return '${top.key.label} representa el $pct% de tus gastos. ¿Hay algo que puedas ajustar?';
    }

    if (categoryTotals.length >= 4) {
      return 'Gastos distribuidos en ${categoryTotals.length} categorías. Una buena diversificación.';
    }

    return 'Llevas un registro constante. Eso marca la diferencia a fin de mes. ✨';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFe8f5ee),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: GroveColors.lightGreen.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: GroveColors.darkGreen.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.eco_rounded, color: GroveColors.darkGreen, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              _message,
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: GroveColors.darkGreen,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Month Expansion Tile ──────────────────────────────────────────────────────

class _MonthExpansionTile extends StatefulWidget {
  final DateTime month;
  final HiveService hive;

  const _MonthExpansionTile({
    super.key,
    required this.month,
    required this.hive,
  });

  @override
  State<_MonthExpansionTile> createState() => _MonthExpansionTileState();
}

class _MonthExpansionTileState extends State<_MonthExpansionTile> {
  @override
  Widget build(BuildContext context) {
    final transactions = widget.hive.getTransactionsForMonth(widget.month);
    final total = transactions.fold(0.0, (s, t) => s + t.amount);
    final rawLabel =
        DateFormat('MMMM yyyy', 'es').format(widget.month);
    // Capitalizar primera letra
    final monthLabel =
        rawLabel[0].toUpperCase() + rawLabel.substring(1);

    // Agrupar por categoría
    final byCategory = <ExpenseCategory, List<Transaction>>{};
    for (final t in transactions) {
      byCategory.putIfAbsent(t.category, () => []).add(t);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GroveColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Theme(
          // Quitar dividers por defecto del ExpansionTile
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
          ),
          child: ExpansionTile(
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            childrenPadding: EdgeInsets.zero,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    monthLabel,
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: GroveColors.text,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '\$${NumberFormat('#,##0.00').format(total)}',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: GroveColors.terracotta,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${transactions.length})',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: GroveColors.textSoft,
                  ),
                ),
              ],
            ),
            children: [
              const Divider(height: 1, color: GroveColors.border),
              ...byCategory.entries.map(
                (entry) => _CategoryGroup(
                  category: entry.key,
                  transactions: entry.value,
                  hive: widget.hive,
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Category Group dentro del mes ─────────────────────────────────────────────

class _CategoryGroup extends StatelessWidget {
  final ExpenseCategory category;
  final List<Transaction> transactions;
  final HiveService hive;

  const _CategoryGroup({
    required this.category,
    required this.transactions,
    required this.hive,
  });

  @override
  Widget build(BuildContext context) {
    final catTotal =
        transactions.fold(0.0, (s, t) => s + t.amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sub-encabezado de categoría
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              CategoryIcon(
                category: category,
                size: 12,
                backgroundColor: const Color(0xFFe8f5ee),
                iconColor: const Color(0xFF3da666),
              ),
              const SizedBox(width: 8),
              Text(
                category.label,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GroveColors.textMid,
                ),
              ),
              const Spacer(),
              Text(
                '\$${NumberFormat('#,##0.00').format(catTotal)}',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 14,
                  color: GroveColors.textMid,
                ),
              ),
            ],
          ),
        ),
        // Filas de transacciones
        ...transactions.map(
          (t) => _HistoryTransactionRow(
            transaction: t,
            hive: hive,
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

// ── History Transaction Row (editable y borrable) ─────────────────────────────

class _HistoryTransactionRow extends StatelessWidget {
  final Transaction transaction;
  final HiveService hive;

  const _HistoryTransactionRow({
    required this.transaction,
    required this.hive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 3, 4, 3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: GroveColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  DateFormat('d MMM · HH:mm', 'es').format(transaction.time),
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    color: GroveColors.textSoft,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$${NumberFormat('#,##0.00').format(transaction.amount)}',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: GroveColors.terracotta,
            ),
          ),
          // Botón editar
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              _showEditSheet(context);
            },
            icon: const Icon(
              Icons.edit_outlined,
              size: 16,
              color: GroveColors.textMid,
            ),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.all(8),
            tooltip: 'Editar',
          ),
          // Botón borrar
          IconButton(
            onPressed: () async {
              HapticFeedback.mediumImpact();
              await _deleteWithUndo(context);
            },
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 16,
              color: GroveColors.terracotta,
            ),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.all(8),
            tooltip: 'Eliminar',
          ),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context) {
    EditTransactionSheet.show(
      context,
      existing: transaction,
      onSave: (updated) => hive.updateTransaction(updated),
    );
  }

  Future<void> _deleteWithUndo(BuildContext context) async {
    final deleted = transaction;
    try {
      await hive.deleteTransaction(deleted);
    } catch (_) {
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Gasto eliminado',
            style: GoogleFonts.outfit(fontSize: 14),
          ),
          backgroundColor: GroveColors.text,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            textColor: GroveColors.lightGreen,
            onPressed: () async {
              try {
                await hive.addTransaction(deleted);
              } catch (_) {}
            },
          ),
        ),
      );
  }
}

