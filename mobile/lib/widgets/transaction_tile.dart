import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../theme/sky_palette.dart';
import 'format.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  final VoidCallback? onDelete;

  const TransactionTile({super.key, required this.tx, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    final income = tx.isIncome;
    final color = income ? p.income : p.expense;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.18),
            child: Icon(
              income ? Icons.south_west : Icons.north_east,
              color: color,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.category?.name ?? 'Unknown',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tx.note?.isNotEmpty == true
                      ? '${tx.note} • ${formatDate(tx.transactionDate)}'
                      : formatDate(tx.transactionDate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${income ? '+' : '-'}${formatRupiah(tx.amount)}',
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Hapus',
              icon: Icon(Icons.delete_outline,
                  color: p.textSecondary, size: 20),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
