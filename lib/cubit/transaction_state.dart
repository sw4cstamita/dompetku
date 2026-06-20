abstract class TransactionState {}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Map<String, dynamic>> transactions;
  final String currentMonthFilter;

  TransactionLoaded({
    required this.transactions,
    required this.currentMonthFilter,
  });
}

class TransactionError extends TransactionState {
  final String message;
  TransactionError(this.message);
}
