import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/sky_palette.dart';

/// Dialog to edit the monthly budget. Returns the new limit, or null when
/// cancelled.
///
/// The TextEditingController is owned by this State and disposed only in
/// [State.dispose], which runs after the dialog route (and its TextField) has
/// fully left the tree. Disposing it right after `showDialog` returned, while
/// the exit animation was still running, caused
/// `'_dependents.isEmpty': is not true`.
class BudgetDialog extends StatefulWidget {
  const BudgetDialog({super.key, required this.initialLimit});

  final double initialLimit;

  static Future<double?> show(
    BuildContext context, {
    required double initialLimit,
  }) {
    return showDialog<double>(
      context: context,
      builder: (_) => BudgetDialog(initialLimit: initialLimit),
    );
  }

  @override
  State<BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<BudgetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        TextEditingController(text: widget.initialLimit.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// [dialogContext] is this State's context, which lives inside the dialog
  /// route, so pop() closes the dialog itself.
  void _close(BuildContext dialogContext, [double? value]) {
    FocusScope.of(dialogContext).unfocus();
    Navigator.of(dialogContext).pop(value);
  }

  void _save(BuildContext dialogContext) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _close(dialogContext, double.parse(_controller.text));
  }

  String? _validate(String? value) {
    final v = double.tryParse(value ?? '');
    if (v == null) return 'Masukkan nominal budget';
    if (v <= 0) return 'Budget harus lebih dari 0';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return AlertDialog(
      backgroundColor: p.surface,
      title: Text('Ubah Budget Bulanan',
          style: TextStyle(color: p.textPrimary, fontSize: 16)),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('budget-input'),
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            // The backend column is Numeric(14, 2): at most 12 whole digits.
            LengthLimitingTextInputFormatter(12),
          ],
          style: TextStyle(color: p.textPrimary),
          decoration: InputDecoration(
            prefixText: 'Rp  ',
            prefixStyle: TextStyle(color: p.accent),
          ),
          validator: _validate,
          onFieldSubmitted: (_) => _save(context),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _close(context),
          child: Text('Batal', style: TextStyle(color: p.textSecondary)),
        ),
        FilledButton(
          onPressed: () => _save(context),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
