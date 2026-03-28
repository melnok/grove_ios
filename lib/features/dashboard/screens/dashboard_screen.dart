import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/expense_category.dart';
import '../../../services/hive_service.dart';

class DashboardScreen extends StatelessWidget {
  final HiveService hive;

  const DashboardScreen({super.key, required this.hive});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GroveColors.bg,
      body: ValueListenableBuilder(
        valueListenable: hive.transactionsListenable,
        builder: (context, _, box) {
          final now = DateTime.now();
          final profile = hive.getProfile();
          final monthTx = hive.getTransactionsForMonth(now);
          final spent = monthTx.fold(0.0, (s, t) => s + t.amount);
          final budget = profile.monthlyBudget;
          final saved = (profile.monthlyIncome - spent).clamp(0.0, double.infinity);
          final categoryTotals = hive.categoryTotalsForMonth(now);
          final monthlyTotals = hive.monthlyTotals();

          return CustomScrollView(
            physics: const ClampingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _DashboardHeader(
                  greeting: _greeting(profile.name),
                  month: DateFormat('MMMM yyyy', 'es').format(now),
                ),
              ),
              SliverToBoxAdapter(
                child: _BalanceSection(
                  spent: spent,
                  budget: budget,
                  saved: saved,
                  income: profile.monthlyIncome,
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
              ),
              if (categoryTotals.isNotEmpty) ...[
                // SliverToBoxAdapter envuelve el widget normal para usarlo en slivers:
                SliverToBoxAdapter(
                  child: _SectionHeader(title: AppStrings.dashboardCategories)
                      .animate().fadeIn(delay: 200.ms),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: _CategoryChart(totals: categoryTotals)
                        .animate().fadeIn(delay: 250.ms).slideY(begin: 0.1),
                  ),
                ),
              ],
              SliverToBoxAdapter(
                child: _SectionHeader(title: AppStrings.dashboardTrend)
                    .animate().fadeIn(delay: 300.ms),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: _TrendChart(monthlyTotals: monthlyTotals)
                      .animate().fadeIn(delay: 350.ms).slideY(begin: 0.1),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          );
        },
      ),
    );
  }

  String _greeting(String name) {
    final displayName = name.isNotEmpty ? ', $name' : '';
    final h = DateTime.now().hour;
    if (h < 12) return '${AppStrings.homeGreetingMorning}$displayName';
    if (h < 19) return '${AppStrings.homeGreetingAfternoon}$displayName';
    return '${AppStrings.homeGreetingEvening}$displayName';
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _DashboardHeader extends StatelessWidget {
  final String greeting;
  final String month;

  const _DashboardHeader({required this.greeting, required this.month});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: GoogleFonts.outfit(fontSize: 14, color: GroveColors.textSoft),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.dashboardTitle,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 32, fontWeight: FontWeight.w600, color: GroveColors.text,
            ),
          ),
          Text(
            month,
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: GroveColors.textMid,
              textStyle: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Balance Section ───────────────────────────────────────────────────────────

class _BalanceSection extends StatelessWidget {
  final double spent;
  final double budget;
  final double saved;
  final double income;

  const _BalanceSection({
    required this.spent,
    required this.budget,
    required this.saved,
    required this.income,
  });

  @override
  Widget build(BuildContext context) {
    final progress = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final isOver = spent > budget && budget > 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: GroveColors.darkGreen,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    label: AppStrings.dashboardSpent,
                    value: '\$${_fmt(spent)}',
                    valueColor: GroveColors.terracotta,
                    light: true,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    label: AppStrings.dashboardSaved,
                    value: '\$${_fmt(saved)}',
                    valueColor: GroveColors.lightGreen,
                    light: true,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    label: AppStrings.dashboardBudget,
                    value: '\$${_fmt(budget)}',
                    valueColor: Colors.white.withValues(alpha: 0.7),
                    light: true,
                  ),
                ),
              ],
            ),
            if (budget > 0) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOut,
                  builder: (_, v, child) => LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(
                      isOver ? GroveColors.errorOrange : GroveColors.brightGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isOver
                    ? AppStrings.dashboardWarning
                    : AppStrings.dashboardPositive,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _fmt(double v) =>
      NumberFormat('#,##0.00').format(v);
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool light;

  const _StatItem({
    required this.label,
    required this.value,
    required this.valueColor,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 11,
            color: light
                ? Colors.white.withValues(alpha: 0.6)
                : GroveColors.textSoft,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

// ── Category Chart ────────────────────────────────────────────────────────────

class _CategoryChart extends StatefulWidget {
  final Map<ExpenseCategory, double> totals;

  const _CategoryChart({required this.totals});

  @override
  State<_CategoryChart> createState() => _CategoryChartState();
}

class _CategoryChartState extends State<_CategoryChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.totals.values.fold(0.0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    final sorted = widget.totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final sections = sorted.asMap().entries.map((e) {
      final i = e.key;
      final entry = e.value;
      final pct = entry.value / total;
      final isTouched = i == _touched;
      return PieChartSectionData(
        color: _chartColor(entry.key),
        value: entry.value,
        title: isTouched ? '${(pct * 100).round()}%' : '',
        radius: isTouched ? 56 : 48,
        titleStyle: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GroveColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 36,
                sectionsSpace: 2,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        _touched = -1;
                      } else {
                        _touched = response.touchedSection!.touchedSectionIndex;
                      }
                    });
                  },
                ),
              ),
              swapAnimationDuration: const Duration(milliseconds: 300),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: sorted.take(5).map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _chartColor(e.key),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.key.label,
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: GroveColors.textMid,
                          ),
                        ),
                      ),
                      Text(
                        '\$${NumberFormat('#,##0').format(e.value)}',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: GroveColors.text,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  static const _palette = [
    Color(0xFF2d6a4f), // darkest green
    Color(0xFF40916c),
    Color(0xFF52b788),
    Color(0xFF74c69d),
    Color(0xFF95d5b2),
    Color(0xFFb7e4c7),
    Color(0xFFd8f3dc),
    Color(0xFFc9a84c), // gold accent
  ];

  Color _chartColor(ExpenseCategory cat) {
    final index = ExpenseCategory.values.indexOf(cat);
    return _palette[index % _palette.length];
  }
}

// ── Trend Chart ───────────────────────────────────────────────────────────────

class _TrendChart extends StatelessWidget {
  final List<double> monthlyTotals;

  const _TrendChart({required this.monthlyTotals});

  @override
  Widget build(BuildContext context) {
    final maxVal = monthlyTotals.isEmpty
        ? 1.0
        : monthlyTotals.reduce((a, b) => a > b ? a : b);

    final now = DateTime.now();
    final labels = List.generate(6, (i) {
      final m = DateTime(now.year, now.month - (5 - i));
      return DateFormat('MMM', 'es').format(m);
    });

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GroveColors.border),
      ),
      child: SizedBox(
        height: 160,
        child: BarChart(
          BarChartData(
            maxY: maxVal * 1.2 + 1,
            minY: 0,
            barGroups: List.generate(monthlyTotals.length, (i) {
              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: monthlyTotals[i],
                    color: i == monthlyTotals.length - 1
                        ? GroveColors.darkGreen
                        : GroveColors.paleGreen,
                    width: 24,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                  ),
                ],
              );
            }),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        labels[i],
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          color: GroveColors.textSoft,
                        ),
                      ),
                    );
                  },
                ),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxVal > 0 ? maxVal / 3 : 1,
              getDrawingHorizontalLine: (_) => FlLine(
                color: GroveColors.border,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    '\$${NumberFormat('#,##0').format(rod.toY)}',
                    GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),
          ),
          swapAnimationDuration: const Duration(milliseconds: 400),
        ),
      ),
    );
  }
}


/// Widget normal — debe envolverse en SliverToBoxAdapter en la lista de slivers.
/// NO extiende SliverToBoxAdapter para poder usarse con .animate().
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      child: Text(
        title,
        style: GoogleFonts.cormorantGaramond(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: GroveColors.text,
        ),
      ),
    );
  }
}
