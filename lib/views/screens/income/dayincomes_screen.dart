import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyfe_sense/models/currency_model.dart';
import 'package:lyfe_sense/services/currency_exchange_service.dart';
import 'package:intl/intl.dart';

import '../../../models/income.dart';
import '../../../models/category.dart';
import '../../../viewmodels/income_viewmodel.dart';
import '../../../viewmodels/category_viewmodel.dart';

class DayIncomesScreen extends ConsumerWidget {
  final DateTime selectedDate;

  const DayIncomesScreen({super.key, required this.selectedDate});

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
  Widget build(BuildContext context, WidgetRef ref) {
    final start = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
    final end = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59);

    final CurrencyExchangeService currencyService = CurrencyExchangeService.instance;
    final incomeState = ref.watch(incomeViewModelProvider);
    final categoryState = ref.watch(categoryViewModelProvider);
    final categories = categoryState.value?.incomeCategories ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('Income: ${DateFormat('d MMMM yyyy').format(selectedDate)}'),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Currency>(
        valueListenable: currencyService.activeCurrencyNotifier,
        builder: (context, activeCurrency, child) {
          final exchangeRate = currencyService.exchangeRateNotifier.value;

          return incomeState.when(
            data: (allIncomes) {
              final dayIncomes = allIncomes.where((i) {
                return i.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
                    i.date.isBefore(end);
              }).toList();

              if (dayIncomes.isEmpty) {
                return const Center(child: Text('No income recorded for this day.'));
              }

              final totalDayAmount = dayIncomes.fold<double>(0.0, (sum, item) => sum + item.amount);

              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Earned', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(
                          _formatCurrency(totalDayAmount, activeCurrency, exchangeRate),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: dayIncomes.length,
                      itemBuilder: (context, idx) {
                        final income = dayIncomes[idx];
                        final catModel = categories.firstWhere(
                          (c) => c.id == income.categoryId,
                          orElse: () => CategoryModel(id: income.categoryId, name: 'General', icon: 'money.png'),
                        );

                        return Dismissible(
                          key: Key(income.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (dir) async {
                            return await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete Income'),
                                content: const Text('Are you sure you want to delete this income entry?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );
                          },
                          onDismissed: (dir) {
                            ref.read(incomeViewModelProvider.notifier).deleteIncome(income.id);
                          },
                          child: ListTile(
                            leading: Image.asset(
                              'assets/icons/${catModel.icon.isNotEmpty ? catModel.icon : 'money.png'}',
                              width: 32,
                              height: 32,
                              errorBuilder: (ctx, err, stack) => const Icon(Icons.receipt),
                            ),
                            title: Text(income.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${catModel.name} • ${DateFormat('HH:mm').format(income.date)}'),
                            trailing: Text(
                              _formatCurrency(income.amount, activeCurrency, exchangeRate),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          );
        },
      ),
    );
  }
}
