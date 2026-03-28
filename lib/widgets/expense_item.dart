import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/expense.dart';
import '../repositories/expense_repository.dart';
import '../theme/grove_colors.dart';

/// An expense row with swipe-to-delete (swipe left).
class ExpenseItem extends StatelessWidget {
  final Expense expense;
  final ExpenseRepository repository;

  const ExpenseItem({
    super.key,
    required this.expense,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(expense.id),
      direction: DismissDirection.endToStart,
      background: const _DeleteBackground(),
      confirmDismiss: (_) async {
        HapticFeedback.mediumImpact();
        return true;
      },
      onDismissed: (_) {
        repository.delete(expense);
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                '"${expense.description}" eliminado',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: GroveColors.cream,
                ),
              ),
              backgroundColor: GroveColors.textMid,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            ),
          );
      },
      child: _ItemContent(expense: expense),
    );
  }
}

// ── Delete background ─────────────────────────────────────────────────────────

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 22),
      decoration: BoxDecoration(
        color: GroveColors.errorBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: GroveColors.errorOrange.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.delete_outline_rounded,
            color: GroveColors.errorText,
            size: 20,
          ),
          const SizedBox(height: 2),
          Text(
            'BORRAR',
            style: GoogleFonts.outfit(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: GroveColors.errorText,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Item content ──────────────────────────────────────────────────────────────

class _ItemContent extends StatelessWidget {
  final Expense expense;

  const _ItemContent({required this.expense});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: GroveColors.cream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GroveColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: GroveColors.darkGreen.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Category icon
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: expense.category.tintColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                expense.category.emoji,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Description + meta
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.description,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: GroveColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      expense.category.label,
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: GroveColors.textSoft,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Container(
                        width: 2,
                        height: 2,
                        decoration: BoxDecoration(
                          color: GroveColors.textSoft.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Text(
                      expense.formattedTime,
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        color: GroveColors.textSoft,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Amount
          Text(
            expense.formattedAmount,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: GroveColors.darkGreen,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}
