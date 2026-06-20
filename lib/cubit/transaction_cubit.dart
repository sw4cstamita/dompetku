import 'package:flutter_bloc/flutter_bloc.dart';
import 'transaction_state.dart';
import '../services/database_service.dart';
import '../models/transaction.dart';

class TransactionCubit extends Cubit<TransactionState> {
  final DatabaseService _dbService = DatabaseService.instance;

  TransactionCubit() : super(TransactionInitial());

  Future<void> fetchTransactions({
    required String monthRaw,
    String? type,
  }) async {
    emit(TransactionLoading());
    try {
      final data = await _dbService.getTransactionsWithCategory(
        monthRaw: monthRaw,
        type: type,
      );
      emit(TransactionLoaded(transactions: data, currentMonthFilter: monthRaw));
    } catch (e) {
      emit(TransactionError("Gagal memuat data transaksi: $e"));
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      await _dbService.insertTransaction(transaction);

      final monthFilter = transaction.date.substring(0, 7);
      await fetchTransactions(monthRaw: monthFilter);
    } catch (e) {
      emit(TransactionError("Gagal menambah transaksi: $e"));
    }
  }

  Future<void> deleteTransaction(int id, String currentMonth) async {
    try {
      await _dbService.deleteTransaction(id);

      await fetchTransactions(monthRaw: currentMonth);
    } catch (e) {
      emit(TransactionError("Gagal menghapus transaksi: $e"));
    }
  }
}
