import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyfe_sense/models/currency_model.dart';
import 'package:lyfe_sense/services/currency_exchange_service.dart';
import 'package:intl/intl.dart';
import '../../../models/account.dart';
import '../../../models/category.dart';
import '../../../viewmodels/expense_viewmodel.dart';
import '../../../viewmodels/income_viewmodel.dart';
import '../../../viewmodels/category_viewmodel.dart';

class AccountScreen extends ConsumerStatefulWidget {
  final AccountModel account;

  const AccountScreen({super.key, required this.account});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final CurrencyExchangeService _currencyService = CurrencyExchangeService.instance;
  late int _selectedMonth;
  late int _selectedYear;

  final List<String> _months = const [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December'
  ];
  late final List<int> _years;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = now.month;
    _selectedYear = now.year;
    _years = List.generate(10, (index) => now.year - 5 + index);
  }

  String _formatCurrency(double amount, Currency activeCurrency, double exchangeRate) {
    final convertedValue = amount * exchangeRate;
    final int decimalDigits = activeCurrency.code == 'IDR' ? 0 : 2;
    final format = NumberFormat.currency(
      locale: 'en_US',
      symbol: '${activeCurrency.symbol} ',
      decimalDigits: decimalDigits,
    );
    return format.format(convertedValue);
  }

  @override
  Widget build(BuildContext context) {
    final expenseState = ref.watch(expenseViewModelProvider);
    final incomeState = ref.watch(incomeViewModelProvider);
    final categoryState = ref.watch(categoryViewModelProvider);

    final allExpenses = (expenseState.value ?? []).where((e) => e.accountId == widget.account.id).toList();
    final allIncomes = (incomeState.value ?? []).where((i) => i.accountId == widget.account.id).toList();

    final totalExpenses = allExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final totalIncomes = allIncomes.fold(0.0, (sum, i) => sum + i.amount);
    final totalBalance = totalIncomes - totalExpenses;

    final startOfMonth = DateTime(_selectedYear, _selectedMonth, 1);
    final endOfMonth = DateTime(_selectedYear, _selectedMonth + 1, 0, 23, 59, 59);

    final monthExpenses = allExpenses.where((e) =>
        e.date.isAfter(startOfMonth.subtract(const Duration(seconds: 1))) &&
        e.date.isBefore(endOfMonth)).toList();

    final monthIncomes = allIncomes.where((i) =>
        i.date.isAfter(startOfMonth.subtract(const Duration(seconds: 1))) &&
        i.date.isBefore(endOfMonth)).toList();

    final monthlyExpenseTotal = monthExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final monthlyIncomeTotal = monthIncomes.fold(0.0, (sum, i) => sum + i.amount);

    final allCategories = [
      ...categoryState.value?.expenseCategories ?? [],
      ...categoryState.value?.incomeCategories ?? [],
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.account.name),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Currency>(
        valueListenable: _currencyService.activeCurrencyNotifier,
        builder: (context, activeCurrency, child) {
          final exchangeRate = _currencyService.exchangeRateNotifier.value;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Account Balance', style: TextStyle(color: Colors.grey, fontSize: 14)),
                        const SizedBox(height: 8),
                        Text(
                          _formatCurrency(totalBalance, activeCurrency, exchangeRate),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: totalBalance >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Income', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text(_formatCurrency(totalIncomes, activeCurrency, exchangeRate),
                                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Total Expenses', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text(_formatCurrency(totalExpenses, activeCurrency, exchangeRate),
                                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _selectedMonth,
                        decoration: const InputDecoration(labelText: 'Month', border: OutlineInputBorder()),
                        items: List.generate(12, (idx) {
                          return DropdownMenuItem(value: idx + 1, child: Text(_months[idx]));
                        }),
                        onChanged: (val) => setState(() => _selectedMonth = val!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _selectedYear,
                        decoration: const InputDecoration(labelText: 'Year', border: OutlineInputBorder()),
                        items: _years.map((y) => DropdownMenuItem(value: y, child: Text(y.toString()))).toList(),
                        onChanged: (val) => setState(() => _selectedYear = val!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Monthly Income', style: TextStyle(color: Colors.grey)),
                            Text(_formatCurrency(monthlyIncomeTotal, activeCurrency, exchangeRate),
                                style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Monthly Expenses', style: TextStyle(color: Colors.grey)),
                            Text(_formatCurrency(monthlyExpenseTotal, activeCurrency, exchangeRate),
                                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Recent Monthly Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (monthExpenses.isEmpty && monthIncomes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: Text('No transactions recorded for this month.')),
                  )
                else
                  ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      ...monthIncomes.map((inc) {
                        final cat = allCategories.firstWhere((c) => c.id == inc.categoryId,
                            orElse: () => const CategoryModel(id: '', name: 'Income', icon: 'money.png'));
                        return ListTile(
                          leading: const Icon(Icons.arrow_downward, color: Colors.green),
                          title: Text(inc.name),
                          subtitle: Text('${cat.name} • ${DateFormat('d MMM yyyy').format(inc.date)}'),
                          trailing: Text(
                            '+ ${_formatCurrency(inc.amount, activeCurrency, exchangeRate)}',
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                        );
                      }),
                      ...monthExpenses.map((exp) {
                        final cat = allCategories.firstWhere((c) => c.id == exp.categoryId,
                            orElse: () => const CategoryModel(id: '', name: 'Expense', icon: 'money.png'));
                        return ListTile(
                          leading: const Icon(Icons.arrow_upward, color: Colors.red),
                          title: Text(exp.name),
                          subtitle: Text('${cat.name} • ${DateFormat('d MMM yyyy').format(exp.date)}'),
                          trailing: Text(
                            '- ${_formatCurrency(exp.amount, activeCurrency, exchangeRate)}',
                            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                        );
                      }),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
