import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/transaction.dart';
import '../../../models/expense_category.dart';
import '../../../services/hive_service.dart';
import '../../../widgets/category_icon.dart';
import '../../home/widgets/transaction_item.dart';
import '../../../widgets/edit_transaction_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  final HiveService hive;

  const TransactionsScreen({super.key, required this.hive});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchCtrl = TextEditingController();
  ExpenseCategory? _selectedCategory;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Transaction> _filter(List<Transaction> all) {
    return all.where((t) {
      final matchesQuery = _query.isEmpty ||
          t.description.toLowerCase().contains(_query.toLowerCase());
      final matchesCategory =
          _selectedCategory == null || t.category == _selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  /// Groups transactions by date label.
  Map<String, List<Transaction>> _group(List<Transaction> txs) {
    final now = DateTime.now();
    final result = <String, List<Transaction>>{};
    for (final t in txs) {
      final String key;
      if (_isSameDay(t.time, now)) {
        key = 'Hoy';
      } else if (_isSameDay(t.time, now.subtract(const Duration(days: 1)))) {
        key = 'Ayer';
      } else {
        key = DateFormat('d MMM yyyy', 'es').format(t.time);
      }
      result.putIfAbsent(key, () => []).add(t);
    }
    return result;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GroveColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(),
            _SearchBar(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
            ),
            _CategoryFilter(
              selected: _selectedCategory,
              onSelected: (c) =>
                  setState(() => _selectedCategory = _selectedCategory == c ? null : c),
            ),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: widget.hive.transactionsListenable,
                builder: (context, _, box) {
                  final all = widget.hive.getAllTransactions()
                    ..sort((a, b) => b.time.compareTo(a.time));
                  final filtered = _filter(all);
                  final grouped = _group(filtered);

                  if (filtered.isEmpty) {
                    return _EmptyState(
                      hasFilters: _query.isNotEmpty || _selectedCategory != null,
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
                    physics: const ClampingScrollPhysics(),
                    itemCount: grouped.length,
                    itemBuilder: (context, groupIndex) {
                      final dateKey = grouped.keys.elementAt(groupIndex);
                      final items = grouped[dateKey]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
                            child: Row(
                              children: [
                                Text(
                                  dateKey,
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: GroveColors.textMid,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    color: GroveColors.divider,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '\$${NumberFormat('#,##0.00').format(items.fold(0.0, (s, t) => s + t.amount))}',
                                  style: GoogleFonts.cormorantGaramond(
                                    fontSize: 14,
                                    color: GroveColors.textMid,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...items.asMap().entries.map((e) {
                            return TransactionItem(
                              transaction: e.value,
                              onEdit: () => EditTransactionSheet.show(
                                context,
                                existing: e.value,
                                onSave: (updated) =>
                                    widget.hive.updateTransaction(updated),
                              ),
                              onDelete: () async {
                                // Guardamos la transacción para poder restaurarla con Deshacer
                                final deleted = e.value;
                                try {
                                  await widget.hive.deleteTransaction(deleted);
                                } catch (_) {
                                  return;
                                }
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context)
                                  ..clearSnackBars()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        AppStrings.homeDeletedSnack,
                                        style: GoogleFonts.outfit(fontSize: 14),
                                      ),
                                      backgroundColor: GroveColors.text,
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 4),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      action: SnackBarAction(
                                        label: AppStrings.homeUndoLabel,
                                        textColor: GroveColors.lightGreen,
                                        onPressed: () async {
                                          try {
                                            await widget.hive.addTransaction(deleted);
                                          } catch (_) {}
                                        },
                                      ),
                                    ),
                                  );
                              },
                            )
                                .animate(
                                  delay: Duration(milliseconds: groupIndex * 40 + e.key * 40),
                                )
                                .fadeIn(duration: 250.ms)
                                .slideY(begin: 0.1);
                          }),
                        ],
                      );
                    },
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

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Text(
        AppStrings.transactionsTitle,
        style: GoogleFonts.cormorantGaramond(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: GroveColors.text,
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: GoogleFonts.outfit(fontSize: 15, color: GroveColors.text),
        decoration: InputDecoration(
          hintText: AppStrings.transactionsSearch,
          hintStyle: GoogleFonts.outfit(fontSize: 15, color: GroveColors.textSoft),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: GroveColors.textSoft,
            size: 20,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    controller.clear();
                    onChanged('');
                  },
                  child: const Icon(
                    Icons.close_rounded,
                    color: GroveColors.textSoft,
                    size: 18,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  final ExpenseCategory? selected;
  final ValueChanged<ExpenseCategory> onSelected;

  const _CategoryFilter({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        children: ExpenseCategory.values.map((c) {
          final isSelected = selected == c;
          return GestureDetector(
            onTap: () => onSelected(c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? GroveColors.darkGreen : GroveColors.cream,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? GroveColors.darkGreen : GroveColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    CategoryIcon.iconPath(c),
                    width: 14,
                    height: 14,
                    colorFilter: ColorFilter.mode(
                      isSelected ? Colors.white : const Color(0xFF3da666),
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    c.label,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : GroveColors.textMid,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasFilters;

  const _EmptyState({required this.hasFilters});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFe8f5ee),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.eco_rounded, color: Color(0xFF3da666), size: 30),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters
                ? AppStrings.transactionsEmptySearch
                : AppStrings.transactionsEmpty,
            style: GoogleFonts.outfit(fontSize: 16, color: GroveColors.textMid),
          ),
        ],
      ).animate().fadeIn(),
    );
  }
}
