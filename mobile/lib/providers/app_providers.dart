import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../services/api_config.dart';
import '../services/api_service.dart';
import '../services/auth_interceptor.dart';
import 'auth_provider.dart';

/// Single Dio instance. The interceptor reads the token at request time, so
/// this provider never needs to rebuild when the user changes.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
  ));
  dio.interceptors.add(AuthInterceptor(
    readToken: () => ref.read(authTokenProvider),
    onUnauthorized: (token) =>
        ref.read(authProvider.notifier).expireSession(token),
  ));
  ref.onDispose(dio.close);
  return dio;
});

final apiServiceProvider =
    Provider<ApiService>((ref) => ApiService(ref.watch(dioProvider)));

/// Quick type filter chips: all / income / expense.
enum TypeFilter { all, income, expense }

extension TypeFilterApi on TypeFilter {
  String? get apiValue => switch (this) {
        TypeFilter.all => null,
        TypeFilter.income => 'INCOME',
        TypeFilter.expense => 'EXPENSE',
      };
}

class TypeFilterNotifier extends Notifier<TypeFilter> {
  @override
  TypeFilter build() {
    ref.watch(authTokenProvider); // reset when the user changes
    return TypeFilter.all;
  }

  void set(TypeFilter f) => state = f;
}

final typeFilterProvider =
    NotifierProvider<TypeFilterNotifier, TypeFilter>(TypeFilterNotifier.new);

/// Debounced search text (the UI updates this ~400ms after typing stops).
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() {
    ref.watch(authTokenProvider); // reset when the user changes
    return '';
  }

  void set(String q) => state = q;
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

/// Categories are global (not per user), so this does not watch the token.
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(apiServiceProvider).getCategories();
});

/// Filtered list shown on Home (search + type chips).
final transactionsProvider =
    FutureProvider<List<TransactionModel>>((ref) async {
  ref.watch(authTokenProvider);
  final search = ref.watch(searchQueryProvider);
  final type = ref.watch(typeFilterProvider).apiValue;
  return ref
      .watch(apiServiceProvider)
      .getTransactions(search: search, type: type);
});

/// Unfiltered list, used by Statistics.
final allTransactionsProvider =
    FutureProvider<List<TransactionModel>>((ref) async {
  ref.watch(authTokenProvider);
  return ref.watch(apiServiceProvider).getTransactions();
});

final summaryProvider = FutureProvider<TransactionSummary>((ref) async {
  ref.watch(authTokenProvider);
  return ref.watch(apiServiceProvider).getSummary();
});

final budgetProvider = FutureProvider<BudgetStatus>((ref) async {
  ref.watch(authTokenProvider);
  return ref.watch(apiServiceProvider).getBudget();
});

/// Reloads everything that depends on transaction data.
void refreshData(WidgetRef ref) {
  ref.invalidate(transactionsProvider);
  ref.invalidate(allTransactionsProvider);
  ref.invalidate(summaryProvider);
  ref.invalidate(budgetProvider);
}
