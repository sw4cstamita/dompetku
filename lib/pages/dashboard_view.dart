import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/color_constant.dart';
import '../cubit/transaction_cubit.dart';
import '../cubit/transaction_state.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';
import 'package:intl/intl.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  String _activeFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return RefreshIndicator(
      onRefresh: () async {
        final now = DateTime.now();
        String monthStr = now.month < 10 ? '0${now.month}' : '${now.month}';
        final currentMonthRaw = '${now.year}-$monthStr';
        context.read<SummaryCubit>().fetchSummary(currentMonthRaw);
        context.read<TransactionCubit>().fetchTransactions(
          monthRaw: currentMonthRaw,
        );
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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

            BlocBuilder<SummaryCubit, SummaryState>(
              builder: (context, state) {
                double totalIncome = 0;
                double totalExpense = 0;

                if (state is SummaryLoaded) {
                  totalIncome = state.totalIncome;
                  totalExpense = state.totalExpense;
                }

                double totalBalance = totalIncome - totalExpense;

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: ColorConstant.primary,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: ColorConstant.primary.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL SALDO ANDA',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currencyFormatter.format(totalBalance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_downward,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Pemasukan',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    currencyFormatter.format(totalIncome),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_upward,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Pengeluaran',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    currencyFormatter.format(totalExpense),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 25),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildCategoryFilter('Semua', _activeFilter == 'all', () {
                    setState(() => _activeFilter = 'all');
                  }),
                  _buildCategoryFilter(
                    'Pemasukan',
                    _activeFilter == 'income',
                    () {
                      setState(() => _activeFilter = 'income');
                    },
                  ),
                  _buildCategoryFilter(
                    'Pengeluaran',
                    _activeFilter == 'expense',
                    () {
                      setState(() => _activeFilter = 'expense');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            const Text(
              'Transaksi Terakhir',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorConstant.darkText,
              ),
            ),
            const SizedBox(height: 12),

            BlocBuilder<TransactionCubit, TransactionState>(
              builder: (context, state) {
                if (state is TransactionLoading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                } else if (state is TransactionLoaded) {
                  if (state.transactions.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text(
                          'Belum ada transaksi pada bulan ini.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    );
                  }

                  final filteredList = state.transactions.where((item) {
                    if (_activeFilter == 'all') return true;
                    return item['type'] == _activeFilter;
                  }).toList();

                  if (filteredList.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text(
                          'Tidak ada transaksi untuk filter ini.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
                      final bool isExpense = item['type'] == 'expense';
                      String categoryName = item['categoryName'] ?? 'Lain-lain';

                      IconData categoryIcon = Icons.category_rounded;

                      if (!isExpense) {
                        categoryIcon = Icons.account_balance_wallet_rounded;
                      } else {
                        final String? iconStr = item['categoryIcon'];
                        if (iconStr != null) {
                          if (iconStr == 'fastfood') {
                            categoryIcon = Icons.fastfood_rounded;
                          } else if (iconStr == 'directions_bus') {
                            categoryIcon = Icons.directions_bus_rounded;
                          } else if (iconStr == 'movie') {
                            categoryIcon = Icons.movie_rounded;
                          } else if (iconStr == 'home') {
                            categoryIcon = Icons.home_rounded;
                          } else if (iconStr == 'menu_book') {
                            categoryIcon = Icons.menu_book_rounded;
                          } else if (iconStr == 'wallet') {
                            categoryIcon = Icons.account_balance_wallet_rounded;
                          }
                        }
                      }

                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isExpense
                                    ? ColorConstant.danger.withOpacity(0.1)
                                    : ColorConstant.primary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                categoryIcon,
                                color: isExpense
                                    ? ColorConstant.danger
                                    : ColorConstant.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['note'] != null &&
                                            (item['note'] as String).isNotEmpty
                                        ? item['note']
                                        : categoryName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: ColorConstant.darkText,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['date'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "${isExpense ? '-' : '+'}${currencyFormatter.format(item['amount'])}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isExpense
                                    ? ColorConstant.danger
                                    : ColorConstant.primary,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                } else if (state is TransactionError) {
                  return Center(child: Text(state.message));
                }
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? ColorConstant.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? Colors.transparent : Colors.grey.shade200,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey.shade600,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
