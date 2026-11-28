import 'json_utils.dart';

class BudgetStatus {
  final double monthlyLimit;
  final double spent;
  final double remaining;
  final double percentage; // can exceed 100
  final String month; // YYYY-MM

  const BudgetStatus({
    required this.monthlyLimit,
    required this.spent,
    required this.remaining,
    required this.percentage,
    required this.month,
  });

  factory BudgetStatus.fromJson(Map<String, dynamic> json) {
    return BudgetStatus(
      monthlyLimit: parseDouble(json['monthly_limit']),
      spent: parseDouble(json['spent']),
      remaining: parseDouble(json['remaining']),
      percentage: parseDouble(json['percentage']),
      month: json['month'] as String,
    );
  }
}
