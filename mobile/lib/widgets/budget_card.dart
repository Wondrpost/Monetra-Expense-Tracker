import 'package:flutter/material.dart';

import '../models/budget.dart';
import '../theme/sky_palette.dart';
import 'format.dart';

/// Monthly budget usage with a progress bar that changes color:
/// green (< 75%) -> yellow (75% - 99%) -> red (>= 100%).
class BudgetCard extends StatelessWidget {
  final BudgetStatus budget;
  final VoidCallback? onEdit;

  const BudgetCard({super.key, required this.budget, this.onEdit});

  static Color colorFor(double percentage, SkyPalette p) {
    if (percentage >= 100) return p.expense;
    if (percentage >= 75) return p.warning;
    return p.income;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    final color = colorFor(budget.percentage, p);
    final over = budget.percentage >= 100;
    final fraction = (budget.percentage / 100).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.savings_outlined, size: 18, color: p.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Budget Bulanan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: p.textPrimary, fontWeight: FontWeight.w600)),
              ),
              Text('${budget.percentage.toStringAsFixed(0)}%',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700)),
              if (onEdit != null)
                IconButton(
                  tooltip: 'Ubah budget',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.edit_outlined,
                      size: 18, color: p.textSecondary),
                  onPressed: onEdit,
                ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: fraction),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              builder: (_, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: p.border.withValues(alpha: 0.5),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${formatRupiah(budget.spent)} dari ${formatRupiah(budget.monthlyLimit)}',
            style: TextStyle(color: p.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            over
                ? 'Melebihi budget ${formatRupiah(budget.remaining.abs())}'
                : 'Sisa ${formatRupiah(budget.remaining)}',
            style: TextStyle(
              color: over ? p.expense : p.textSecondary,
              fontSize: 12,
              fontWeight: over ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
