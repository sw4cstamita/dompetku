import 'package:flutter_bloc/flutter_bloc.dart';
import 'summary_state.dart';
import '../services/database_service.dart';

class SummaryCubit extends Cubit<SummaryState> {
  final DatabaseService _dbService = DatabaseService.instance;

  SummaryCubit() : super(SummaryInitial());

  Future<void> fetchSummary(String monthRaw) async {
    emit(SummaryLoading());
    try {
      final summaryMap = await _dbService.getSummaryMonthly(monthRaw);

      final chartData = await _dbService.getExpenseGroupedByCategory(monthRaw);

      emit(
        SummaryLoaded(
          currentBalance: summaryMap['currentBalance'] ?? 0.0,
          totalIncome: summaryMap['totalIncome'] ?? 0.0,
          totalExpense: summaryMap['totalExpense'] ?? 0.0,
          chartData: chartData,
        ),
      );
    } catch (e) {
      emit(SummaryError("Gagal memuat ringkasan dashboard: $e"));
    }
  }
}
