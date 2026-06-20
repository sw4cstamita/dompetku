import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../core/color_constant.dart';
import '../cubit/budget_cubit.dart';
import '../services/database_service.dart';
import '../models/budget.dart';

class EditBudgetPage extends StatefulWidget {
  final int month;
  final int year;
  final List<Map<String, dynamic>> currentBreakdown;

  const EditBudgetPage({
    super.key,
    required this.month,
    required this.year,
    required this.currentBreakdown,
  });

  @override
  State<EditBudgetPage> createState() => _EditBudgetPageState();
}

class _EditBudgetPageState extends State<EditBudgetPage> {
  final Map<int, TextEditingController> _controllers = {};
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  double _totalMasterBudget = 0.0;
  double _remainingBudget = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTotalIncomeAsBudget();

    for (var item in widget.currentBreakdown) {
      int catId = item['categoryId'];
      double currentLimit = item['budgetLimit'] ?? 0.0;

      final controller = TextEditingController(
        text: currentLimit > 0 ? currentLimit.toStringAsFixed(0) : '',
      );

      controller.addListener(_calculateRemainingBudget);
      _controllers[catId] = controller;
    }
  }

  Future<void> _loadTotalIncomeAsBudget() async {
    try {
      String monthStr = widget.month < 10
          ? '0${widget.month}'
          : '${widget.month}';
      final String monthRaw = '${widget.year}-$monthStr';

      final summary = await DatabaseService.instance.getSummaryMonthly(
        monthRaw,
      );

      setState(() {
        _totalMasterBudget = summary['totalIncome'] ?? 0.0;
        _isLoading = false;
      });
      _calculateRemainingBudget();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _calculateRemainingBudget() {
    double totalAllocated = 0.0;

    _controllers.forEach((catId, controller) {
      double val = double.tryParse(controller.text) ?? 0.0;
      totalAllocated += val;
    });

    setState(() {
      _remainingBudget = _totalMasterBudget - totalAllocated;
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveAllBudgets() async {
    if (_totalMasterBudget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Anda belum memiliki pemasukan tercatat pada bulan ini! Silakan tambah pemasukan terlebih dahulu.',
          ),
          backgroundColor: ColorConstant.danger,
        ),
      );
      return;
    }

    if (_remainingBudget < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menyimpan! Alokasi kategori melebihi total anggaran dari pemasukan Anda.',
          ),
          backgroundColor: ColorConstant.danger,
        ),
      );
      return;
    }

    for (var entry in _controllers.entries) {
      int catId = entry.key;
      double limit = double.tryParse(entry.value.text) ?? 0.0;

      await DatabaseService.instance.saveCategoryBudget(
        widget.month,
        widget.year,
        catId,
        limit,
      );
    }

    if (mounted) {
      await DatabaseService.instance.setOrUpdateBudget(
        Budget(
          month: widget.month,
          year: widget.year,
          totalLimit: _totalMasterBudget,
        ),
      );

      final budgetCubit = context.read<BudgetCubit>();
      await budgetCubit.fetchBudget(month: widget.month, year: widget.year);

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alokasi anggaran per kategori berhasil disimpan!'),
          backgroundColor: ColorConstant.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isOverBudget = _remainingBudget < 0;

    return Scaffold(
      backgroundColor: ColorConstant.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Atur Anggaran Keuangan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        foregroundColor: ColorConstant.darkText,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          spreadRadius: 2,
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Anggaran Bulanan (Dari Pemasukan)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: ColorConstant.primary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          currencyFormatter.format(_totalMasterBudget),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.darkText,
                          ),
                        ),
                        const Divider(height: 25, thickness: 1),

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isOverBudget
                                ? ColorConstant.danger.withOpacity(0.1)
                                : Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isOverBudget
                                    ? Icons.warning_amber_rounded
                                    : Icons.info_outline_rounded,
                                color: isOverBudget
                                    ? ColorConstant.danger
                                    : Colors.green,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  isOverBudget
                                      ? 'Alokasi berlebih: Rp ${_remainingBudget.abs().toStringAsFixed(0)}'
                                      : 'Sisa anggaran belum dialokasikan: ${currencyFormatter.format(_remainingBudget)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isOverBudget
                                        ? ColorConstant.danger
                                        : Colors.green,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Alokasi Per Kategori (Opsional)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: widget.currentBreakdown.length,
                      itemBuilder: (context, index) {
                        final item = widget.currentBreakdown[index];
                        int catId = item['categoryId'];
                        String categoryName = item['name'];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  categoryName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: ColorConstant.darkText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _controllers[catId],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.end,
                                  decoration: const InputDecoration(
                                    prefixText: 'Rp ',
                                    hintText: '0',
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _saveAllBudgets,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstant.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
