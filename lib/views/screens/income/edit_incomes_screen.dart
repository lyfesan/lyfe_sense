import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyfe_sense/models/currency_model.dart';
import 'package:lyfe_sense/services/currency_exchange_service.dart';
import 'package:intl/intl.dart';

import '../../../models/income.dart';
import '../../../viewmodels/income_viewmodel.dart';
import '../../../viewmodels/account_viewmodel.dart';
import '../../../viewmodels/category_viewmodel.dart';

class EditIncomesScreen extends ConsumerStatefulWidget {
  final Income income;

  const EditIncomesScreen({super.key, required this.income});

  @override
  ConsumerState<EditIncomesScreen> createState() => _EditIncomesScreenState();
}

class _EditIncomesScreenState extends ConsumerState<EditIncomesScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  final _newCategoryController = TextEditingController();

  String? _selectedCategoryId;
  String? _selectedAccountId;
  bool _isAddingNewCategory = false;
  late DateTime _selectedDate;

  final CurrencyExchangeService _currencyService = CurrencyExchangeService.instance;
  bool _isSaving = false;
  String? _selectedIcon;

  final List<String> _iconOptions = [
    'bills.png',
    'bonus.png',
    'chocolate.png',
    'duck.png',
    'education.png',
    'energy.png',
    'food.png',
    'gift.png',
    'handbody.png',
    'health.png',
    'iguana.png',
    'water.png',
    'workout.png',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.income.name);

    final exchangeRate = _currencyService.exchangeRateNotifier.value;
    final convertedAmount = widget.income.amount * exchangeRate;
    final activeCurrency = _currencyService.activeCurrencyNotifier.value;
    final int decimalDigits = activeCurrency.code == 'IDR' ? 0 : 2;

    _amountController = TextEditingController(
      text: convertedAmount.toStringAsFixed(decimalDigits),
    );

    _selectedCategoryId = widget.income.categoryId;
    _selectedAccountId = widget.income.accountId;
    _selectedDate = widget.income.date;
  }

  Future<void> _updateIncome() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      if (_isAddingNewCategory) {
        final newCategoryName = _newCategoryController.text.trim();
        if (newCategoryName.isEmpty || _selectedIcon == null) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please enter a category name and select an icon')));
          setState(() => _isSaving = false);
          return;
        }

        await ref.read(categoryViewModelProvider.notifier).addCategory(
              name: newCategoryName,
              icon: _selectedIcon!,
              type: 'income',
            );
        final categories = ref.read(categoryViewModelProvider).value?.incomeCategories ?? [];
        final createdCat = categories.firstWhere(
          (c) => c.name == newCategoryName,
          orElse: () => categories.last,
        );
        _selectedCategoryId = createdCat.id;
      }

      if (_selectedCategoryId == null || _selectedAccountId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please select an account and a category')));
        setState(() => _isSaving = false);
        return;
      }

      final amountInActiveCurrency = double.tryParse(
          _amountController.text.replaceAll('.', '').replaceAll(',', '')
      ) ?? 0.0;
      final exchangeRate = _currencyService.exchangeRateNotifier.value;
      final amountInIdr = (exchangeRate > 0) ? amountInActiveCurrency / exchangeRate : 0.0;

      final updatedIncome = widget.income.copyWith(
        name: _nameController.text.trim(),
        amount: amountInIdr,
        accountId: _selectedAccountId,
        categoryId: _selectedCategoryId,
        date: _selectedDate,
      );

      await ref.read(incomeViewModelProvider.notifier).updateIncome(updatedIncome);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update income: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _newCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accountState = ref.watch(accountViewModelProvider);
    final categoryState = ref.watch(categoryViewModelProvider);
    final accounts = accountState.value ?? [];
    final categories = categoryState.value?.incomeCategories ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Income'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<Currency>(
                valueListenable: _currencyService.activeCurrencyNotifier,
                builder: (context, activeCurrency, child) {
                  return TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Amount (${activeCurrency.symbol})',
                      prefixIcon: const Icon(Icons.attach_money),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) => val == null || val.isEmpty ? 'Please enter an amount' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedAccountId,
                decoration: InputDecoration(
                  labelText: 'Account',
                  prefixIcon: const Icon(Icons.account_balance_wallet),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: accounts.map((account) {
                  return DropdownMenuItem(value: account.id, child: Text(account.name));
                }).toList(),
                onChanged: (val) => setState(() => _selectedAccountId = val),
              ),
              const SizedBox(height: 16),
              if (!_isAddingNewCategory)
                DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: [
                    ...categories.map((cat) {
                      return DropdownMenuItem(value: cat.id, child: Text(cat.name));
                    }),
                    const DropdownMenuItem(
                      value: 'ADD_NEW',
                      child: Text('+ Add New Category', style: TextStyle(color: Colors.blue)),
                    ),
                  ],
                  onChanged: (val) {
                    if (val == 'ADD_NEW') {
                      setState(() => _isAddingNewCategory = true);
                    } else {
                      setState(() => _selectedCategoryId = val);
                    }
                  },
                )
              else
                Column(
                  children: [
                    TextFormField(
                      controller: _newCategoryController,
                      decoration: InputDecoration(
                        labelText: 'New Category Name',
                        prefixIcon: const Icon(Icons.create_new_folder),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _isAddingNewCategory = false),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Select Category Icon:'),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _iconOptions.length,
                        itemBuilder: (context, idx) {
                          final iconName = _iconOptions[idx];
                          final isSelected = _selectedIcon == iconName;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedIcon = iconName),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected ? Colors.blue : Colors.grey,
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Image.asset('assets/icons/$iconName', width: 32, height: 32),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text('Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}'),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
              ),
              const SizedBox(height: 24),
              _isSaving
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _updateIncome,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Update Income', style: TextStyle(fontSize: 18)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
