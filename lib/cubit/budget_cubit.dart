import 'package:flutter_bloc/flutter_bloc.dart';
import 'budget_state.dart';
import '../services/database_service.dart';
import '../models/budget.dart';

class BudgetCubit extends Cubit<BudgetState> {
  final DatabaseService _dbService = DatabaseService.instance;

  BudgetCubit() : super(BudgetInitial());

  Future<void> fetchBudget({required int month, required int year}) async {
    emit(BudgetLoading());
    try {
      final budget = await _dbService.getBudgetByMonth(month, year);

      String monthStr = month < 10 ? '0$month' : '$month';
      final String monthRaw = '$year-$monthStr';

      final summary = await _dbService.getSummaryMonthly(monthRaw);
      double totalExpense = summary['totalExpense'] ?? 0.0;

      final breakdown = await _dbService.getBudgetBreakdownByCategory(
        month,
        year,
      );

      bool alert80 = false;
      if (budget != null && budget.totalLimit > 0) {
        alert80 = totalExpense >= (budget.totalLimit * 0.8);
      }

      emit(
        BudgetLoaded(
          budget: budget,
          currentExpense: totalExpense,
          isExceeded80Percent: alert80,
          categoryBreakdown: breakdown,
        ),
      );
    } catch (e) {
      emit(BudgetError("Gagal memuat budget: $e"));
    }
  }

  Future<void> saveBudget(Budget budget) async {
    try {
      await _dbService.setOrUpdateBudget(budget);
      await fetchBudget(month: budget.month, year: budget.year);
    } catch (e) {
      emit(BudgetError("Gagal menyimpan budget: $e"));
    }
  }
}
