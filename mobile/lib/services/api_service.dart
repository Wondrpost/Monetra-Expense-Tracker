import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/session.dart';
import '../models/transaction.dart';

/// Thin wrapper over the REST API. The [Dio] instance (base URL, timeouts,
/// auth interceptor) is built by `dioProvider`.
class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  Future<bool> health() async {
    final res = await _dio.get('/health');
    return res.statusCode == 200;
  }

  Future<Session> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return Session.fromAuthResponse(res.data as Map<String, dynamic>);
  }

  Future<Session> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });
    return Session.fromAuthResponse(res.data as Map<String, dynamic>);
  }

  Future<List<Category>> getCategories() async {
    final res = await _dio.get('/categories');
    return (res.data as List)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// [type] is 'INCOME' / 'EXPENSE' / null (all). [month] is 'YYYY-MM'.
  Future<List<TransactionModel>> getTransactions({
    String? search,
    String? type,
    String? month,
  }) async {
    final res = await _dio.get('/transactions', queryParameters: {
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      'type': ?type,
      'month': ?month,
    });
    return (res.data as List)
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TransactionModel> createTransaction({
    required int categoryId,
    required double amount,
    String? note,
    required DateTime transactionDate,
  }) async {
    final res = await _dio.post('/transactions', data: {
      'category_id': categoryId,
      'amount': amount,
      'note': note,
      'transaction_date': DateFormat('yyyy-MM-dd').format(transactionDate),
    });
    return TransactionModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteTransaction(int id) async {
    await _dio.delete('/transactions/$id');
  }

  Future<TransactionSummary> getSummary() async {
    final res = await _dio.get('/transactions/summary');
    return TransactionSummary.fromJson(res.data as Map<String, dynamic>);
  }

  Future<BudgetStatus> getBudget() async {
    final res = await _dio.get('/budget');
    return BudgetStatus.fromJson(res.data as Map<String, dynamic>);
  }

  Future<BudgetStatus> updateBudget(double monthlyLimit) async {
    final res = await _dio.put('/budget', data: {'monthly_limit': monthlyLimit});
    return BudgetStatus.fromJson(res.data as Map<String, dynamic>);
  }

  /// Returns the number of demo transactions created (0 if DB not empty).
  Future<int> seedDemo() async {
    final res = await _dio.post('/seed-demo');
    return (res.data as Map<String, dynamic>)['created'] as int;
  }
}
