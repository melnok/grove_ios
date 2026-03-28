import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/navigation/grove_route.dart';
import '../../../models/transaction.dart';
import '../../../services/hive_service.dart';
import '../../../widgets/edit_transaction_sheet.dart';
import '../../../features/settings/screens/settings_screen.dart';
import '../widgets/transaction_item.dart';
import '../widgets/day_total_card.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  final HiveService hive;

  const HomeScreen({super.key, required this.hive});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString('user_name') ?? '';
      if (mounted) setState(() => _userName = name);
    } catch (_) {}
  }

  String _dayGreeting(String name) {
    final n = name.isNotEmpty ? name : 'tú';
    return switch (DateTime.now().weekday) {
      1 => '¿Cómo va el lunes, $n?',
      2 => 'Martes de enfoque 🌿',
      3 => 'A mitad de semana',
      4 => 'Ya casi viernes',
      5 => '¡Viernes! Que buena semana',
      6 => 'Sábado tranquilo',
      7 => 'Domingo para reflexionar',
      _ => 'Hola, $n',
    };
  }

  void _openAddSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddExpenseScreen(hive: widget.hive)),
    );
  }

  void _openEditSheet(BuildContext context, Transaction tx) {
    EditTransactionSheet.show(
      context,
      existing: tx,
      onSave: (updated) async {
        try {
          await widget.hive.updateTransaction(updated);
        } catch (e) {
          rethrow;
        }
      },
    );
  }

  Future<void> _delete(BuildContext context, Transaction tx) async {
    try {
      await widget.hive.deleteTransaction(tx);
      if (context.mounted) {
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
                    await widget.hive.addTransaction(tx);
                  } catch (_) {}
                },
              ),
            ),
          );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final greeting = _dayGreeting(_userName);

    return Scaffold(
      backgroundColor: GroveColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 0),
              child: Row(
                children: [
                  // Greeting + title
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          greeting,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: GroveColors.textSoft,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Grove',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                            color: GroveColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Botón ajustes
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        GroveRoute(
                          builder: (_) => SettingsScreen(hive: widget.hive),
                        ),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: GroveColors.darkGreen.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.settings_outlined,
                        size: 20,
                        color: GroveColors.textMid,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Botón + agregar gasto
                  GestureDetector(
                    onTap: () => _openAddSheet(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: GroveColors.darkGreen,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Hoja animada decorativa
                  _SwayingLeaf(),
                ],
              ),
            ),

            // ── Lista de hoy ─────────────────────────────────────────────────
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: widget.hive.transactionsListenable,
                builder: (context, _, box) {
                  final txs = widget.hive.getTransactionsForDate(today);

                  if (txs.isEmpty) {
                    return _EmptyState(
                      onAdd: () => _openAddSheet(context),
                    );
                  }

                  final total = txs.fold(0.0, (sum, t) =>
                      t.type == TransactionType.income
                          ? sum + t.amount
                          : sum - t.amount);

                  return CustomScrollView(
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      // Total del día
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                          child: DayTotalCard(total: total),
                        ),
                      ),
                      // Items
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                              final tx = txs[i];
                              return TransactionItem(
                                transaction: tx,
                                onEdit: () => _openEditSheet(ctx, tx),
                                onDelete: () => _delete(ctx, tx),
                              )
                                  .animate(delay: (i * 50).ms)
                                  .fadeIn(duration: 250.ms);
                            },
                            childCount: txs.length,
                          ),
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

// ── Hoja animada ──────────────────────────────────────────────────────────────

class _SwayingLeaf extends StatefulWidget {
  @override
  State<_SwayingLeaf> createState() => _SwayingLeafState();
}

class _SwayingLeafState extends State<_SwayingLeaf>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Transform.rotate(
        angle: 0.10 * (_ctrl.value * 2 - 1),
        child: child,
      ),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: GroveColors.darkGreen.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.eco_rounded, color: GroveColors.lightGreen, size: 22),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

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
            child: const Icon(Icons.eco_rounded, color: Color(0xFF3da666), size: 36),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: 0,
                end: -8,
                duration: 2400.ms,
                curve: Curves.easeInOut,
              ),
          const SizedBox(height: 20),
          Text(
            AppStrings.homeEmptyTitle,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: GroveColors.textMid,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.homeEmptySubtitle,
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: GroveColors.textSoft,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          // CTA al estado vacío
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: GroveColors.darkGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Agregar primer gasto',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }
}

// ── Formato de montos ─────────────────────────────────────────────────────────
// (Helper local para el daily total en la card)
// ignore: unused_element
String _formatAmount(double amount) {
  if (amount >= 1000) return NumberFormat('#,##0.00').format(amount);
  return NumberFormat('0.00').format(amount);
}
