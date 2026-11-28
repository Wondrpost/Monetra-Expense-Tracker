import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transaction.dart';
import '../providers/app_providers.dart';
import '../providers/auth_provider.dart';
import '../services/api_error.dart';
import '../theme/sky_palette.dart';
import '../theme/theme_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/budget_card.dart';
import '../widgets/budget_dialog.dart';
import '../widgets/error_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/snack.dart';
import '../widgets/starry_header.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Pull-to-refresh: reload and wait until the data settles (errors are
  /// swallowed here because each section renders its own error + retry).
  Future<void> _refresh(WidgetRef ref) async {
    refreshData(ref);
    try {
      await Future.wait([
        ref.read(summaryProvider.future),
        ref.read(transactionsProvider.future),
        ref.read(budgetProvider.future),
      ]);
    } catch (_) {}
  }

  // Every handler re-checks `context.mounted` after an await before touching
  // `ref` or the ScaffoldMessenger: a 401 can log the user out mid-request,
  // which removes this screen.

  Future<void> _delete(
      BuildContext context, WidgetRef ref, TransactionModel tx) async {
    try {
      await ref.read(apiServiceProvider).deleteTransaction(tx.id);
      if (!context.mounted) return;
      refreshData(ref);
      showAppSnack(context, 'Transaksi berhasil dihapus');
    } catch (e) {
      if (!context.mounted) return;
      showAppSnack(context, friendlyError(e), error: true);
    }
  }

  Future<void> _openAdd(BuildContext context, WidgetRef ref) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    if (created != true || !context.mounted) return;
    refreshData(ref);
    showAppSnack(context, 'Transaksi berhasil ditambahkan');
  }

  Future<void> _editBudget(
      BuildContext context, WidgetRef ref, double current) async {
    final value = await BudgetDialog.show(context, initialLimit: current);
    if (value == null || !context.mounted) return;
    try {
      await ref.read(apiServiceProvider).updateBudget(value);
      if (!context.mounted) return;
      ref.invalidate(budgetProvider);
      showAppSnack(context, 'Budget berhasil diperbarui');
    } catch (e) {
      if (!context.mounted) return;
      showAppSnack(context, friendlyError(e), error: true);
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final p = dialogContext.sky;
        return AlertDialog(
          backgroundColor: p.surface,
          title: Text('Keluar dari akun?',
              style: TextStyle(color: p.textPrimary, fontSize: 16)),
          content: Text(
            'Anda perlu masuk kembali untuk melihat transaksi.',
            style: TextStyle(color: p.textSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('Batal', style: TextStyle(color: p.textSecondary)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: p.expense,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    // AuthGate switches to LoginScreen once the session is cleared.
    await ref.read(authProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sky;
    final userName =
        ref.watch(authProvider.select((s) => s.session?.name ?? '')).trim();
    final greeting =
        userName.isEmpty ? 'Selamat datang' : 'Selamat datang, $userName';
    final summaryAsync = ref.watch(summaryProvider);
    final budgetAsync = ref.watch(budgetProvider);
    final txAsync = ref.watch(transactionsProvider);
    final search = ref.watch(searchQueryProvider);
    final typeFilter = ref.watch(typeFilterProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final filtering = search.trim().isNotEmpty || typeFilter != TypeFilter.all;

    return Scaffold(
      body: RefreshIndicator(
        color: p.accent,
        backgroundColor: p.surface,
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ---- Header + floating balance card -------------------------
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  StarryHeader(
                    height: 240,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(greeting,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: p.onHeaderMuted,
                                          fontSize: 13)),
                                  const SizedBox(height: 2),
                                  Text('Dompet Saya',
                                      style: TextStyle(
                                          color: p.onHeader,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: isDark
                                  ? 'Ganti ke Langit Siang'
                                  : 'Ganti ke Langit Malam',
                              onPressed: () => ref
                                  .read(themeModeProvider.notifier)
                                  .toggle(),
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (child, anim) =>
                                    RotationTransition(
                                  turns: Tween(begin: 0.75, end: 1.0)
                                      .animate(anim),
                                  child: FadeTransition(
                                      opacity: anim, child: child),
                                ),
                                child: Icon(
                                  isDark
                                      ? Icons.nightlight_round
                                      : Icons.wb_sunny_rounded,
                                  key: ValueKey(isDark),
                                  color: isDark ? p.accent : p.onHeader,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Keluar',
                              icon: Icon(Icons.logout_rounded,
                                  color: p.onHeader),
                              onPressed: () => _confirmLogout(context, ref),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Non-positioned child: sizes the Stack so the card stays
                  // inside its bounds (keeps the retry button tappable).
                  Padding(
                    padding: const EdgeInsets.only(top: 150),
                    child: summaryAsync.when(
                      data: (s) => BalanceCard(summary: s),
                      loading: () => const _CardSkeleton(),
                      error: (e, _) => ErrorState(
                        error: e,
                        onRetry: () {
                          ref.invalidate(summaryProvider);
                          ref.invalidate(budgetProvider);
                          ref.invalidate(transactionsProvider);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---- Budget progress ----------------------------------------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: budgetAsync.when(
                  skipLoadingOnReload: true,
                  data: (b) => BudgetCard(
                    budget: b,
                    onEdit: () => _editBudget(context, ref, b.monthlyLimit),
                  ),
                  loading: () => const SizedBox.shrink(),
                  // The balance card already reports a connection failure.
                  error: (e, _) => summaryAsync.hasError
                      ? const SizedBox.shrink()
                      : ErrorState(
                          error: e,
                          compact: true,
                          onRetry: () => ref.invalidate(budgetProvider),
                        ),
                ),
              ),
            ),

            // ---- Search + filter chips ----------------------------------
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 20),
                child: FilterBar(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: Text('Transactions History',
                    style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
              ),
            ),

            // ---- Transactions list --------------------------------------
            txAsync.when(
              skipLoadingOnReload: true,
              data: (list) {
                if (list.isEmpty) {
                  return SliverToBoxAdapter(
                    child: filtering
                        ? const _NoMatch()
                        : _EmptyDatabase(
                            onSeeded: (n) {
                              refreshData(ref);
                              showAppSnack(context,
                                  '$n transaksi demo berhasil ditambahkan');
                            },
                            onError: (e) => showAppSnack(
                                context, friendlyError(e),
                                error: true),
                          ),
                  );
                }
                return SliverList.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) => TransactionTile(
                    tx: list[i],
                    onDelete: () => _delete(context, ref, list[i]),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: ErrorState(
                  error: e,
                  onRetry: () => ref.invalidate(transactionsProvider),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah transaksi',
        onPressed: () => _openAdd(context, ref),
        child: const Icon(Icons.add, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Beranda',
              icon: Icon(Icons.home_rounded, color: p.accent),
              onPressed: () {},
            ),
            IconButton(
              tooltip: 'Statistik',
              icon: Icon(Icons.bar_chart_rounded, color: p.textSecondary),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return Container(
      height: 170,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch();

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 36, color: p.textSecondary),
          const SizedBox(height: 8),
          Text('Tidak ada transaksi yang cocok',
              style: TextStyle(color: p.textSecondary)),
        ],
      ),
    );
  }
}

/// Shown when the database has no transactions: offers one-tap demo data.
class _EmptyDatabase extends ConsumerStatefulWidget {
  final void Function(int created) onSeeded;
  final void Function(Object error) onError;

  const _EmptyDatabase({required this.onSeeded, required this.onError});

  @override
  ConsumerState<_EmptyDatabase> createState() => _EmptyDatabaseState();
}

class _EmptyDatabaseState extends ConsumerState<_EmptyDatabase> {
  bool _loading = false;

  Future<void> _seed() async {
    setState(() => _loading = true);
    try {
      final created = await ref.read(apiServiceProvider).seedDemo();
      if (!mounted) return;
      widget.onSeeded(created);
    } catch (e) {
      if (!mounted) return;
      widget.onError(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 40, color: p.textSecondary),
          const SizedBox(height: 8),
          Text('Belum ada transaksi',
              style: TextStyle(color: p.textSecondary)),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _loading ? null : _seed,
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome, size: 18),
            label: const Text('Isi Data Demo'),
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
