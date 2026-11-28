import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/sky_palette.dart';

/// Search bar (debounced) + quick filter chips: Semua / Pemasukan / Pengeluaran.
class FilterBar extends ConsumerStatefulWidget {
  const FilterBar({super.key});

  @override
  ConsumerState<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<FilterBar> {
  final _ctrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // refresh the clear (x) button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(searchQueryProvider.notifier).set(value);
    });
  }

  void _clear() {
    _debounce?.cancel();
    _ctrl.clear();
    ref.read(searchQueryProvider.notifier).set('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    final selected = ref.watch(typeFilterProvider);

    const labels = {
      TypeFilter.all: 'Semua',
      TypeFilter.income: 'Pemasukan',
      TypeFilter.expense: 'Pengeluaran',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            style: TextStyle(color: p.textPrimary),
            decoration: InputDecoration(
              hintText: 'Cari catatan transaksi...',
              hintStyle: TextStyle(color: p.textSecondary),
              prefixIcon: Icon(Icons.search, color: p.textSecondary),
              suffixIcon: _ctrl.text.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(Icons.close, color: p.textSecondary),
                      onPressed: _clear,
                    ),
              filled: true,
              fillColor: p.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.accent),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: TypeFilter.values.map((f) {
              final active = f == selected;
              return ChoiceChip(
                label: Text(labels[f]!),
                selected: active,
                showCheckmark: false,
                onSelected: (_) =>
                    ref.read(typeFilterProvider.notifier).set(f),
                backgroundColor: p.surface,
                selectedColor: p.accent,
                side: BorderSide(color: active ? p.accent : p.border),
                labelStyle: TextStyle(
                  color: active ? p.onAccent : p.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
