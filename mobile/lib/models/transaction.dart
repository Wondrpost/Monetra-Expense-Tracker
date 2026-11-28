import 'category.dart';
import 'json_utils.dart';

class TransactionModel {
  final int id;
  final int categoryId;
  final double amount;
  final String? note;
  final DateTime transactionDate;
  final DateTime createdAt;
  final Category? category;

  const TransactionModel({
    required this.id,
    required this.categoryId,
    required this.amount,
    this.note,
    required this.transactionDate,
    required this.createdAt,
    this.category,
  });

  bool get isIncome => category?.isIncome ?? false;

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      amount: parseDouble(json['amount']),
      note: json['note'] as String?,
      transactionDate: DateTime.parse(json['transaction_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      category: json['category'] != null
          ? Category.fromJson(json['category'] as Map<String, dynamic>)
          : null,
    );
  }
}

class TransactionSummary {
  final double totalIncome;
  final double totalExpense;
  final double balance;

  const TransactionSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    return TransactionSummary(
      totalIncome: parseDouble(json['total_income']),
      totalExpense: parseDouble(json['total_expense']),
      balance: parseDouble(json['balance']),
    );
  }
}
