import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../core/color_constant.dart';
import '../models/transaction.dart';
import '../models/budget.dart';
import '../cubit/transaction_cubit.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/budget_cubit.dart';
import '../services/database_service.dart';
import '../models/category.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  String _selectedType = 'expense';
  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  final TextEditingController _amountController = TextEditingController(
    text: '0',
  );
  final TextEditingController _noteController = TextEditingController();

  List<Category> _categories = [];
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await DatabaseService.instance.getAllCategories();
      setState(() {
        _categories = data;
        if (data.isNotEmpty) {
          _selectedCategoryId = data.first.id;
        }
        _isLoadingCategories = false;
      });
    } catch (e) {
      setState(() => _isLoadingCategories = false);
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitData() async {
    final double? amount = double.tryParse(_amountController.text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah uang harus lebih dari 0')),
      );
      return;
    }

    if (_selectedType == 'expense' && _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih kategori terlebih dahulu')),
      );
      return;
    }

    final String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final int categoryIdToSave = _selectedType == 'income'
        ? 0
        : _selectedCategoryId!;

    String defaultNote = 'Pemasukan';
    if (_selectedType == 'expense' && _categories.isNotEmpty) {
      final matchedCat = _categories.firstWhere(
        (c) => c.id == _selectedCategoryId,
        orElse: () => _categories.first,
      );
      defaultNote = matchedCat.name;
    }

    final newTransaction = TransactionModel(
      amount: amount,
      type: _selectedType,
      categoryId: categoryIdToSave,
      date: formattedDate,
      note: _noteController.text.trim().isEmpty
          ? defaultNote
          : _noteController.text.trim(),
    );

    await context.read<TransactionCubit>().addTransaction(newTransaction);

    final int currentMonth = _selectedDate.month;
    final int currentYear = _selectedDate.year;

    String monthStr = currentMonth < 10 ? '0$currentMonth' : '$currentMonth';
    final summary = await DatabaseService.instance.getSummaryMonthly(
      '$currentYear-$monthStr',
    );
    double updatedTotalIncome = summary['totalIncome'] ?? 0.0;

    await DatabaseService.instance.setOrUpdateBudget(
      Budget(
        month: currentMonth,
        year: currentYear,
        totalLimit: updatedTotalIncome,
      ),
    );

    if (mounted) {
      final monthRaw = formattedDate.substring(0, 7);
      context.read<SummaryCubit>().fetchSummary(monthRaw);
      context.read<BudgetCubit>().fetchBudget(
        month: currentMonth,
        year: currentYear,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi berhasil disimpan!'),
          backgroundColor: ColorConstant.primary,
        ),
      );

      setState(() {
        _amountController.text = '0';
        _noteController.clear();
        _selectedDate = DateTime.now();
        if (_categories.isNotEmpty) {
          _selectedCategoryId = _categories.first.id;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.backgroundLight,
      body: SingleChildScrollView(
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
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: ColorConstant.primaryLight.withOpacity(0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  _buildTabButton('Pengeluaran', 'expense'),
                  _buildTabButton('Pemasukan', 'income'),
                ],
              ),
            ),
            const SizedBox(height: 35),

            const Center(
              child: Text(
                'JUMLAH',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Rp',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: ColorConstant.primary,
                  ),
                ),
                const SizedBox(width: 15),
                IntrinsicWidth(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: ColorConstant.primary,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '0',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            if (_selectedType == 'expense') ...[
              const Text(
                'Pilih Kategori',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColorConstant.darkText,
                ),
              ),
              const SizedBox(height: 15),
              _isLoadingCategories
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.85,
                          ),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSelected = _selectedCategoryId == cat.id;

                        IconData iconData = Icons.category;
                        if (cat.icon == 'fastfood') iconData = Icons.fastfood;
                        if (cat.icon == 'directions_bus')
                          iconData = Icons.directions_bus;
                        if (cat.icon == 'account_balance_wallet')
                          iconData = Icons.account_balance_wallet;
                        if (cat.icon == 'menu_book') iconData = Icons.menu_book;
                        if (cat.icon == 'movie') iconData = Icons.movie;
                        if (cat.icon == 'home') iconData = Icons.home;

                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedCategoryId = cat.id);
                          },
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? ColorConstant.primary
                                      : ColorConstant.primaryLight.withOpacity(
                                          0.3,
                                        ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  iconData,
                                  color: isSelected
                                      ? Colors.white
                                      : ColorConstant.primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                cat.name.split(' ').first,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: ColorConstant.darkText,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
              const SizedBox(height: 25),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Colors.amber,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pemasukan ini otomatis menambah Anggaran Utama bulanan Anda sebagai sisa saldo bebas belanja.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
            ],

            const Text(
              'Tanggal',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat('dd MMMM yyyy', 'id_ID').format(_selectedDate),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: ColorConstant.darkText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Catatan (Opsional)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  icon: Icon(Icons.notes, color: Colors.grey, size: 20),
                  hintText: 'Makan siang bersama teman...',
                  hintStyle: TextStyle(color: Colors.black26, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstant.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.check_circle_outline, size: 22),
                label: const Text(
                  'Simpan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String title, String type) {
    final bool isCurrent = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedType = type);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isCurrent ? ColorConstant.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isCurrent ? Colors.white : ColorConstant.primary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
