import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category.dart';
import '../providers/app_providers.dart';
import '../services/api_error.dart';
import '../theme/sky_palette.dart';
import '../widgets/error_state.dart';
import '../widgets/format.dart';
import '../widgets/snack.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  bool _isExpense = true;
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  Category? _selectedCategory;
  DateTime _date = DateTime.now();
  bool _submitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  List<Category> _filtered(List<Category> all) =>
      all.where((c) => _isExpense ? !c.isIncome : c.isIncome).toList();

  Future<void> _submit() async {
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      showAppSnack(context, 'Masukkan nominal yang valid', error: true);
      return;
    }
    if (_selectedCategory == null) {
      showAppSnack(context, 'Pilih kategori terlebih dahulu', error: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(apiServiceProvider).createTransaction(
            categoryId: _selectedCategory!.id,
            amount: amount,
            note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
            transactionDate: _date,
          );
      // The Home screen shows the success SnackBar after this pops.
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) showAppSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TypeToggle(
              isExpense: _isExpense,
              onChanged: (v) => setState(() {
                _isExpense = v;
                _selectedCategory = null;
              }),
            ),
            const SizedBox(height: 24),
            Text('Nominal', style: TextStyle(color: p.textSecondary)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                prefixText: 'Rp  ',
                prefixStyle: TextStyle(color: p.accent, fontSize: 22),
                hintText: '0',
              ),
            ),
            const SizedBox(height: 24),
            Text('Kategori', style: TextStyle(color: p.textSecondary)),
            const SizedBox(height: 8),
            categoriesAsync.when(
              data: (all) {
                final items = _filtered(all);
                return DropdownButtonFormField<Category>(
                  // New key per type => field state resets on toggle.
                  key: ValueKey(_isExpense),
                  initialValue: _selectedCategory,
                  isExpanded: true,
                  dropdownColor: p.surface,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Pilih kategori',
                  ),
                  items: items
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.name,
                                style: TextStyle(color: p.textPrimary)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => ErrorState(
                error: e,
                compact: true,
                onRetry: () => ref.invalidate(categoriesProvider),
              ),
            ),
            const SizedBox(height: 24),
            Text('Tanggal', style: TextStyle(color: p.textSecondary)),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: p.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, size: 18, color: p.accent),
                    const SizedBox(width: 12),
                    Text(formatDate(_date),
                        style: TextStyle(color: p.textPrimary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Catatan', style: TextStyle(color: p.textSecondary)),
            const SizedBox(height: 8),
            TextField(
              controller: _noteCtrl,
              style: TextStyle(color: p.textPrimary),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Opsional',
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.onAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan',
                        style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeToggle extends StatelessWidget {
  final bool isExpense;
  final ValueChanged<bool> onChanged;

  const _TypeToggle({required this.isExpense, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          _seg(p, 'Expense', isExpense, p.expense, () => onChanged(true)),
          _seg(p, 'Income', !isExpense, p.income, () => onChanged(false)),
        ],
      ),
    );
  }

  Widget _seg(SkyPalette p, String label, bool active, Color color,
      VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
                color: active ? color : Colors.transparent, width: 1),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? color : p.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
