import '../models/budget.dart';

abstract class BudgetState {}

class BudgetInitial extends BudgetState {}

class BudgetLoading extends BudgetState {}

class BudgetLoaded extends BudgetState {
  final Budget? budget;
  final double currentExpense;
  final bool isExceeded80Percent;
  final List<Map<String, dynamic>> categoryBreakdown;

  BudgetLoaded({
    this.budget,
    required this.currentExpense,
    required this.isExceeded80Percent,
    required this.categoryBreakdown,
  });
}

class BudgetError extends BudgetState {
  final String message;
  BudgetError(this.message);
}
