abstract class SummaryState {}

class SummaryInitial extends SummaryState {}

class SummaryLoading extends SummaryState {}

class SummaryLoaded extends SummaryState {
  final double currentBalance;
  final double totalIncome;
  final double totalExpense;

  final List<Map<String, dynamic>> chartData;

  SummaryLoaded({
    required this.currentBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.chartData,
  });
}

class SummaryError extends SummaryState {
  final String message;
  SummaryError(this.message);
}
