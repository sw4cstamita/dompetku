import 'package:dompetku/pages/edit_budget_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../core/color_constant.dart';
import '../cubit/budget_cubit.dart';
import '../cubit/budget_state.dart';

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  DateTime _selectedMonth = DateTime.now();
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _fetchBudget();
  }

  void _fetchBudget() {
    context.read<BudgetCubit>().fetchBudget(
      month: _selectedMonth.month,
      year: _selectedMonth.year,
    );
  }

  void _changeMonth(int increment) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + increment,
      );
    });
    _fetchBudget();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.backgroundLight,
      body: BlocBuilder<BudgetCubit, BudgetState>(
        builder: (context, state) {
          double totalLimit = 0.0;
          double currentExpense = 0.0;
          bool showWarning = false;
          List<Map<String, dynamic>> breakdown = [];

          if (state is BudgetLoaded) {
            totalLimit = state.budget?.totalLimit ?? 0.0;
            currentExpense = state.currentExpense;
            showWarning = state.isExceeded80Percent;
            breakdown = state.categoryBreakdown;
          }

          double totalPercentage = totalLimit > 0
              ? (currentExpense / totalLimit)
              : 0.0;
          double uiPercentage = totalPercentage > 1.0 ? 1.0 : totalPercentage;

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

                if (showWarning) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ColorConstant.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: ColorConstant.primary,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Anggaran hampir habis!',
                            style: TextStyle(
                              color: ColorConstant.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                ],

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
                          color: ColorConstant.primaryLight,
                        ),
                      ),
                      Text(
                        DateFormat('MMMM yyyy', 'id_ID').format(_selectedMonth),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorConstant.primary,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _changeMonth(1),
                        icon: const Icon(
                          Icons.chevron_right,
                          color: ColorConstant.primaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: Stack(
                          children: [
                            Center(
                              child: SizedBox(
                                width: 140,
                                height: 140,
                                child: CircularProgressIndicator(
                                  value: uiPercentage,
                                  strokeWidth: 12,
                                  backgroundColor: ColorConstant.primaryLight
                                      .withOpacity(0.3),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    totalPercentage >= 1.0
                                        ? ColorConstant.danger
                                        : ColorConstant.primary,
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${(totalPercentage * 100).toStringAsFixed(0)}%',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: totalPercentage >= 1.0
                                          ? ColorConstant.danger
                                          : ColorConstant.primary,
                                    ),
                                  ),
                                  const Text(
                                    'Terpakai',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Total Terpakai / Anggaran',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${currencyFormatter.format(currentExpense)} / ${currencyFormatter.format(totalLimit)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorConstant.darkText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                const Text(
                  'Kategori Anggaran',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ColorConstant.darkText,
                  ),
                ),
                const SizedBox(height: 15),

                state is BudgetLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: breakdown.length,
                        itemBuilder: (context, index) {
                          final item = breakdown[index];
                          final double usedAmount = (item['totalUsed'] as num)
                              .toDouble();

                          final double categoryLimit =
                              (item['budgetLimit'] as num).toDouble();

                          double catPercentage = categoryLimit > 0
                              ? (usedAmount / categoryLimit)
                              : 0.0;
                          String percentText = categoryLimit > 0
                              ? '${(catPercentage * 100).toStringAsFixed(0)}%'
                              : '0%';
                          double barPercentage = catPercentage > 1.0
                              ? 1.0
                              : catPercentage;

                          Color indicatorColor = ColorConstant.primary;
                          String? overText;
                          if (catPercentage >= 1.0 && categoryLimit > 0) {
                            indicatorColor = ColorConstant.danger;
                            overText =
                                '+${currencyFormatter.format(usedAmount - categoryLimit)} Over';
                          } else if (catPercentage >= 0.8) {
                            indicatorColor = ColorConstant.secondary;
                          }

                          IconData iconData = Icons.category;
                          if (item['icon'] == 'fastfood')
                            iconData = Icons.fastfood;
                          if (item['icon'] == 'directions_bus')
                            iconData = Icons.directions_bus;
                          if (item['icon'] == 'menu_book')
                            iconData = Icons.menu_book;
                          if (item['icon'] == 'movie') iconData = Icons.movie;
                          if (item['icon'] == 'home') iconData = Icons.home;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border(
                                left: BorderSide(
                                  color: indicatorColor,
                                  width: 4,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      iconData,
                                      color: Colors.grey[700],
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      item['name'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: ColorConstant.darkText,
                                      ),
                                    ),
                                    const Spacer(),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${currencyFormatter.format(usedAmount)} / ${currencyFormatter.format(categoryLimit)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        if (overText != null)
                                          Text(
                                            overText,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: ColorConstant.danger,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: categoryLimit == 0
                                        ? 0
                                        : barPercentage,
                                    minHeight: 8,
                                    backgroundColor: ColorConstant.primaryLight
                                        .withOpacity(0.2),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      indicatorColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.bottomRight,
                                  child: Text(
                                    percentText,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditBudgetPage(
                            month: _selectedMonth.month,
                            year: _selectedMonth.year,
                            currentBreakdown: breakdown,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text(
                      'Edit Anggaran',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
