import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../models/transaction.dart';
import '../../../widgets/category_icon.dart';

String _amountPrefix(TransactionType t) => switch (t) {
  TransactionType.income  => '+',
  TransactionType.expense => '−',
  TransactionType.saving  => '🌱',
};

Color _amountColor(TransactionType t) => switch (t) {
  TransactionType.income  => const Color(0xFF3da666),
  TransactionType.expense => GroveColors.terracotta,
  TransactionType.saving  => const Color(0xFFc9a84c),
};

class TransactionItem extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;

  const TransactionItem({
    super.key,
    required this.transaction,
    required this.onDelete,
    this.onEdit,
  });

  Future<void> _confirmDelete(BuildContext context) async {
    HapticFeedback.lightImpact();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GroveColors.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '¿Eliminar este gasto?',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: GroveColors.text,
          ),
        ),
        content: Text(
          '${transaction.description}  ·  \$${NumberFormat("#,##0.00").format(transaction.amount)}',
          style: GoogleFonts.outfit(fontSize: 14, color: GroveColors.textSoft),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancelar',
              style: GoogleFonts.outfit(
                fontSize: 15,
                color: GroveColors.textMid,
              ),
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
      onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        HapticFeedback.mediumImpact();
        onDelete();
      },
      background: _DeleteBackground(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        decoration: BoxDecoration(
          color: GroveColors.cream,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: GroveColors.border),
        ),
        child: Row(
          children: [
            // Category icon
            CategoryIcon(
              category: transaction.category,
              backgroundColor: const Color(0xFFe8f5ee),
              iconColor: const Color(0xFF3da666),
            ),
            const SizedBox(width: 12),
            // Description + category
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: GroveColors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${transaction.category.label} · ${DateFormat('HH:mm').format(transaction.time)}',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: GroveColors.textSoft,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Amount
            Text(
              '${_amountPrefix(transaction.type)}\$${_formatAmount(transaction.amount)}',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _amountColor(transaction.type),
              ),
            ),
            const SizedBox(width: 4),
            // Action buttons
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onEdit != null)
                  _IconBtn(
                    icon: Icons.edit_outlined,
                    color: GroveColors.textMid,
                    onTap: onEdit!,
                  ),
                _IconBtn(
                  icon: Icons.delete_outline_rounded,
                  color: GroveColors.terracotta,
                  onTap: () => _confirmDelete(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 1000) {
      return NumberFormat('#,##0.00').format(amount);
    }
    return NumberFormat('0.00').format(amount);
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _IconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: GroveColors.terracotta,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.delete_outline_rounded,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(height: 2),
          Text(
            'Eliminar',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
