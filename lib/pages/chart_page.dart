import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../core/color_constant.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';

class ChartPage extends StatefulWidget {
  const ChartPage({super.key});

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  DateTime _selectedMonth = DateTime.now();
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() {
    String monthStr = _selectedMonth.month < 10
        ? '0${_selectedMonth.month}'
        : '${_selectedMonth.month}';
    final String monthRaw = '${_selectedMonth.year}-$monthStr';
    context.read<SummaryCubit>().fetchSummary(monthRaw);
  }

  void _changeMonth(int increment) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + increment,
      );
    });
    _fetchData();
  }

  Color _getCategoryColor(String name) {
    switch (name.toLowerCase()) {
      case 'makanan & minuman':
      case 'makanan':
        return ColorConstant.primary;
      case 'transportasi':
        return ColorConstant.secondary;
      case 'hiburan':
        return ColorConstant.tertiary;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.backgroundLight,
      body: BlocBuilder<SummaryCubit, SummaryState>(
        builder: (context, state) {
          if (state is SummaryLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SummaryLoaded) {
            double totalExpenseFromChart = 0;
            for (var item in state.chartData) {
              totalExpenseFromChart += (item['totalAmount'] as num).toDouble();
            }

            double w1Income = 0, w1Expense = 0;
            double w2Income = 0, w2Expense = 0;
            double w3Income = 0, w3Expense = 0;
            double w4Income = 0, w4Expense = 0;

            if (state.transactions != null && state.transactions.isNotEmpty) {
              for (var tx in state.transactions) {
                final dateStr = tx['date'] as String;
                final int day = int.tryParse(dateStr.substring(8, 10)) ?? 1;
                final double amount = (tx['amount'] as num).toDouble();
                final bool isExpense = tx['type'] == 'expense';

                if (day <= 7) {
                  isExpense ? w1Expense += amount : w1Income += amount;
                } else if (day <= 14) {
                  isExpense ? w2Expense += amount : w2Income += amount;
                } else if (day <= 21) {
                  isExpense ? w3Expense += amount : w3Income += amount;
                } else {
                  isExpense ? w4Expense += amount : w4Income += amount;
                }
              }
            } else {
              w1Income = 0;
              w1Expense = 0;
              w2Income = 0;
              w2Expense = 0;

              w3Income = state.totalIncome * 0.4;
              w3Expense = state.totalExpense * 0.5;
              w4Income = state.totalIncome * 0.6;
              w4Expense = state.totalExpense * 0.5;
            }

            double maxVal = [
              w1Income,
              w1Expense,
              w2Income,
              w2Expense,
              w3Income,
              w3Expense,
              w4Income,
              w4Expense,
            ].reduce((curr, next) => curr > next ? curr : next);
            if (maxVal == 0) maxVal = 10;

            final double monthlyBalanceCalculated =
                state.totalIncome - state.totalExpense;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DompetKu',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: ColorConstant.primary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => _changeMonth(-1),
                          icon: const Icon(
                            Icons.chevron_left,
                            color: ColorConstant.primary,
                          ),
                        ),
                        Column(
                          children: [
                            const Text(
                              'Pilih Bulan',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              DateFormat(
                                'MMMM yyyy',
                                'id_ID',
                              ).format(_selectedMonth),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: ColorConstant.primary,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => _changeMonth(1),
                          icon: const Icon(
                            Icons.chevron_right,
                            color: ColorConstant.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Distribusi Pengeluaran',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.darkText,
                          ),
                        ),
                        const SizedBox(height: 20),
                        state.chartData.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Text(
                                    'Tidak ada data pengeluaran',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              )
                            : Row(
                                children: [
                                  SizedBox(
                                    width: 130,
                                    height: 130,
                                    child: Stack(
                                      children: [
                                        PieChart(
                                          PieChartData(
                                            sectionsSpace: 2,
                                            centerSpaceRadius: 40,
                                            startDegreeOffset: -90,
                                            sections: state.chartData.map((
                                              item,
                                            ) {
                                              final amount =
                                                  (item['totalAmount'] as num)
                                                      .toDouble();
                                              return PieChartSectionData(
                                                color: _getCategoryColor(
                                                  item['name'],
                                                ),
                                                value: amount,
                                                title: '',
                                                radius: 18,
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                        Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Text(
                                                'TOTAL',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                totalExpenseFromChart >= 1000000
                                                    ? '${(totalExpenseFromChart / 1000000).toStringAsFixed(1)}jt'
                                                    : currencyFormatter.format(
                                                        totalExpenseFromChart,
                                                      ),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: ColorConstant.darkText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      children: state.chartData.map((item) {
                                        final amount =
                                            (item['totalAmount'] as num)
                                                .toDouble();
                                        final percentage =
                                            totalExpenseFromChart > 0
                                            ? (amount / totalExpenseFromChart) *
                                                  100
                                            : 0;
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4.0,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: _getCategoryColor(
                                                    item['name'],
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  item['name'],
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                '${percentage.toStringAsFixed(0)}%',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: ColorConstant.darkText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: ColorConstant.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RINGKASAN KEUANGAN',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildSummaryRow(
                          Icons.arrow_downward,
                          'Total Pemasukan',
                          currencyFormatter.format(state.totalIncome),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Divider(color: Colors.white24),
                        ),
                        _buildSummaryRow(
                          Icons.arrow_upward,
                          'Total Pengeluaran',
                          currencyFormatter.format(state.totalExpense),
                        ),
                        const SizedBox(height: 25),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Sisa\nSaldo',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              currencyFormatter.format(
                                monthlyBalanceCalculated,
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else if (state is SummaryError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String amount) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.15),
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

extension on Object {
  get transactions => null;
}
