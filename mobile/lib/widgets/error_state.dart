import 'package:flutter/material.dart';

import '../services/api_error.dart';
import '../theme/sky_palette.dart';

/// Friendly error block with a "Coba Lagi" (retry) button.
/// Pass the raw [error]; it is converted by [friendlyError] and never shown raw.
class ErrorState extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;
  final bool compact;

  const ErrorState({
    super.key,
    required this.error,
    required this.onRetry,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return Container(
      width: double.infinity,
      margin: compact
          ? const EdgeInsets.symmetric(horizontal: 20)
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      padding: EdgeInsets.all(compact ? 16 : 24),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.expense.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(color: p.shadow, blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_rounded, color: p.expense, size: compact ? 28 : 36),
          const SizedBox(height: 8),
          Text(
            friendlyError(error),
            textAlign: TextAlign.center,
            style: TextStyle(color: p.textPrimary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Coba Lagi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: p.accent,
              side: BorderSide(color: p.accent),
            ),
          ),
        ],
      ),
    );
  }
}
